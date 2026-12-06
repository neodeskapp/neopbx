/**
 * The shortcut that calls the selected number: an Electron accelerator
 * with at least one modifier and one key, so it cannot take a plain
 * letter away from every other program.
 */

const MODIFIERS = new Set([
	'Command',
	'Cmd',
	'Control',
	'Ctrl',
	'CommandOrControl',
	'CmdOrCtrl',
	'Alt',
	'Option',
	'AltGr',
	'Shift',
	'Super',
	'Meta'
]);
const KEY =
	/^(?:[A-Z0-9]|F(?:[1-9]|1[0-9]|2[0-4])|Space|Tab|Backspace|Delete|Insert|Return|Enter|Up|Down|Left|Right|Home|End|PageUp|PageDown|Escape|Esc|Plus|[`\-=[\];',./\\])$/;

/** The accelerator in its written form, or null when it is not a valid shortcut. */
export function readHotkey(input: string): string | null {
	const parts = input
		.split('+')
		.map((p) => p.trim())
		.filter(Boolean);
	if (parts.length < 2 || parts.length > 4) return null;
	const key = parts[parts.length - 1]!;
	const mods = parts.slice(0, -1);
	if (!mods.every((m) => MODIFIERS.has(m)) || new Set(mods).size !== mods.length) return null;
	const k = key.length === 1 ? key.toUpperCase() : key;
	if (!KEY.test(k)) return null;
	// Shift alone with a letter or digit is typing, not a shortcut
	if (mods.every((m) => m === 'Shift')) return null;
	return [...mods, k].join('+');
}
