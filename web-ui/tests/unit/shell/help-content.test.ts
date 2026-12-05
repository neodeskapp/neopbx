/**
 * The Help panel links NeoPBX's documentation, its source code and the
 * accessibility statement, each in a new tab without access back to the
 * console.
 */
import { cleanup, render, screen } from '@testing-library/svelte';
import { afterEach, expect, test } from 'vitest';
import { DOCS_URL, REPO_URL } from '../../../src/lib/util/links.ts';

afterEach(() => cleanup());

test('the documentation and the source code open in a new tab', async () => {
	const HelpContent = (await import('../../../src/lib/shell/HelpContent.svelte')).default;
	render(HelpContent);
	const docs = screen.getByRole('link', { name: 'help.panel.link_docs' });
	const repo = screen.getByRole('link', { name: 'help.panel.link_repo' });
	expect(docs).toHaveAttribute('href', DOCS_URL);
	expect(repo).toHaveAttribute('href', REPO_URL);
	for (const link of [docs, repo]) {
		expect(link).toHaveAttribute('target', '_blank');
		expect(link.getAttribute('rel')).toMatch(/\bnoopener\b/);
	}
	expect(DOCS_URL).toMatch(/^https:\/\/neopbx\.org\//);
	expect(REPO_URL).toBe('https://github.com/neodeskapp/neopbx');
});

test('Help links the accessibility statement', async () => {
	const HelpContent = (await import('../../../src/lib/shell/HelpContent.svelte')).default;
	render(HelpContent);
	const statement = screen.getByRole('link', { name: 'help.panel.link_accessibility' });
	expect(statement).toHaveAttribute('href', `${DOCS_URL}/project/accessibility`);
	expect(statement).toHaveAttribute('target', '_blank');
});
