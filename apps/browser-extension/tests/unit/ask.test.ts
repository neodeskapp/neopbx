import { describe, expect, it } from 'vitest';
import {
	answer,
	ask,
	ASK_LIFETIME_MS,
	callFromPage,
	isEmergencyNumber,
	pendingCall,
	REMEMBER_MAX,
	type AskDeps
} from '../../src/ask.ts';

function deps() {
	const store = new Map<string, unknown>();
	const calls: string[] = [];
	const opened: string[] = [];
	let next = 0;
	let clock = 1_000_000;
	const d: AskDeps = {
		session: {
			get: async (keys) => Object.fromEntries(keys.filter((k) => store.has(k)).map((k) => [k, store.get(k)])),
			set: async (v) => {
				for (const [k, x] of Object.entries(v)) store.set(k, structuredClone(x));
			},
			remove: async (keys) => {
				for (const k of keys) store.delete(k);
			}
		},
		open: async (id) => {
			opened.push(id);
		},
		call: async (number) => {
			calls.push(number);
			return { ok: true, text: `calling ${number}` };
		},
		newId: () => `id${++next}`,
		now: () => clock
	};
	return { d, calls, opened, store, tick: (ms: number) => (clock += ms) };
}

const SITE = 'https://shop.example';

describe('a call from a page', () => {
	it('asks first and calls only after the person chose Call', async () => {
		const { d, calls, opened } = deps();
		expect(await callFromPage('+493023125000', SITE, 7, d)).toBeNull();
		expect(calls).toEqual([]);
		expect(opened).toEqual(['id1']);
		expect(await pendingCall('id1', d)).toMatchObject({
			number: '+493023125000',
			site: SITE,
			emergency: false,
			tab: 7
		});
		const r = await answer('id1', true, d);
		expect(r?.outcome).toEqual({ ok: true, text: 'calling +493023125000' });
		expect(calls).toEqual(['+493023125000']);
	});

	it('calls the same number on the same site at once after that, and asks again elsewhere', async () => {
		const { d, calls, opened } = deps();
		await callFromPage('03023125100', SITE, 1, d);
		await answer('id1', true, d);
		expect(await callFromPage('03023125100', SITE, 1, d)).toEqual({ ok: true, text: 'calling 03023125100' });
		expect(calls).toEqual(['03023125100', '03023125100']);
		expect(await callFromPage('03023125100', 'https://other.example', 1, d)).toBeNull();
		expect(await callFromPage('03023125101', SITE, 1, d)).toBeNull();
		expect(opened).toHaveLength(3);
	});

	it('never calls an emergency number without asking, even after Call', async () => {
		const { d, calls, opened, store } = deps();
		for (const n of ['112', '+112', '911', '110']) {
			expect(isEmergencyNumber(n)).toBe(true);
			expect(await callFromPage(n, SITE, 1, d)).toBeNull();
			const id = opened.at(-1)!;
			expect((await pendingCall(id, d))?.emergency).toBe(true);
			await answer(id, true, d);
			expect(await callFromPage(n, SITE, 1, d)).toBeNull();
		}
		expect(calls).toEqual(['112', '+112', '911', '110']);
		expect(store.get('asked_ok') ?? []).toEqual([]);
	});

	it('drops the call on Cancel and answers each request once', async () => {
		const { d, calls } = deps();
		await callFromPage('+493023125000', SITE, 1, d);
		expect(await answer('id1', false, d)).toMatchObject({ outcome: null });
		expect(await answer('id1', true, d)).toBeNull();
		expect(await pendingCall('id1', d)).toBeNull();
		expect(calls).toEqual([]);
		expect(await callFromPage('+493023125000', SITE, 1, d)).toBeNull();
	});

	it('lets a request run out', async () => {
		const { d, calls, tick } = deps();
		await ask('+493023125000', SITE, 1, d);
		tick(ASK_LIFETIME_MS);
		expect(await answer('id1', true, d)).toBeNull();
		expect(calls).toEqual([]);
	});

	it('ignores a forged pending entry and keeps its memory bounded', async () => {
		const { d, store, calls } = deps();
		store.set('ask:forged', { number: '+493023125000' });
		expect(await answer('forged', true, d)).toBeNull();
		for (let i = 0; i < REMEMBER_MAX + 20; i++) {
			await callFromPage(
				`+4930231250${String(i).padStart(2, '0')}`.slice(0, 15),
				`https://s${i}.example`,
				1,
				d
			);
			await answer(`id${i + 1}`, true, d);
		}
		expect((store.get('asked_ok') as string[]).length).toBe(REMEMBER_MAX);
		expect(calls).toHaveLength(REMEMBER_MAX + 20);
	});
});
