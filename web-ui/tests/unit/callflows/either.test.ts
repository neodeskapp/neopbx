/**
 * Choices in a call flow's sentences are joined with the console
 * language's own "or", whatever the Formats locale says.
 */
import { expect, test } from 'vitest';
import de from '../../../../neopbx-server/console/static/files/lang/de.json';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import ja from '../../../../neopbx-server/console/static/files/lang/ja.json';
import { either } from '../../../src/lib/callflows/names.ts';
import { setStrings } from '#lib/i18n/i18n.svelte.ts';

type Strings = Parameters<typeof setStrings>[2];

test('choices read "A, B or C" in the console language', () => {
	setStrings('en', 'ltr', en as unknown as Strings);
	expect(either(['closed', 'on a break', 'on a holiday'])).toBe('closed, on a break or on a holiday');
	expect(either(['closed', 'on a break'])).toBe('closed or on a break');
	expect(either(['closed'])).toBe('closed');
	expect(either([])).toBe('');
	setStrings('de', 'ltr', de as unknown as Strings);
	expect(either(['geschlossen', 'in der Pause', 'an einem Feiertag'])).toBe(
		'geschlossen, in der Pause oder an einem Feiertag'
	);
	setStrings('ja', 'ltr', ja as unknown as Strings);
	expect(either(['A', 'B', 'C'])).toBe('A、B、またはC');
});
