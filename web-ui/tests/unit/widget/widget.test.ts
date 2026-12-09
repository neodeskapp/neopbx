import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import path from 'node:path';
import { beforeAll, beforeEach, describe, expect, test, vi } from 'vitest';

// The live chat widget's script (neopbx-server/widget/assets/widget.js):
// plain JavaScript without a build, loaded here as a page would, but
// without booting from a script tag.

type WidgetLib = {
	pickLanguage(list: string[]): string;
	sha256(text: string): number[];
	zeroBits(h: number[], bits: number): boolean;
	solve(token: string, bits: number, done: (answer: string) => void): void;
	Widget: new (
		base: string,
		key: string,
		mount: HTMLElement
	) => {
		start(): Promise<void>;
		launcher: HTMLButtonElement;
		panel: HTMLElement;
	};
};
type CallLib = {
	parse(text: string): { status?: number; method?: string; headers: Record<string, string[]>; body: string };
};

const assets = path.resolve(__dirname, '../../../../neopbx-server/widget/assets');
const asset = (name: string) => readFileSync(path.join(assets, name), 'utf8');
const en = JSON.parse(asset('lang/en.json'));
const ar = JSON.parse(asset('lang/ar.json'));
let lib: WidgetLib;
let call: CallLib;

beforeAll(() => {
	(window as unknown as { __neopbxWidgetNoBoot: boolean }).__neopbxWidgetNoBoot = true;
	// Run the scripts as classic scripts, the way a page loads them.
	window.eval(asset('widget.js'));
	window.eval(asset('call.js'));
	lib = (window as unknown as { NeoPBXWidget: WidgetLib }).NeoPBXWidget;
	call = (window as unknown as { NeoPBXWidgetCall: CallLib }).NeoPBXWidgetCall;
});

function hex(words: number[]): string {
	return words.map((w) => (w >>> 0).toString(16).padStart(8, '0')).join('');
}

describe('the proof of work', () => {
	test('hashes like SHA-256', () => {
		for (const text of ['', 'abc', 'a'.repeat(55), 'a'.repeat(56), 'a'.repeat(200), 'Grüße, 你好:42']) {
			expect(hex(lib.sha256(text))).toBe(createHash('sha256').update(text, 'utf8').digest('hex'));
		}
	});

	test('finds an answer the server accepts', async () => {
		const challenge = '1.1796565520.10.abc.def';
		const answer = await new Promise<string>((resolve) => lib.solve(challenge, 10, resolve));
		const sum = createHash('sha256').update(`${challenge}:${answer}`).digest();
		expect(sum.readUInt32BE(0) >>> 22).toBe(0);
	});
});

describe('the language', () => {
	test.each([
		[['de-DE', 'en'], 'de'],
		[['zh-Hant-TW'], 'zh-TW'],
		[['zh-CN'], 'zh'],
		[['no'], 'nb'],
		[['pt-BR'], 'pt'],
		[['xx', 'fr-CA'], 'fr'],
		[['tlh'], 'en']
	])('%j is %s', (list, want) => {
		expect(lib.pickLanguage(list)).toBe(want);
	});
});

type Reply = { status?: number; body: unknown };

// server answers the widget's requests from a table of paths.
function server(routes: Record<string, (body: Record<string, unknown>) => Reply>) {
	const calls: { path: string; body: Record<string, unknown>; init?: RequestInit }[] = [];
	const fetch = vi.fn(async (url: string, init?: RequestInit) => {
		const path = new URL(url).pathname;
		const body = init?.body ? JSON.parse(String(init.body)) : {};
		calls.push({ path, body, init });
		const key = Object.keys(routes).find((k) => path.endsWith(k));
		const r = key ? routes[key]!(body) : { status: 404, body: { success: false, code: 'not_found' } };
		return new Response(JSON.stringify(r.body), { status: r.status ?? 200 });
	});
	vi.stubGlobal('fetch', fetch);
	return calls;
}

const look = {
	color: '#1f5fbf',
	position: 'end',
	style: 'bubble',
	theme: 'auto',
	show_on_mobile: true,
	agent_display: 'first',
	agent_name: ''
};
function config(over: Record<string, unknown> = {}) {
	return {
		success: true,
		data: {
			name: 'Website',
			language: 'en',
			online: true,
			call_online: false,
			texts: { title: '', greeting_online: '', greeting_offline: '', privacy_notice: '' },
			look,
			prechat: { name: 'optional', email: 'off', phone: 'off' },
			offline_form: true,
			ratings_enabled: true,
			transcript_enabled: true,
			challenge: 'off',
			max_message_runes: 2000,
			...over
		}
	};
}

