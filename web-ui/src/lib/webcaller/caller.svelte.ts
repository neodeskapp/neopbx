/**
 * The web caller app's state: one softphone for the tab (lib/softphone),
 * the person's profile (extension, what this server offers, push), the
 * names of the numbers calls show, the colleagues with their presence and
 * the favourites. The caller layout starts it once; its pages read it.
 *
 *   caller.start();                    // the layout, once
 *   caller.phone?.snapshot.calls       // what the pages show
 *   await caller.dial('202');
 */

import { ApiError } from '#lib/api/client.ts';
import { lookupNumber, type PhonebookLookup } from '#lib/api/phonebook.ts';
import {
	getDeviceKeys,
	listPresence,
	setDeviceKeys,
	type DeviceKey,
	type PresenceEntry
} from '#lib/api/presence.ts';
import { getWebCallerProfile, type WebCallerProfile } from '#lib/api/webcaller.ts';
import { liveCalls, mergeCalls } from '#lib/api/calls.ts';
import { controlCallRecording } from '#lib/api/recordings.ts';
import { onConsoleEvents, startLiveEvents } from '#lib/shell/live-events.svelte.ts';
import { poll } from '#lib/state/live.ts';
import { browserSoftphoneDeps } from '#lib/softphone/browser.ts';
import { setRingTone } from '#lib/softphone/media.ts';
import { SoftphoneState } from '#lib/softphone/softphone.svelte.ts';
import type { SoftphoneDeps } from '#lib/softphone/softphone.ts';
import type { CallSnapshot, Snapshot } from '#lib/softphone/types.ts';
import { readPref, writePref } from '#lib/util/storage.ts';
import { engineCallFor } from './callmatch.ts';
import { favouriteIds, toggleFavourite } from './favourites.ts';

/** Per-browser preferences of the web caller. */
export const CALLER_PREF = {
	ringTone: 'neopbx_ring_tone'
} as const;

export interface IncomingHooks {
	/** A call started ringing here: announce it, notify when hidden */
	onIncoming?(call: CallSnapshot): void;
}

class Caller {
	phone = $state.raw<SoftphoneState | null>(null);
	profile = $state.raw<WebCallerProfile | null>(null);
	profileFailed = $state(false);
	/** Lookups by the number a call shows */
	names = $state.raw<Record<string, PhonebookLookup>>({});
	colleagues = $state.raw<PresenceEntry[]>([]);
	colleaguesState = $state<'loading' | 'ready' | 'error'>('loading');
	favKeys = $state.raw<DeviceKey[]>([]);
	favMax = $state(0);
	/** A call a push notification asked to take, by the engine's id */
	answerCall = $state<string | null>(null);
	/** A number to put into the dial field: /phone?dial= or the desktop app's phone link */
	prefill = $state<string | null>(null);

	private stops: (() => void)[] = [];
	private seenRinging = new Set<string>();
	private hooks: IncomingHooks = {};
	private pending = new Map<string, Promise<void>>();

	/** Starts the softphone, the profile and the colleagues. */
	start(deps?: SoftphoneDeps, hooks: IncomingHooks = {}): void {
		if (this.phone) return;
		this.hooks = hooks;
		setRingTone(readPref(CALLER_PREF.ringTone) ?? 'chord');
		const phone = new SoftphoneState(deps ?? browserSoftphoneDeps());
		this.phone = phone;
		this.stops.push(phone.phone.subscribe((s) => this.follow(s)));
		phone.start();
		void this.loadProfile();
		startLiveEvents();
		this.stops.push(poll(() => this.loadColleagues(), { every: 15_000 }));
		this.stops.push(
			onConsoleEvents((ev) => {
				if (ev.type === 'extension.presence' || ev.type === 'presence_changed' || ev.type === 'resync') {
					void this.loadColleagues();
				}
			})
		);
	}

	stop(): void {
		for (const s of this.stops.splice(0)) s();
		this.phone?.destroy();
		this.phone = null;
		this.seenRinging.clear();
	}

	async loadProfile(): Promise<void> {
		try {
			this.profile = await getWebCallerProfile();
			this.profileFailed = false;
			if (this.profile.web_device_id) await this.loadFavourites();
		} catch {
			this.profileFailed = true;
		}
	}

	/** The colleagues the person may see, with their presence. */
	async loadColleagues(): Promise<void> {
		try {
			const all: PresenceEntry[] = [];
			for (let offset = 0; ; offset += 500) {
				const page = await listPresence({ limit: 500, offset });
				all.push(...page.items);
				if (!page.items.length || all.length >= page.total) break;
			}
			this.colleagues = all;
			this.colleaguesState = 'ready';
		} catch {
			if (this.colleaguesState === 'loading') this.colleaguesState = 'error';
		}
	}

