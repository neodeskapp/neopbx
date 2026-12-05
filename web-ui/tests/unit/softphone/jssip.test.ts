import { beforeEach, describe, expect, test, vi } from 'vitest';
import { EventEmitter } from 'node:events';

/**
 * The JsSIP adapter against a stand-in of JsSIP: what the adapter
 * configures, and how it turns JsSIP's events into the port's.
 */

const made: { ua: FakeJsUA[]; sockets: FakeSocket[] } = { ua: [], sockets: [] };

class FakeSocket {
	url: string;
	disconnected = 0;
	constructor(url: string) {
		this.url = url;
		made.sockets.push(this);
	}
	disconnect() {
		this.disconnected++;
	}
}

class FakeRTC extends EventEmitter {
	id = 'rtc1';
	direction = 'outgoing';
	remote_identity = { uri: { user: '202' }, display_name: 'Ben Kohl' };
	connection: unknown = null;
	calls: [string, unknown[]][] = [];
	ended = false;
	isEnded() {
		return this.ended;
	}
	answer(...a: unknown[]) {
		this.calls.push(['answer', a]);
	}
	terminate(...a: unknown[]) {
		this.calls.push(['terminate', a]);
	}
	hold(...a: unknown[]) {
		this.calls.push(['hold', a]);
	}
	unhold(...a: unknown[]) {
		this.calls.push(['unhold', a]);
	}
	sendDTMF(...a: unknown[]) {
		this.calls.push(['sendDTMF', a]);
	}
	refer(...a: unknown[]) {
		this.calls.push(['refer', a]);
	}
	renegotiate(...a: unknown[]) {
		this.calls.push(['renegotiate', a]);
		return true;
	}
}

class FakeJsUA extends EventEmitter {
	config: Record<string, unknown>;
	set_: [string, unknown][] = [];
	started = false;
	constructor(config: Record<string, unknown>) {
		super();
		this.config = config;
		made.ua.push(this);
	}
	start() {
		this.started = true;
	}
	stop() {}
	register() {}
	set(k: string, v: unknown) {
		this.set_.push([k, v]);
	}
	call(target: string, opts: unknown) {
		const rtc = new FakeRTC();
		rtc.calls.push(['call', [target, opts]]);
		return rtc;
	}
}

vi.mock('jssip', () => ({ UA: FakeJsUA, WebSocketInterface: FakeSocket }));

const { createJsSIPUA } = await import('#lib/softphone/jssip.ts');

const config = {
	socketUrl: 'wss://pbx.example.com/ws/sip?device=web1',
	uri: 'sip:dev-web1@pbx.example.com',
	username: 'dev-web1',
	password: 'pw-1',
	displayName: 'Ada Lang',
	reconnectMinSeconds: 1,
	reconnectMaxSeconds: 30
};

beforeEach(() => {
	made.ua = [];
	made.sockets = [];
});

