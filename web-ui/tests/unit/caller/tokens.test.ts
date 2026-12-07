/**
 * The caller's tokens are written twice: tokens.css for the web caller and
 * tokens.json for the phone apps (docs/caller-design.md). Every value of
 * the JSON must be the CSS custom property of the same name, in light and
 * in dark, so a change to one file without the other fails here.
 */
import fs from 'node:fs';
import path from 'node:path';
import { describe, expect, test } from 'vitest';

const dir = path.resolve(__dirname, '../../../src/lib/caller');
const css = fs.readFileSync(path.join(dir, 'tokens.css'), 'utf8');
const json = JSON.parse(fs.readFileSync(path.join(dir, 'tokens.json'), 'utf8')) as {
	color: { light: Record<string, string>; dark: Record<string, string> };
	font: Record<string, string>;
	type: Record<string, { size: string; line: string }>;
	radius: Record<string, string>;
	space: Record<string, string>;
	size: Record<string, string>;
	shadow: { light: string; dark: string };
	motion: Record<string, string>;
};

/** The custom properties of the first block that starts with `selector` */
function block(selector: string): Map<string, string> {
	const start = css.indexOf(selector);
	if (start < 0) throw new Error(`no block ${selector}`);
	const open = css.indexOf('{', start);
	let depth = 0;
	let end = open;
	for (let i = open; i < css.length; i++) {
		if (css[i] === '{') depth++;
		if (css[i] === '}') depth--;
		if (depth === 0) {
			end = i;
			break;
		}
	}
	const out = new Map<string, string>();
	for (const m of css.slice(open + 1, end).matchAll(/(--np-[\w-]+):\s*([^;]+);/g))
		out.set(m[1]!, m[2]!.trim());
	return out;
}

const norm = (v: string) => v.replace(/\s+/g, ' ').replace(/'/g, '"').trim();

describe('the caller tokens', () => {
	const light = block(':root {');
	const darkMedia = block('@media (prefers-color-scheme: dark)');
	const darkSet = block(":root[data-theme='dark']");

	test('every colour of tokens.json is the same in tokens.css, light and both dark blocks', () => {
		for (const [name, value] of Object.entries(json.color.light))
			expect(light.get(`--np-${name}`), name).toBe(value);
		for (const [name, value] of Object.entries(json.color.dark)) {
			expect(darkMedia.get(`--np-${name}`), name).toBe(value);
			expect(darkSet.get(`--np-${name}`), name).toBe(value);
		}
		expect(Object.keys(json.color.light).sort()).toEqual(Object.keys(json.color.dark).sort());
	});

	test('the type scale, radii, spacing, sizes, shadows and motion match', () => {
		for (const [step, t] of Object.entries(json.type)) {
			expect(light.get(`--np-size-${step}`)).toBe(t.size);
			expect(light.get(`--np-line-${step}`)).toBe(t.line);
		}
		for (const [k, v] of Object.entries(json.radius)) expect(light.get(`--np-radius-${k}`)).toBe(v);
		for (const [k, v] of Object.entries(json.space)) expect(light.get(`--np-space-${k}`)).toBe(v);
		for (const [k, v] of Object.entries(json.size)) expect(light.get(`--np-${k}`)).toBe(v);
		expect(light.get('--np-shadow')).toBe(json.shadow.light);
		expect(darkSet.get('--np-shadow')).toBe(json.shadow.dark);
		expect(light.get('--np-motion-digit')).toBe(json.motion.digit);
		expect(light.get('--np-motion-press')).toBe(json.motion.press);
		expect(light.get('--np-motion-fill')).toBe(json.motion.fill);
		expect(light.get('--np-motion-sheet')).toBe(json.motion.sheet);
		expect(light.get('--np-ease-out')).toBe(json.motion['ease-out']);
		expect(light.get('--np-press-scale')).toBe(json.motion['press-scale']);
		expect(norm(light.get('--np-font-display') ?? '')).toBe(norm(json.font.display!));
		expect(norm(light.get('--np-font-text') ?? '')).toBe(norm(json.font.text!));
	});

	test('the type scale has six sizes and nothing else', () => {
		expect(Object.values(json.type).map((t) => t.size)).toEqual([
			'12px',
			'14px',
			'16px',
			'24px',
			'32px',
			'44px'
		]);
		const sizes = [...css.matchAll(/--np-size-(\d)/g)].map((m) => m[1]);
		expect(new Set(sizes)).toEqual(new Set(['1', '2', '3', '4', '5', '6']));
	});

	test('reduced motion makes every motion instant', () => {
		const reduced = block('@media (prefers-reduced-motion: reduce)');
		for (const k of ['digit', 'press', 'fill', 'sheet']) expect(reduced.get(`--np-motion-${k}`)).toBe('0ms');
		expect(reduced.get('--np-press-scale')).toBe('1');
	});
});

describe('the installable app', () => {
	test('takes its colours from the caller tokens and opens on the dial pad', () => {
		const manifest = JSON.parse(
			fs.readFileSync(path.resolve(__dirname, '../../../static/manifest.webmanifest'), 'utf8')
		) as Record<string, string>;
		expect(manifest.theme_color).toBe(json.color.light.bg);
		expect(manifest.background_color).toBe(json.color.light.bg);
		expect(manifest.start_url).toBe('phone');
		const layout = fs.readFileSync(
			path.resolve(__dirname, '../../../src/routes/(caller)/+layout.svelte'),
			'utf8'
		);
		expect(layout).toContain(
			`<meta name="theme-color" content="${json.color.light.bg}" media="(prefers-color-scheme: light)" />`
		);
		expect(layout).toContain(
			`<meta name="theme-color" content="${json.color.dark.bg}" media="(prefers-color-scheme: dark)" />`
		);
	});
});