	/** The web device's id: from the profile, else from the credentials. */
	get deviceId(): string | null {
		return this.profile?.web_device_id ?? null;
	}

	async loadFavourites(): Promise<void> {
		const id = this.deviceId;
		if (!id) return;
		try {
			const keys = await getDeviceKeys(id);
			this.favKeys = keys.keys;
			this.favMax = keys.max_keys;
		} catch {
			/* the favourites stay as they were */
		}
	}

	get favourites(): PresenceEntry[] {
		const by = new Map(this.colleagues.map((c) => [c.extension_id, c]));
		return favouriteIds(this.favKeys)
			.map((id) => by.get(id))
			.filter((c): c is PresenceEntry => !!c);
	}

	isFavourite(extensionId: string): boolean {
		return favouriteIds(this.favKeys).includes(extensionId);
	}

	/** Adds or removes a favourite; throws the server's refusal. */
	async toggleFavourite(c: PresenceEntry): Promise<boolean> {
		const id = this.deviceId;
		if (!id) throw new ApiError('', 0, { code: 'no_device' });
		const next = toggleFavourite(this.favKeys, c.extension_id, c.name, this.favMax || 36);
		const saved = await setDeviceKeys(id, next);
		this.favKeys = saved.keys;
		return this.isFavourite(c.extension_id);
	}

	/** Looks a number up once; the answer lands in names. */
	lookup(number: string): Promise<void> {
		if (!number || this.names[number]) return Promise.resolve();
		const known = this.pending.get(number);
		if (known) return known;
		const p = lookupNumber(number)
			.catch(async (error: unknown) => {
				// The browser can see a call before the engine exposes it.
				if (!(error instanceof ApiError) || error.code !== 'call_not_found') throw error;
				await new Promise<void>((resolve) => setTimeout(resolve, 750));
				return lookupNumber(number);
			})
			.then((l) => {
				this.names = { ...this.names, [number]: l };
			})
			.catch(() => undefined)
			.finally(() => this.pending.delete(number));
		this.pending.set(number, p);
		return p;
	}

	/** The name to show for a number: the lookup's, else the call's own. */
	nameOf(number: string, fallback = ''): string {
		const l = this.names[number];
		return l?.name || fallback;
	}

	/** Places a call; the softphone's errors come through. */
	async dial(input: string): Promise<string> {
		if (!this.phone) throw new Error('webcaller: not started');
		return this.phone.phone.call(input);
	}

	/** Picks up the call ringing at an extension (directed pickup). */
	pickup(number: string): Promise<string> {
		const code = this.profile?.features.pickup_code ?? '*20*';
		return this.dial(code + number);
	}

	/**
	 * Joins two of the softphone's calls into a call of three through the
	 * engine. The first call goes on in the browser; the second ends when
	 * its party moves over.
	 */
	async merge(first: CallSnapshot, second: CallSnapshot): Promise<void> {
		const device = this.deviceId;
		if (!device) throw new ApiError('', 0, { code: 'no_device' });
		const live = (await liveCalls()).items;
		const a = engineCallFor(first, live, device);
		const b = engineCallFor(second, live, device);
		if (!a || !b) throw new ApiError('', 404, { code: 'call_not_found' });
		await mergeCalls(a, b);
		this.phone?.phone.resume(first.id);
	}

	/**
	 * Starts or stops recording one of the softphone's calls through the
	 * engine's recorder (POST /api/calls/{id}/recording) and answers
	 * whether the call records now.
	 */
	async record(call: CallSnapshot, on: boolean): Promise<boolean> {
		const device = this.deviceId;
		if (!device) throw new ApiError('', 0, { code: 'no_device' });
		const id = engineCallFor(call, (await liveCalls()).items, device);
		if (!id) throw new ApiError('', 404, { code: 'call_not_found' });
		return (await controlCallRecording(id, on ? 'start' : 'stop')).recording;
	}

	/** Remembers the ring tone and plays it from the next call on. */
	chooseRingTone(id: string): void {
		writePref(CALLER_PREF.ringTone, id);
		setRingTone(id);
	}

	private follow(s: Snapshot): void {
		// The first sign-in makes the web device: read the profile again to
		// learn its id
		if (s.registration === 'registered' && this.profile && !this.profile.web_device_id)
			void this.loadProfile();
		const ringing = s.calls.filter((c) => c.state === 'ringing_in');
		for (const c of ringing) {
			if (this.seenRinging.has(c.id)) continue;
			this.seenRinging.add(c.id);
			void this.lookup(c.remote.number);
			this.hooks.onIncoming?.(c);
		}
		for (const id of [...this.seenRinging]) {
			if (!s.calls.some((c) => c.id === id)) this.seenRinging.delete(id);
		}
		for (const c of s.calls) if (c.direction === 'outgoing') void this.lookup(c.remote.number);
	}
}

export const caller = new Caller();
