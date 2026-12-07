// @vitest-environment jsdom
import fs from 'node:fs';
import path from 'node:path';
import { beforeEach, describe, expect, it } from 'vitest';
import { renderAsk, siteName } from '../../src/ask-page.ts';

const html = fs.readFileSync(path.resolve(__dirname, '../../static/confirm.html'), 'utf8');
const t = (key: string, vars?: Record<string, string | number>) =>
	`${key}${vars?.site ? ` ${vars.site}` : ''}`;
const $ = (id: string) => document.getElementById(id) as HTMLElement;

beforeEach(() => {
	document.documentElement.innerHTML = new DOMParser().parseFromString(
		html,
		'text/html'
	).documentElement.innerHTML;
});

describe('the confirmation window', () => {
	it('shows the parsed number and the site, with Cancel focused, and calls only on Call', () => {
		const answers: boolean[] = [];
		renderAsk(
			document,
			{ number: '+493023125000', site: 'https://shop.example:8443', emergency: false },
			t,
			(a) => answers.push(a)
		);
		expect($('title').textContent).toBe('extension.ask_title');
		expect($('number').textContent).toBe('+493023125000');
		expect($('site').textContent).toBe('extension.ask_from shop.example:8443');
		expect($('emergency').hidden).toBe(true);
		expect(document.activeElement?.id).toBe('cancel');
		expect(answers).toEqual([]);
		$('call').click();
		$('call').click();
		$('cancel').click();
		expect(answers).toEqual([true]);
	});

	it('says an emergency number is one, and Escape cancels', () => {
		const answers: boolean[] = [];
		renderAsk(document, { number: '112', site: 'https://shop.example', emergency: true }, t, (a) =>
			answers.push(a)
		);
		expect($('title').textContent).toBe('extension.ask_title_emergency');
		expect($('emergency').hidden).toBe(false);
		expect($('emergency').textContent).toBe('extension.ask_emergency');
		expect(document.activeElement?.id).toBe('cancel');
		document.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape' }));
		expect(answers).toEqual([false]);
	});

	it('offers nothing to answer when the request has ended', () => {
		renderAsk(document, null, t, () => {
			throw new Error('answered');
		});
		expect($('title').textContent).toBe('extension.ask_ended');
		expect($('actions').hidden).toBe(true);
		expect($('number').hidden).toBe(true);
	});

	it('names a site by its host', () => {
		expect(siteName('https://crm.example')).toBe('crm.example');
		expect(siteName('not a url')).toBe('not a url');
	});
});
