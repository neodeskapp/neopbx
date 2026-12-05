/**
 * The console's contrast rule for a palette an admin edits, as the server
 * checks it before it saves (neopbx-server/console/branding/contrast.go):
 * every text colour reaches 4.5:1 on every surface, borders, the focus
 * ring, the away dot and the chart colours 3:1. The theme editor and the
 * accent fields warn with it while the admin types; the server refuses
 * the same pairs. Both read neopbx-server/console/branding/testdata/
 * contrast-cases.json in their tests, so they stay in step. No DOM.
 */

export type Palette = Record<string, string>;
export type ThemeName = 'light' | 'dark';

type Rgba = [number, number, number, number];

/** The colours an admin sets in a theme; the shades of the accents are made from them */
export const EDITABLE_KEYS = [
	'bgPrimary',
	'bgSecondary',
	'bgTertiary',
	'bgElevated',
	'textPrimary',
	'textSecondary',
	'borderPrimary',
	'borderSecondary',
	'accentBlue',
	'accentGreen',
	'accentRed',
	'accentYellow',
	'accentPurple'
] as const;
export type EditableKey = (typeof EDITABLE_KEYS)[number];

/** The words of a palette key and of a token, as language keys (literal, for the language check) */
export const TOKEN_KEY: Readonly<Record<string, string>> = {
	'--bg': 'settings.appearance.token_bg',
	'--bg-subtle': 'settings.appearance.token_bg_subtle',
	'--hover': 'settings.appearance.token_hover',
	'--bg-float': 'settings.appearance.token_bg_float',
	'--text': 'settings.appearance.token_text',
	'--text-muted': 'settings.appearance.token_text_muted',
	'--accent': 'settings.appearance.token_accent',
	'--accent-hover': 'settings.appearance.token_accent_hover',
	'--success': 'settings.appearance.token_success',
	'--danger': 'settings.appearance.token_danger',
	'--warning': 'settings.appearance.token_warning',
	'--info': 'settings.appearance.token_info',
	'--border': 'settings.appearance.token_border',
	'--rule': 'settings.appearance.token_rule',
	'--focus': 'settings.appearance.token_focus',
	'--presence-away': 'settings.appearance.token_presence_away',
	'--series-1': 'settings.appearance.token_series_1',
	'--series-2': 'settings.appearance.token_series_2',
	'--series-3': 'settings.appearance.token_series_3',
	'--on-accent': 'settings.appearance.token_on_accent',
	'--accent-tint': 'settings.appearance.token_accent_tint'
};

/** The token each editable colour is */
export const KEY_TOKEN: Readonly<Record<EditableKey, string>> = {
	bgPrimary: '--bg',
	bgSecondary: '--bg-subtle',
	bgTertiary: '--hover',
	bgElevated: '--bg-float',
	textPrimary: '--text',
	textSecondary: '--text-muted',
	borderPrimary: '--border',
	borderSecondary: '--rule',
	accentBlue: '--accent',
	accentGreen: '--success',
	accentRed: '--danger',
	accentYellow: '--warning',
	accentPurple: '--info'
};

type Token = [name: string, key: string];

const SURFACES: Token[] = [
	['--bg', 'bgPrimary'],
	['--bg-subtle', 'bgSecondary'],
	['--hover', 'bgTertiary'],
	['--bg-float', 'bgElevated']
];
const TEXTS: Token[] = [
	['--text', 'textPrimary'],
	['--text-muted', 'textSecondary'],
	['--accent', 'accentBlue'],
	['--success', 'accentGreen'],
	['--danger', 'accentRed'],
	['--warning', 'accentYellow'],
	['--info', 'accentPurple']
];
const PARTS: Token[] = [
	['--border', 'borderPrimary'],
	['--focus', 'accentBlue'],
	['--presence-away', '']
];
const SERIES: Token[] = [
	['--series-1', ''],
	['--series-2', ''],
	['--series-3', '']
];

/** The colours tokens.css sets itself per theme (the Go check's fixedTokens) */
const FIXED: Record<ThemeName, Record<string, string>> = {
	light: {
		'--presence-away': '#aa8000',
		'--series-1': '#1f6feb',
		'--series-2': '#c85a1e',
		'--series-3': '#0f9e96'
	},
	dark: {
		'--presence-away': '#e3b341',
		'--series-1': '#4493ec',
		'--series-2': '#d06a2c',
		'--series-3': '#22a49a'
	}
};

export const MIN_TEXT = 4.5;
export const MIN_PART = 3;
const DARK_ON_ACCENT = '#0c1b1e';

export function parseColor(value: string | undefined): Rgba | null {
	const s = (value ?? '').trim().toLowerCase();
	let m = /^#([0-9a-f]{6})$/.exec(s);
	if (m) {
		const n = parseInt(m[1] ?? '0', 16);
		return [(n >> 16) & 255, (n >> 8) & 255, n & 255, 1];
	}
	m = /^#([0-9a-f])([0-9a-f])([0-9a-f])$/.exec(s);
	if (m) return parseColor(`#${m[1]}${m[1]}${m[2]}${m[2]}${m[3]}${m[3]}`);
	m = /^rgba?\(\s*([0-9.]+)\s*[, ]\s*([0-9.]+)\s*[, ]\s*([0-9.]+)\s*(?:[,/]\s*([0-9.]+)\s*)?\)$/.exec(s);
	if (!m) return null;
	return [Number(m[1]), Number(m[2]), Number(m[3]), m[4] === undefined ? 1 : Number(m[4])];
}