describe('the JsSIP adapter', () => {
	test('configures JsSIP with the device, its socket and no session timers', () => {
		const ua = createJsSIPUA(config);
		const js = made.ua[0]!;
		expect(made.sockets[0]!.url).toBe(config.socketUrl);
		expect(js.config).toMatchObject({
			uri: config.uri,
			authorization_user: 'dev-web1',
			password: 'pw-1',
			display_name: 'Ada Lang',
			register: true,
			session_timers: false,
			connection_recovery_min_interval: 1,
			connection_recovery_max_interval: 30
		});
		ua.setPassword('pw-2');
		expect(js.set_).toEqual([['password', 'pw-2']]);
		ua.reconnect();
		expect(made.sockets[0]!.disconnected).toBe(1);
	});

	test('passes on the socket and registration events with their codes', () => {
		const ua = createJsSIPUA(config);
		const js = made.ua[0]!;
		const seen: unknown[] = [];
		ua.on('disconnected', (code) => seen.push(['disconnected', code]));
		ua.on('registrationFailed', (status) => seen.push(['failed', status]));
		js.emit('disconnected', { code: 4401 });
		js.emit('disconnected', {});
		js.emit('registrationFailed', { response: { status_code: 403 } });
		js.emit('registrationFailed', {});
		expect(seen).toEqual([
			['disconnected', 4401],
			['disconnected', 1006],
			['failed', 403],
			['failed', 0]
		]);
	});

	test('hands on incoming calls only, with the caller', () => {
		const ua = createJsSIPUA(config);
		const js = made.ua[0]!;
		const calls: { remote: unknown; direction: string }[] = [];
		ua.on('incoming', (s) => calls.push({ remote: s.remote, direction: s.direction }));
		const inbound = new FakeRTC();
		inbound.direction = 'incoming';
		js.emit('newRTCSession', { originator: 'local', session: new FakeRTC() });
		js.emit('newRTCSession', { originator: 'remote', session: inbound });
		expect(calls).toEqual([{ remote: { number: '202', name: 'Ben Kohl' }, direction: 'incoming' }]);
	});

	test('maps how a session ended, an answer elsewhere included', () => {
		const ua = createJsSIPUA(config);
		const s = ua.call('202', {} as MediaStream);
		const rtc = (s as unknown as { rtc: FakeRTC }).rtc;
		const ends: unknown[] = [];
		s.on('ended', (e) => ends.push(e));
		rtc.emit('failed', { originator: 'remote', cause: 'Busy', message: { status_code: 486 } });
		rtc.emit('failed', {
			originator: 'remote',
			cause: 'Canceled',
			message: { getHeader: () => 'SIP;cause=200;text="Call completed elsewhere"' }
		});
		rtc.emit('ended', { originator: 'local', cause: 'Terminated' });
		rtc.emit('failed', { originator: 'system', cause: 'Request Timeout' });
		expect(ends).toEqual([
			{ by: 'remote', status: 486, cause: 'busy' },
			{ by: 'remote', status: 0, cause: 'answered_elsewhere' },
			{ by: 'local', status: 0, cause: 'terminated' },
			{ by: 'system', status: 0, cause: 'request_timeout' }
		]);
	});

	test('says whether a 183 brought early media, and passes the far end holding', () => {
		const ua = createJsSIPUA(config);
		const s = ua.call('202', {} as MediaStream);
		const rtc = (s as unknown as { rtc: FakeRTC }).rtc;
		const seen: unknown[] = [];
		s.on('progress', (early) => seen.push(['progress', early]));
		s.on('remoteHold', (held) => seen.push(['hold', held]));
		rtc.emit('progress', { response: { status_code: 180 } });
		rtc.emit('progress', { response: { status_code: 183, body: 'v=0' } });
		rtc.emit('hold', { originator: 'local' });
		rtc.emit('hold', { originator: 'remote' });
		rtc.emit('unhold', { originator: 'remote' });
		expect(seen).toEqual([
			['progress', false],
			['progress', true],
			['hold', true],
			['hold', false]
		]);
	});

	test('sends keys as RFC 4733, refers with Replaces and renegotiates with an ICE restart', () => {
		const ua = createJsSIPUA(config);
		const a = ua.call('202', {} as MediaStream);
		const b = ua.call('203', {} as MediaStream);
		const ra = (a as unknown as { rtc: FakeRTC }).rtc;
		const rb = (b as unknown as { rtc: FakeRTC }).rtc;
		a.sendDTMF('12#');
		a.refer('203', b);
		a.renegotiate();
		expect(ra.calls.find(([m]) => m === 'sendDTMF')![1]).toEqual([
			'12#',
			{ transportType: 'RFC2833', duration: 100, interToneGap: 70 }
		]);
		const refer = ra.calls.find(([m]) => m === 'refer')![1] as [string, { replaces: unknown }];
		expect(refer[0]).toBe('203');
		expect(refer[1].replaces).toBe(rb);
		const reneg = ra.calls.find(([m]) => m === 'renegotiate')![1] as [{ rtcOfferConstraints: unknown }];
		expect(reneg[0].rtcOfferConstraints).toEqual({ iceRestart: true });
	});
});
