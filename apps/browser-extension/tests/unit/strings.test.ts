import { describe, expect, it } from 'vitest';
import { strings } from '../../sources.ts';
import { pickLanguage, translator } from '../../src/strings.ts';

describe('the texts', () => {
	const table = {
		en: { 'x.hi': 'Hello {name}', 'x.only_en': 'Only English' },
		de: { 'x.hi': 'Hallo {name}' },
		'zh-TW': { 'x.hi': '你好 {name}' }
	};

	it('follow the browser’s languages', () => {
		expect(pickLanguage(table, ['de-AT', 'en'])).toBe('de');
		expect(pickLanguage(table, ['zh-TW'])).toBe('zh-TW');
		expect(pickLanguage(table, ['fr-FR'])).toBe('en');
	});

	it('fall back to English, then to the key', () => {
		const t = translator(table, 'de');
		expect(t('x.hi', { name: 'Ben' })).toBe('Hallo Ben');
		expect(t('x.only_en')).toBe('Only English');
		expect(t('x.missing')).toBe('x.missing');
	});

	it('come from the server’s 26 language files, every key in every language', () => {
		const all = strings();
		expect(Object.keys(all)).toHaveLength(26);
		const keys = Object.keys(all.en!).sort();
		expect(keys).toContain('extension.calling');
		expect(keys).toContain('apps.err_address');
		for (const [lang, texts] of Object.entries(all)) expect(Object.keys(texts).sort(), lang).toEqual(keys);
	});

	it('keep the store description within the 132 characters the stores take', () => {
		for (const [lang, texts] of Object.entries(strings()))
			expect([...texts['extension.description']!].length, lang).toBeLessThanOrEqual(132);
	});
});
