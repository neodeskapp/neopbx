/**
 * Draws Windows taskbar overlay badges and tray icon state dots directly into
 * BGRA buffers for Electron's nativeImage.createFromBitmap, with no native
 * graphics dependencies.
 */

import type { TrayStatus } from './tray-model.ts';

interface Rgba {
	r: number;
	g: number;
	b: number;
	a: number;
}

// Quiet design colours (tokens.json)
const COLOR_LIME: Rgba = { r: 0x4d, g: 0x8f, b: 0x06, a: 255 };
const COLOR_RED: Rgba = { r: 0xc0, g: 0x27, b: 0x2d, a: 255 };
const COLOR_AMBER: Rgba = { r: 0x9a, g: 0x5b, b: 0x00, a: 255 };
const COLOR_MUTED: Rgba = { r: 0x8b, g: 0x93, b: 0x8e, a: 255 };
const COLOR_WHITE: Rgba = { r: 0xff, g: 0xff, b: 0xff, a: 255 };
const COLOR_RING: Rgba = { r: 0x14, g: 0x16, b: 0x16, a: 255 };

/** 3x5 bitmap glyphs for digits 1..9 and "+" so 1..9 and "9+" fit cleanly in a 16x16 circle. */
const GLYPHS: Record<string, readonly string[]> = {
	'1': ['010', '110', '010', '010', '111'],
	'2': ['111', '001', '111', '100', '111'],
	'3': ['111', '001', '111', '001', '111'],
	'4': ['101', '101', '111', '001', '001'],
	'5': ['111', '100', '111', '001', '111'],
	'6': ['111', '100', '111', '101', '111'],
	'7': ['111', '001', '001', '010', '010'],
	'8': ['111', '101', '111', '101', '111'],
	'9': ['111', '101', '111', '001', '111'],
	'+': ['000', '010', '111', '010', '000']
};

function setPixel(buf: Buffer, width: number, height: number, x: number, y: number, c: Rgba): void {
	if (x < 0 || y < 0 || x >= width || y >= height) return;
	const i = (y * width + x) * 4;
	// Electron createFromBitmap uses BGRA byte order on little-endian hosts
	buf[i] = c.b;
	buf[i + 1] = c.g;
	buf[i + 2] = c.r;
	buf[i + 3] = c.a;
}

function drawCircle(
	buf: Buffer,
	width: number,
	height: number,
	cx: number,
	cy: number,
	radius: number,
	color: Rgba
): void {
	const r2 = radius * radius;
	for (let y = Math.floor(cy - radius); y <= Math.ceil(cy + radius); y++) {
		for (let x = Math.floor(cx - radius); x <= Math.ceil(cx + radius); x++) {
			const dx = x - cx;
			const dy = y - cy;
			if (dx * dx + dy * dy <= r2) setPixel(buf, width, height, x, y, color);
		}
	}
}

function drawText(buf: Buffer, size: number, text: string, color: Rgba): void {
	const chars = [...text].map((ch) => GLYPHS[ch]).filter((g): g is readonly string[] => !!g);
	if (!chars.length) return;
	const glyphW = 3;
	const glyphH = 5;
	const gap = 1;
	const totalW = chars.length * glyphW + (chars.length - 1) * gap;
	const startX = Math.floor((size - totalW) / 2);
	const startY = Math.floor((size - glyphH) / 2);
	for (let idx = 0; idx < chars.length; idx++) {
		const g = chars[idx]!;
		const ox = startX + idx * (glyphW + gap);
		for (let row = 0; row < glyphH; row++) {
			const line = g[row]!;
			for (let col = 0; col < glyphW; col++) {
				if (line[col] === '1') setPixel(buf, size, size, ox + col, startY + row, color);
			}
		}
	}
}

/**
 * Renders a 16x16 BGRA taskbar overlay badge for Windows (1..9 or 9+), or null
 * when count <= 0.
 */
export function renderOverlayBadgeBitmap(count: number, size = 16): Buffer | null {
	if (count <= 0) return null;
	const buf = Buffer.alloc(size * size * 4);
	const center = (size - 1) / 2;
	drawCircle(buf, size, size, center, center, size / 2 - 0.5, COLOR_RED);
	const label = count > 9 ? '9+' : String(count);
	drawText(buf, size, label, COLOR_WHITE);
	return buf;
}

/** Colour of the tray state dot for a given tray status, or null for ready (clean icon). */
export function trayDotColor(state: TrayStatus): Rgba | null {
	switch (state) {
		case 'ringing':
		case 'in_call':
			return COLOR_LIME;
		case 'unread':
			return COLOR_RED;
		case 'connecting':
			return COLOR_AMBER;
		case 'offline':
			return COLOR_MUTED;
		case 'ready':
			return null;
	}
}

/**
 * Composites a status dot onto a copy of the base tray icon BGRA buffer.
 * Ready state returns an unchanged copy.
 */
export function renderTrayIconBitmap(
	baseBgra: Buffer,
	width: number,
	height: number,
	state: TrayStatus
): Buffer {
	const out = Buffer.from(baseBgra);
	const dot = trayDotColor(state);
	if (!dot || width < 8 || height < 8) return out;
	const r = Math.max(3, Math.round(width * 0.22));
	const cx = width - r - 1;
	const cy = height - r - 1;
	drawCircle(out, width, height, cx, cy, r + 1, COLOR_RING);
	drawCircle(out, width, height, cx, cy, r, dot);
	return out;
}
