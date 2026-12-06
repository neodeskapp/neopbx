// @vitest-environment jsdom
import { describe, expect, it } from 'vitest';
import type { Plan } from '../../src/detect.ts';
import { Linkifier } from '../../src/linkify.ts';
import de from '../../../../neopbx-server/numbering/countries/de.json' with { type: 'json' };

const DE = de as Plan;
const t = (key: string, vars?: Record<string, string | number>) => `${key} ${vars?.number ?? ''}`.trim();

function page(html: string, max?: number) {
	document.body.innerHTML = html;
	const l = new Linkifier(document, DE, [DE], t, max);
	l.scan(document.body);
	return [...document.querySelectorAll<HTMLAnchorElement>('a.neopbx-click-to-call')];
}

describe('links on a page', () => {
	it('turn numbers in text into tel: links and keep the text around them', () => {
		const links = page('<p>Support: +49 30 23125000, sales 030 23125100.</p>');
		expect(links.map((a) => a.getAttribute('href'))).toEqual(['tel:+493023125000', 'tel:03023125100']);
		expect(links[0]!.dataset.neopbxNumber).toBe('+493023125000');
		expect(links[0]!.title).toBe('extension.link_title +49 30 23125000');
		expect(document.querySelector('p')!.textContent).toBe('Support: +49 30 23125000, sales 030 23125100.');
	});

	it('leave links, form fields, code and editable text alone', () => {
		const links = page(
			'<a href="/x">+49 30 23125000</a><input value="+49 30 23125000"><textarea>+49 30 23125000</textarea><code>+49 30 23125000</code><div contenteditable="true">+49 30 23125000</div><button>+49 30 23125000</button>'
		);
		expect(links).toEqual([]);
	});

	it('stop at the most links a page may get', () => {
		expect(page('<p>+49 30 23125000 and +49 30 23125001 and +49 30 23125002</p>', 2)).toHaveLength(2);
	});
});
