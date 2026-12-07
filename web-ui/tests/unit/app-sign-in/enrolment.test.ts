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
		const state = new EnrolmentState(issue);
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

	it('ignores a pending request when the section is closed', async () => {
		const state = new EnrolmentState(async () => ({
			link: 'neopbx://enrol#example',
			expires_at: new Date(Date.now() + 300000).toISOString()
		}));
		const pending = state.create();
		state.clear();
		await pending;
		expect(state.current).toBeNull();
		expect(state.busy).toBe(false);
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
