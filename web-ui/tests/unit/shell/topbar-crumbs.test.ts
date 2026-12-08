/**
 * The desktop top bar stays calm: a global search trigger on the start edge
 * and Notifications on the end edge.
 */
import { cleanup, render, screen } from '@testing-library/svelte';
import userEvent from '@testing-library/user-event';
import { afterEach, expect, test, vi } from 'vitest';

vi.mock('$app/paths', () => ({ resolve: (p: string) => '/app' + (p || '/'), asset: (p: string) => '/' + p }));
vi.setConfig({ testTimeout: 60_000 });

afterEach(() => cleanup());

test('the top bar exposes the search trigger with keyboard shortcut metadata', async () => {
	const Topbar = (await import('../../../src/lib/shell/Topbar.svelte')).default;
	const onsearch = vi.fn();
	render(Topbar, { onsearch });
	const trigger = screen.getByRole('button', { name: /search\./ });
	expect(trigger).toHaveAttribute('aria-haspopup', 'dialog');
	expect(trigger).toHaveAttribute('aria-keyshortcuts', 'Control+K Meta+K /');
	await userEvent.click(trigger);
	expect(onsearch).toHaveBeenCalledTimes(1);
});
