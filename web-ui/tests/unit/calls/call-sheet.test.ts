/**
 * The call sheet's facts: a call that was never answered says so, and one
 * that is still up has no end, in words instead of a blank row.
 */
import fs from 'node:fs';
import path from 'node:path';
import { render, screen, cleanup, within } from '@testing-library/svelte';
import { afterEach, beforeEach, expect, test, vi } from 'vitest';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';

const fixture = JSON.parse(
	fs.readFileSync(path.resolve(__dirname, '../../fixtures/calls/call.json'), 'utf8')
).data;
const answered = JSON.parse(
	fs.readFileSync(path.resolve(__dirname, '../../fixtures/calls/call-answered.json'), 'utf8')
).data;

let current: unknown = fixture;
vi.mock('../../../src/lib/api/calls.ts', async (orig) => ({
	...(await orig<typeof import('../../../src/lib/api/calls.ts')>()),
	getCall: vi.fn(async () => current)
}));

beforeEach(() =>
	setStrings('en', 'ltr', {
		calls: {
			answered_at: 'Answered',
			ended_at: 'Ended',
			not_answered: 'Not answered',
			sheet_title: '{from} to {to}'
		}
	})
);
afterEach(() => cleanup());

const names = { extension: () => '', trunk: () => '', department: () => '' };

/** The value cell next to a fact's label */
function fact(label: string): HTMLElement {
	const term = screen.getAllByText(label).find((el) => el.tagName === 'DT');
	if (!term) throw new Error(`no fact ${label}`);
	return term.nextElementSibling as HTMLElement;
}

async function show(call: unknown) {
	current = call;
	const CallSheet = (await import('../../../src/routes/(console)/calls/CallSheet.svelte')).default;
	render(CallSheet, { props: { call: call as never, names, onclose: () => {} } });
}

test('a call nobody answered says "Not answered"', async () => {
	await show(fixture);
	expect(await within(fact('Answered')).findByText('Not answered')).toBeInTheDocument();
});

test('a call that is still up shows a dash for its end, and its answer time', async () => {
	await show({ ...answered, ended_at: null });
	expect(within(fact('Answered')).queryByText('Not answered')).toBeNull();
	expect(fact('Answered').querySelector('time')).not.toBeNull();
	expect(fact('Ended').querySelector('time')).toBeNull();
	expect(fact('Ended').textContent?.trim()).not.toBe('');
});
