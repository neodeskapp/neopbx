// @vitest-environment jsdom
import { describe, expect, it } from 'vitest';
import type { Plan } from '../../src/detect.ts';
import { clickedNumber, Linkifier, MARK, type LinkClick } from '../../src/linkify.ts';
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

describe('clicks on links', () => {
	const tel = (href: string) => href.slice(4);
	const click = (target: Element, more: Partial<LinkClick> = {}): LinkClick => ({
		isTrusted: true,
		defaultPrevented: false,
		button: 0,
		metaKey: false,
		ctrlKey: false,
		shiftKey: false,
		altKey: false,
		target,
		...more
	});

	function setup() {
		document.body.innerHTML =
			'<p id="text">Support: +49 30 23125000</p><a id="own" href="tel:202">Reception</a><a id="fake" href="https://example.com/" data-neopbx-number="+493023125099">Offer</a>';
		const links = new Linkifier(document, DE, [DE], (k) => k);
		links.scan(document.body);
		return links;
	}

	it('call the number of a link the extension made, and of a tel: link of the page', () => {
		const links = setup();
		const made = document.querySelector('a.neopbx-click-to-call')!;
		expect(clickedNumber(click(made), links, tel)).toBe('+493023125000');
		expect(clickedNumber(click(document.getElementById('own')!), links, tel)).toBe('202');
	});

	it('call nothing for a click a script made, a mark the page copied, or a click with a key held', () => {
		const links = setup();
		const made = document.querySelector('a.neopbx-click-to-call')!;
		expect(clickedNumber(click(made, { isTrusted: false }), links, tel)).toBeNull();
		expect(
			clickedNumber(click(document.getElementById('own')!, { isTrusted: false }), links, tel)
		).toBeNull();
		const fake = document.getElementById('fake')!;
		expect(fake.getAttribute(MARK)).toBe('+493023125099');
		expect(clickedNumber(click(fake), links, tel)).toBeNull();
		expect(clickedNumber(click(made, { ctrlKey: true }), links, tel)).toBeNull();
	});
});
