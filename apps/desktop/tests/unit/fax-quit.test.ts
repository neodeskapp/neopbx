import { describe, expect, it } from 'vitest';
import { quitWithPrintouts, type Ask } from '../../src/fax/fax-quit.ts';
import type { T } from '../../src/strings.ts';

const tr: T = (key, vars) => (vars ? `${key} ${JSON.stringify(vars)}` : key);

function asker(answer: number) {
	const asked: Parameters<Ask>[0][] = [];
	const ask: Ask = async (o) => {
		asked.push(o);
		return answer;
	};
	return { ask, asked };
}

describe('quitting while printouts wait', () => {
	it('nothing waits: the app quits without asking', async () => {
		const a = asker(0);
		expect(await quitWithPrintouts(0, tr, a.ask)).toBe(true);
		expect(a.asked).toEqual([]);
	});

	it('printouts wait: asked once, with how many, and Go back first', async () => {
		const a = asker(0);
		expect(await quitWithPrintouts(2, tr, a.ask)).toBe(false);
		expect(a.asked).toEqual([
			{
				message: 'desktop.fax_quit_waiting_other {"count":2}',
				buttons: ['desktop.fax_quit_back', 'desktop.fax_quit_discard'],
				defaultId: 0,
				cancelId: 0
			}
		]);
	});

	it('the person chooses to discard: the app quits', async () => {
		const a = asker(1);
		expect(await quitWithPrintouts(1, tr, a.ask)).toBe(true);
		expect(a.asked[0]!.message).toBe('desktop.fax_quit_waiting_one');
	});
});
