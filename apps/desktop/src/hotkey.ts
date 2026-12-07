/**
 * Global keyboard shortcuts: dial the selected number, answer an incoming
 * call and hang up the current call. Each shortcut needs at least one
 * non-Shift modifier and one key so it cannot steal plain typing, and
 * duplicate or OS-taken shortcuts are reported per action.
 */

import type { HotkeySettings } from './config.ts';

export type HotkeyAction = keyof HotkeySettings;

export const HOTKEY_ACTIONS: readonly HotkeyAction[] = ['dial', 'answer', 'hangup'];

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

function canonicalModifier(mod: string, platform: NodeJS.Platform): string {
	switch (mod) {
		case 'Cmd':
		case 'Command':
			return 'Command';
		case 'Ctrl':
		case 'Control':
			return 'Control';
		case 'CmdOrCtrl':
		case 'CommandOrControl':
			return platform === 'darwin' ? 'Command' : 'Control';
		case 'Option':
			return 'Alt';
		default:
			return mod;
	}
}

function canonicalKey(key: string): string {
	if (key === 'Esc') return 'Escape';
	if (key === 'Return') return 'Enter';
	return key.length === 1 ? key.toUpperCase() : key;
}

/**
 * Canonical form of a valid shortcut for duplicate detection:
 * "Ctrl+Shift+d" and "Shift+Control+D" produce the same canonical string.
 */
export function canonicalHotkey(input: string, platform: NodeJS.Platform = process.platform): string | null {
	const parsed = readHotkey(input);
	if (!parsed) return null;
	const parts = parsed.split('+');
	const key = canonicalKey(parts[parts.length - 1]!);
	const mods = parts.slice(0, -1).map((m) => canonicalModifier(m, platform));
	if (new Set(mods).size !== mods.length) return null;
	mods.sort();
	return [...mods, key].join('+');
}

export type HotkeyError = 'invalid' | 'duplicate' | 'taken';

export interface ValidateHotkeysResult {
	ok: boolean;
	hotkeys: HotkeySettings;
	errors: Partial<Record<HotkeyAction, 'invalid' | 'duplicate'>>;
}

/** Validates all three shortcuts and detects duplicates among them. */
export function validateHotkeys(
	input: HotkeySettings,
	platform: NodeJS.Platform = process.platform
): ValidateHotkeysResult {
	const out: HotkeySettings = { dial: '', answer: '', hangup: '' };
	const errors: Partial<Record<HotkeyAction, 'invalid' | 'duplicate'>> = {};
	const seen = new Map<string, HotkeyAction>();

	for (const action of HOTKEY_ACTIONS) {
		const raw = input[action].trim();
		if (!raw) {
			out[action] = '';
			continue;
		}
		const parsed = readHotkey(raw);
		const canon = parsed ? canonicalHotkey(parsed, platform) : null;
		if (!parsed || !canon) {
			errors[action] = 'invalid';
			continue;
		}
		const prior = seen.get(canon);
		if (prior) {
			errors[action] = 'duplicate';
			errors[prior] = 'duplicate';
			continue;
		}
		seen.set(canon, action);
		out[action] = parsed;
	}

	return { ok: Object.keys(errors).length === 0, hotkeys: out, errors };
}

export interface ShortcutRegistrar {
	unregisterAll(): void;
	register(accelerator: string, callback: () => void): boolean;
}

/**
 * Registers all configured shortcuts and reports any that the OS refused
 * without dropping the remaining shortcuts.
 */
export function registerHotkeys(
	hotkeys: HotkeySettings,
	handlers: Record<HotkeyAction, () => void>,
	registrar: ShortcutRegistrar,
	platform: NodeJS.Platform = process.platform
): Partial<Record<HotkeyAction, HotkeyError>> {
	registrar.unregisterAll();
	const checked = validateHotkeys(hotkeys, platform);
	const conflicts: Partial<Record<HotkeyAction, HotkeyError>> = { ...checked.errors };

	for (const action of HOTKEY_ACTIONS) {
		if (conflicts[action]) continue;
		const accel = checked.hotkeys[action];
		if (!accel) continue;
		let registered = false;
		try {
			registered = registrar.register(accel, handlers[action]);
		} catch {
			registered = false;
		}
		if (!registered) conflicts[action] = 'taken';
	}
	return conflicts;
}
