/** The translator of the browser's language, for every part of the extension. */

import table from 'neopbx:strings';
import { pickLanguage, translator, type T } from './strings.ts';

export const LANG = pickLanguage(table, typeof navigator === 'undefined' ? ['en'] : navigator.languages);
export const t: T = translator(table, LANG);