const hex = (c: Rgba) =>
	'#' +
	c
		.slice(0, 3)
		.map((x) =>
			Math.max(0, Math.min(255, Math.round(x)))
				.toString(16)
				.padStart(2, '0')
		)
		.join('');

function over(top: Rgba, under: Rgba): Rgba {
	const a = top[3];
	return [
		top[0] * a + under[0] * (1 - a),
		top[1] * a + under[1] * (1 - a),
		top[2] * a + under[2] * (1 - a),
		1
	];
}

function luminance([r, g, b]: Rgba): number {
	const f = (c: number) => {
		const s = c / 255;
		return s <= 0.03928 ? s / 12.92 : ((s + 0.055) / 1.055) ** 2.4;
	};
	return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b);
}

export function ratio(front: Rgba, back: Rgba): number {
	const b = back[3] < 1 ? over(back, [255, 255, 255, 1]) : back;
	const f = front[3] < 1 ? over(front, b) : front;
	const lf = luminance(f);
	const lb = luminance(b);
	return (Math.max(lf, lb) + 0.05) / (Math.min(lf, lb) + 0.05);
}

const mix = (c: Rgba, toward: number, share: number): Rgba => [
	c[0] + (toward - c[0]) * share,
	c[1] + (toward - c[1]) * share,
	c[2] + (toward - c[2]) * share,
	1
];

/** The hover shade of an accent: darker on light, lighter on dark (Go's hover) */
export function hoverShade(color: string, dark: boolean): string {
	const c = parseColor(color);
	if (!c) return color;
	return hex(dark ? mix(c, 255, 0.2) : mix(c, 0, 0.15));
}

/** A full palette from the editable colours: the accents' hover shades (the tints the check does not read) */
export function derive(p: Palette, dark: boolean): Palette {
	const out = { ...p };
	for (const a of ['accentBlue', 'accentGreen', 'accentRed', 'accentYellow', 'accentPurple']) {
		const c = p[a];
		if (c) out[`${a}Hover`] = hoverShade(c, dark);
	}
	return out;
}

/** The palette with an accent laid over ('' leaves it) */
export function withAccent(p: Palette, accent: string, dark: boolean): Palette {
	if (!accent || !parseColor(accent)) return p;
	return { ...p, accentBlue: accent.toLowerCase(), accentBlueHover: hoverShade(accent, dark) };
}

/** White or the near black, whichever reads better on the accent and its hover shade */
export function onAccent(p: Palette): string {
	const acc = parseColor(p.accentBlue);
	const hov = parseColor(p.accentBlueHover);
	if (!acc || !hov) return '#ffffff';
	const white: Rgba = [255, 255, 255, 1];
	const black: Rgba = [12, 27, 30, 1]; // DARK_ON_ACCENT
	const w = Math.min(ratio(white, acc), ratio(white, hov));
	const b = Math.min(ratio(black, acc), ratio(black, hov));
	return b > w ? DARK_ON_ACCENT : '#ffffff';
}

export interface Problem {
	theme: ThemeName;
	front: string;
	back: string;
	ratio: number;
	min: number;
}

/** The pairs of a full palette that break the rule; [] when it holds */
export function check(theme: ThemeName, p: Palette): Problem[] {
	const out: Problem[] = [];
	const color = ([name, key]: Token): Rgba | null =>
		key ? parseColor(p[key]) : parseColor(FIXED[theme][name]);
	const bg = color(['--bg', 'bgPrimary']);
	const floor = (r: number) => Math.floor(r * 100) / 100;
	const pair = (front: Token, back: Token, min: number) => {
		const f = color(front);
		let b = color(back);
		if (!f || !b) {
			out.push({ theme, front: front[0], back: back[0], ratio: 0, min });
			return;
		}
		if (b[3] < 1 && bg) b = over(b, bg);
		const r = ratio(f, b);
		if (r < min) out.push({ theme, front: front[0], back: back[0], ratio: floor(r), min });
	};
	for (const s of SURFACES) for (const tx of TEXTS) pair(tx, s, MIN_TEXT);
	const on = parseColor(onAccent(p)) ?? [255, 255, 255, 1];
	for (const back of [
		['--accent', 'accentBlue'],
		['--accent-hover', 'accentBlueHover']
	] as Token[]) {
		const b = color(back);
		if (!b) continue;
		const r = ratio(on, b);
		if (r < MIN_TEXT)
			out.push({ theme, front: '--on-accent', back: back[0], ratio: floor(r), min: MIN_TEXT });
	}
	const acc = color(['--accent', 'accentBlue']);
	if (acc && bg) {
		const tint = over([acc[0], acc[1], acc[2], 0.15], bg);
		for (const tx of TEXTS.slice(0, 2)) {
			const f = color(tx);
			if (!f) continue;
			const r = ratio(f, tint);
			if (r < MIN_TEXT)
				out.push({ theme, front: tx[0], back: '--accent-tint', ratio: floor(r), min: MIN_TEXT });
		}
	}
	for (const s of SURFACES) for (const part of PARTS) pair(part, s, MIN_PART);
	for (const s of SURFACES.slice(0, 2)) for (const part of SERIES) pair(part, s, MIN_PART);
	return out;
}

/** The problems of a colour an admin edits: those whose front or back is that colour's token */
export function problemsOf(key: EditableKey, problems: readonly Problem[]): Problem[] {
	const token = KEY_TOKEN[key];
	const also = key === 'accentBlue' ? ['--focus', '--accent-hover', '--on-accent', '--accent-tint'] : [];
	return problems.filter(
		(p) => p.front === token || p.back === token || also.includes(p.front) || also.includes(p.back)
	);
}