async function mounted() {
	const host = document.createElement('div');
	document.body.appendChild(host);
	let root!: ShadowRoot;
	host.attachShadow = () => {
		root = HTMLElement.prototype.attachShadow.call(host, { mode: 'open' });
		return root;
	};
	const w = new lib.Widget('https://pbx.fernhill.example', 'k1', host);
	await w.start();
	return { w, root: () => root };
}

beforeEach(() => {
	sessionStorage.clear();
	document.body.textContent = '';
	vi.unstubAllGlobals();
});

describe('the widget', () => {
	test('opens a chat, sends with the token and shows answers as text', async () => {
		const hostile = '<img src=x onerror="window.pwned=1">';
		let polls = 0;
		const calls = server({
			'/config': () => ({ body: config() }),
			'/lang/en.json': () => ({ body: en }),
			'/challenge': () => ({ body: { success: true, data: { kind: 'off', token: '', bits: 0 } } }),
			'/sessions': () => ({ status: 201, body: { success: true, data: { token: 'npv_t', waiting: true } } }),
			'/poll': () => {
				polls++;
				return polls === 1
					? {
							body: {
								success: true,
								data: {
									messages: [
										{ id: '2', direction: 'out', author: 'Mira', text: hostile, code: '', created_at: '' }
									],
									ended: false,
									waiting: false
								}
							}
						}
					: { body: { success: true, data: { messages: [], ended: true, waiting: false } } };
			}
		});
		const { w, root } = await mounted();
		expect(w.launcher.getAttribute('aria-label')).toBe(en.open);
		expect(w.panel.hidden).toBe(true);
		w.launcher.click();
		expect(w.panel.hidden).toBe(false);
		expect(w.launcher.getAttribute('aria-expanded')).toBe('true');
		const form = root().querySelector('form') as HTMLFormElement;
		(form.querySelector('input[name=name]') as HTMLInputElement).value = 'Pia';
		(form.querySelector('textarea') as HTMLTextAreaElement).value = 'Hello';
		form.dispatchEvent(new Event('submit', { cancelable: true }));
		await vi.waitFor(() => expect(root().textContent).toContain(hostile));
		expect(root().querySelector('img')).toBeNull();
		expect((window as unknown as { pwned?: number }).pwned).toBeUndefined();
		const start = calls.find((c) => c.path.endsWith('/sessions'))!;
		expect(start.body).toMatchObject({ name: 'Pia', text: 'Hello', language: 'en' });
		expect(start.init?.credentials).toBe('omit');
		expect(new Headers(start.init?.headers).get('Content-Type')).toMatch(/^text\/plain/);
		expect(sessionStorage.getItem('neopbx-widget:k1')).toBeNull();
		await vi.waitFor(() => expect(root().textContent).toContain(en.rate_question));
		const poll = calls.find((c) => c.path.endsWith('/poll'))!;
		expect(poll.body.token).toBe('npv_t');
		expect(document.cookie).toBe('');
	});

	test('shows the offline form when nobody is there', async () => {
		const calls = server({
			'/config': () => ({ body: config({ online: false }) }),
			'/lang/en.json': () => ({ body: en }),
			'/challenge': () => ({ body: { success: true, data: { kind: 'off', token: '', bits: 0 } } }),
			'/offline': () => ({ status: 201, body: { success: true, data: { done: true } } })
		});
		const { w, root } = await mounted();
		w.launcher.click();
		expect(root().textContent).toContain(en.greeting_offline);
		const form = root().querySelector('form') as HTMLFormElement;
		const fields = ['name', 'email'].map((n) => form.querySelector(`input[name=${n}]`) as HTMLInputElement);
		expect(fields.every((f) => f.required)).toBe(true);
		fields[0]!.value = 'Pia';
		fields[1]!.value = 'pia@fernhill.example';
		(form.querySelector('textarea') as HTMLTextAreaElement).value = 'Call me';
		form.dispatchEvent(new Event('submit', { cancelable: true }));
		await vi.waitFor(() => expect(root().textContent).toContain(en.offline_sent));
		expect(calls.find((c) => c.path.endsWith('/offline'))!.body).toMatchObject({
			name: 'Pia',
			email: 'pia@fernhill.example',
			text: 'Call me'
		});
	});

	test('a full widget asks the visitor to try later and offers only the offline form', async () => {
		server({
			'/config': () => ({ body: config({ busy: true }) }),
			'/lang/en.json': () => ({ body: en })
		});
		const { w, root } = await mounted();
		w.launcher.click();
		expect(root().textContent).toContain(en.busy);
		expect(root().querySelectorAll('form')).toHaveLength(1);
		expect(root().querySelector('button.pr')?.textContent).toBe(en.offline_send);
	});

	test('a full widget without an offline form shows no form', async () => {
		server({
			'/config': () => ({ body: config({ busy: true, offline_form: false }) }),
			'/lang/en.json': () => ({ body: en })
		});
		const { w, root } = await mounted();
		w.launcher.click();
		expect(root().textContent).toContain(en.busy);
		expect(root().querySelector('form')).toBeNull();
	});

	test('a chat nobody answered in time ends with the offline form', async () => {
		let polls = 0;
		server({
			'/config': () => ({ body: config() }),
			'/lang/en.json': () => ({ body: en }),
			'/challenge': () => ({ body: { success: true, data: { kind: 'off', token: '', bits: 0 } } }),
			'/sessions': () => ({ status: 201, body: { success: true, data: { token: 'npv_t', waiting: true } } }),
			'/poll': () => {
				polls++;
				const messages =
					polls === 1
						? [{ id: '2', direction: 'system', author: '', text: '', code: 'missed', created_at: '' }]
						: [];
				return { body: { success: true, data: { messages, ended: true, waiting: true } } };
			}
		});
		const { w, root } = await mounted();
		w.launcher.click();
		const form = root().querySelector('form') as HTMLFormElement;
		(form.querySelector('textarea') as HTMLTextAreaElement).value = 'Hello';
		form.dispatchEvent(new Event('submit', { cancelable: true }));
		await vi.waitFor(() => expect(root().textContent).toContain(en.missed));
		await vi.waitFor(() => expect(root().querySelector('button.pr')?.textContent).toBe(en.offline_send));
		expect(root().textContent).not.toContain(en.rate_question);
	});

	test('a refusal as busy says to try later', async () => {
		server({
			'/config': () => ({ body: config() }),
			'/lang/en.json': () => ({ body: en }),
			'/challenge': () => ({ body: { success: true, data: { kind: 'off', token: '', bits: 0 } } }),
			'/sessions': () => ({ status: 429, body: { success: false, code: 'widget_busy', error: 'x' } })
		});
		const { w, root } = await mounted();
		w.launcher.click();
		const form = root().querySelector('form') as HTMLFormElement;
		(form.querySelector('textarea') as HTMLTextAreaElement).value = 'Hello';
		form.dispatchEvent(new Event('submit', { cancelable: true }));
		await vi.waitFor(() => expect(root().querySelector('[role=alert]')?.textContent).toBe(en.busy));
	});

	test('reads right to left in Arabic and keeps the page out', async () => {
		server({
			'/config': () => ({ body: config({ language: 'ar' }) }),
			'/lang/ar.json': () => ({ body: ar })
		});
		const { root } = await mounted();
		const w = root().querySelector('.w') as HTMLElement;
		expect(w.getAttribute('dir')).toBe('rtl');
		expect(w.getAttribute('lang')).toBe('ar');
		expect(root().querySelector('button.l')?.getAttribute('aria-label')).toBe(ar.open);
	});

	test('says why when the server refuses', async () => {
		server({
			'/config': () => ({ body: config() }),
			'/lang/en.json': () => ({ body: en }),
			'/challenge': () => ({ body: { success: true, data: { kind: 'off', token: '', bits: 0 } } }),
			'/sessions': () => ({ status: 429, body: { success: false, code: 'widget_rate_limited', error: 'x' } })
		});
		const { w, root } = await mounted();
		w.launcher.click();
		const form = root().querySelector('form') as HTMLFormElement;
		(form.querySelector('textarea') as HTMLTextAreaElement).value = 'Hello';
		form.dispatchEvent(new Event('submit', { cancelable: true }));
		await vi.waitFor(() => expect(root().querySelector('[role=alert]')?.textContent).toBe(en.error_rate));
	});
});

describe('the call script', () => {
	test('reads SIP messages with compact headers', () => {
		const m = call.parse(
			'SIP/2.0 200 OK\r\nv: SIP/2.0/WSS a;branch=z9hG4bK1\r\nf: <sip:gst-w1-1@x>;tag=1\r\nt: <sip:call@x>;tag=2\r\nCSeq: 1 INVITE\r\nm: <sip:call@127.0.0.1:5060>\r\n\r\nv=0\r\n'
		);
		expect(m.status).toBe(200);
		expect(m.headers.to?.[0]).toBe('<sip:call@x>;tag=2');
		expect(m.headers.contact?.[0]).toBe('<sip:call@127.0.0.1:5060>');
		expect(m.body).toBe('v=0\r\n');
		expect(call.parse('BYE sip:gst-w1-1@x SIP/2.0\r\nCSeq: 2 BYE\r\n\r\n').method).toBe('BYE');
	});
});
