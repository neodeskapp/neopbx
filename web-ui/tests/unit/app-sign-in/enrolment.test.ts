import { afterEach, describe, expect, it, vi } from 'vitest';
import { EnrolmentState, enrolmentFile } from '#lib/app-sign-in/enrolment.svelte.ts';

describe('phone app enrolment', () => {
	afterEach(() => vi.useRealTimers());

	it('forgets the link when it expires', async () => {
		vi.useFakeTimers();
		const issue = vi.fn(async () => ({
			link: 'neopbx://enrol#example',
			expires_at: new Date(Date.now() + 300000).toISOString()
		}));
		const state = new EnrolmentState(
			issue,
			Date.now,
			vi.fn(async () => undefined)
		);
		await state.create();
		expect(state.current?.link).toBe('neopbx://enrol#example');
		await vi.advanceTimersByTimeAsync(300000);
		expect(state.current).toBeNull();
		expect(state.expired).toBe(true);
		await state.create();
		expect(issue).toHaveBeenCalledTimes(2);
		expect(state.expired).toBe(false);
		state.clear();
	});

	it('replaces the shown code and clears the old link immediately', async () => {
		let resolveSecond!: (value: { link: string; expires_at: string }) => void;
		const issue = vi
			.fn<() => Promise<{ link: string; expires_at: string }>>()
			.mockResolvedValueOnce({
				link: 'neopbx://enrol#v=1&server=https%3A%2F%2Fpbx.example&secret=first',
				expires_at: new Date(Date.now() + 300000).toISOString()
			})
			.mockImplementationOnce(() => new Promise((resolve) => (resolveSecond = resolve)));
		const state = new EnrolmentState(
			issue,
			Date.now,
			vi.fn(async () => undefined)
		);
		await state.create();
		expect(state.current?.link).toContain('secret=first');

		const pending = state.create();
		expect(state.current).toBeNull();
		expect(state.busy).toBe(true);
		resolveSecond({
			link: 'neopbx://enrol#v=1&server=https%3A%2F%2Fpbx.example&secret=second',
			expires_at: new Date(Date.now() + 300000).toISOString()
		});
		await pending;
		expect(state.current?.link).toContain('secret=second');
		expect(state.busy).toBe(false);
		state.clear();
	});

	it('hides the code immediately and cancels it on the server', async () => {
		const issue = vi.fn(async () => ({
			link: 'neopbx://enrol#v=1&server=https%3A%2F%2Fpbx.example&secret=hide-me',
			expires_at: new Date(Date.now() + 300000).toISOString()
		}));
		const cancel = vi.fn(async () => undefined);
		const state = new EnrolmentState(issue, Date.now, cancel);
		await state.create();
		expect(state.current?.link).toContain('secret=hide-me');

		await state.hide();
		expect(state.current).toBeNull();
		expect(state.redeemedName).toBeNull();
		expect(state.expired).toBe(false);
		expect(cancel).toHaveBeenCalledTimes(1);
	});

	it('does not keep the secret when hiding fails on the network', async () => {
		const issue = vi.fn(async () => ({
			link: 'neopbx://enrol#v=1&server=https%3A%2F%2Fpbx.example&secret=hide-fail',
			expires_at: new Date(Date.now() + 300000).toISOString()
		}));
		const cancel = vi.fn(async () => {
			throw new Error('network error');
		});
		const state = new EnrolmentState(issue, Date.now, cancel);
		await state.create();

		await expect(state.hide()).rejects.toThrow('network error');
		expect(state.current).toBeNull();
		expect(state.busy).toBe(false);
	});

	it('clears the code and records the device name when redeemed', async () => {
		vi.useFakeTimers();
		const issue = vi.fn(async () => ({
			link: 'neopbx://enrol#v=1&server=https%3A%2F%2Fpbx.example&secret=redeem-me',
			expires_at: new Date(Date.now() + 300000).toISOString()
		}));
		const state = new EnrolmentState(
			issue,
			Date.now,
			vi.fn(async () => undefined)
		);
		await state.create();

		expect(state.onEvent({ type: 'call.started' })).toBe(false);
		expect(state.current).not.toBeNull();

		expect(
			state.onEvent({
				type: 'app_enrolment.redeemed',
				enrolment: { session_id: 's1', name: 'NeoPBX on Pixel 9', kind: 'mobile' }
			})
		).toBe(true);
		expect(state.current).toBeNull();
		expect(state.expired).toBe(false);
		expect(state.redeemedName).toBe('NeoPBX on Pixel 9');

		// Advancing past the old expiry timer does not flip expired on.
		await vi.advanceTimersByTimeAsync(300000);
		expect(state.expired).toBe(false);
		expect(state.redeemedName).toBe('NeoPBX on Pixel 9');
	});

	it('ignores a pending request when the section is closed', async () => {
		const cancel = vi.fn(async () => undefined);
		const state = new EnrolmentState(
			async () => ({
				link: 'neopbx://enrol#example',
				expires_at: new Date(Date.now() + 300000).toISOString()
			}),
			Date.now,
			cancel
		);
		const pending = state.create();
		state.clear();
		await pending;
		expect(state.current).toBeNull();
		expect(state.busy).toBe(false);
		expect(cancel).not.toHaveBeenCalled();
	});

	it('cancels a pending create if hide is called while it is in flight', async () => {
		let resolveIssue!: (value: { link: string; expires_at: string }) => void;
		const cancel = vi.fn(async () => undefined);
		const state = new EnrolmentState(
			() => new Promise((resolve) => (resolveIssue = resolve)),
			Date.now,
			cancel
		);
		const pending = state.create();
		await state.hide();
		resolveIssue({
			link: 'neopbx://enrol#v=1&server=https%3A%2F%2Fpbx.example&secret=raced',
			expires_at: new Date(Date.now() + 300000).toISOString()
		});
		await pending;
		expect(state.current).toBeNull();
		expect(cancel).toHaveBeenCalledTimes(2);
	});

	it('exports the same link as a single line', async () => {
		const file = enrolmentFile('neopbx://enrol#example');
		expect(file.type).toBe('text/plain;charset=utf-8');
		const text = await new Promise((resolve, reject) => {
			const reader = new FileReader();
			reader.onload = () => resolve(reader.result);
			reader.onerror = reject;
			reader.readAsText(file);
		});
		expect(text).toBe('neopbx://enrol#example\n');
	});
});
