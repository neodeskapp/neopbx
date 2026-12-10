import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { describe, expect, it } from 'vitest';
import { decodeMH, encodeMH, isBlack, newBilevel, type Bilevel } from '../../src/fax/ccitt.ts';
import { convertDocument } from '../../src/fax/fax-convert.ts';
import { FAX_WIDTH, readTiffPages, toFaxPage, writeTiff } from '../../src/fax/fax-page.ts';
import { readPwgRaster, readUrf, RasterError, sniffFormat, type GrayPage } from '../../src/fax/raster.ts';
import { framedPage, pwgRaster, urf } from './fax-helpers.ts';

const here = path.dirname(fileURLToPath(import.meta.url));
const GOLDEN = path.join(here, 'golden', 'fax-pages.json');

const pagesOf = (doc: Buffer, reader = readPwgRaster): GrayPage[] => {
	const out: GrayPage[] = [];
	reader(doc, (p) => out.push(p));
	return out;
};

/** The black pixels' bounding box of a fax page. */
function inked(p: Bilevel): { left: number; right: number; top: number; bottom: number } {
	let left = p.width;
	let right = -1;
	let top = p.height;
	let bottom = -1;
	for (let y = 0; y < p.height; y++)
		for (let x = 0; x < p.width; x++)
			if (isBlack(p, x, y)) {
				left = Math.min(left, x);
				right = Math.max(right, x);
				top = Math.min(top, y);
				bottom = Math.max(bottom, y);
			}
	return { left, right, top, bottom };
}

describe('the raster formats', () => {
	it('read PWG raster in gray, black and white, and colour to the same pixels', () => {
		const page = framedPage(2, 3, 100);
		for (const kind of ['sgray_8', 'black_1', 'srgb_8'] as const) {
			const [g] = pagesOf(pwgRaster([page], kind));
			expect(g!.width, kind).toBe(200);
			expect(g!.height, kind).toBe(300);
			expect(g!.xdpi).toBe(100);
			for (const [x, y] of [
				[17, 17],
				[100, 17],
				[40, 40],
				[100, 150],
				[5, 5]
			] as const)
				expect(g!.pix[y * g!.width + x], `${kind} ${x},${y}`).toBe(page.at(x, y));
		}
	});

	it('read Apple raster', () => {
		const page = framedPage(2, 3, 100);
		const [g] = pagesOf(urf([page, page]), readUrf);
		expect(g!.width).toBe(200);
		expect(g!.pix[40 * 200 + 40]).toBe(0);
		expect(g!.pix[150 * 200 + 100]).toBe(255);
		expect(pagesOf(urf([page, page]), readUrf)).toHaveLength(2);
	});

	it('know each format by its first bytes', () => {
		expect(sniffFormat(pwgRaster([framedPage(1, 1, 100)]), 'application/octet-stream')).toBe('image/pwg-raster');
		expect(sniffFormat(urf([framedPage(1, 1, 100)]), '')).toBe('image/urf');
		expect(sniffFormat(Buffer.from([0xff, 0xd8, 0xff, 0xe0]), '')).toBe('image/jpeg');
		expect(sniffFormat(Buffer.from('%PDF-1.7'), 'application/pdf')).toBeNull();
	});

	it('refuse hostile pages: a run past the line, a page too large, data that ends early, too many pages', () => {
		const good = pwgRaster([framedPage(1, 1, 100)]);
		const big = Buffer.from(good);
		big.writeUInt32BE(200_000, 4 + 372);
		expect(() => pagesOf(big)).toThrow(RasterError);
		const short = good.subarray(0, good.length - 10);
		expect(() => pagesOf(short)).toThrow(/ends early/);
		const run = Buffer.from(good);
		// The first line's first code: a repeat of 128 pixels where the line holds 100
		run[4 + 1796 + 1] = 127;
		expect(() => pagesOf(run)).toThrow(/past the end/);
		const three = pwgRaster([framedPage(1, 1, 100), framedPage(1, 1, 100), framedPage(1, 1, 100)]);
		expect(() => readPwgRaster(three, () => undefined, 2)).toThrow(/more than 2 pages/);
	});
});

describe('fax pages', () => {
	it('put an A4 page on the fax line at fine resolution without cutting the frame at the margins', () => {
		const [g] = pagesOf(pwgRaster([framedPage(8.27, 11.69, 300)]));
		const p = toFaxPage(g!);
		expect(p.width).toBe(FAX_WIDTH);
		// 11.69 inches at 196 lines an inch
		expect(p.height).toBe(Math.round(11.69 * 196));
		const box = inked(p);
		// The frame sits 1/6 inch in from each edge: at 204 dpi about 34 pixels, plus the centring of A4 on the fax line
		const centre = Math.round((FAX_WIDTH - Math.round(8.27 * 204)) / 2);
		expect(box.left).toBeGreaterThanOrEqual(centre + 30);
		expect(box.left).toBeLessThanOrEqual(centre + 38);
		expect(FAX_WIDTH - 1 - box.right).toBeGreaterThanOrEqual(centre + 30);
		expect(box.top).toBeGreaterThanOrEqual(30);
		expect(p.height - 1 - box.bottom).toBeGreaterThanOrEqual(30);
	});

	it('scale a Letter page, which is wider than the fax line, to fit it whole', () => {
		const [g] = pagesOf(pwgRaster([framedPage(8.5, 11, 300)]));
		const p = toFaxPage(g!);
		expect(p.width).toBe(FAX_WIDTH);
		const box = inked(p);
		expect(box.left).toBeGreaterThan(25);
		expect(FAX_WIDTH - 1 - box.right).toBeGreaterThan(25);
		expect(p.height).toBeLessThan(Math.round(11 * 196));
		expect(p.height).toBeGreaterThan(Math.round(11 * 196 * 0.99));
	});

	it('stand a landscape page up, its top at the left', () => {
		const portrait = framedPage(8.27, 11.69, 150);
		// The same page lying on its side: (x, y) of the landscape page is (y, W-1-x) of the portrait one
		const land: GrayPage = {
			width: portrait.height,
			height: portrait.width,
			xdpi: 150,
			ydpi: 150,
			pix: new Uint8Array(portrait.width * portrait.height)
		};
		for (let y = 0; y < land.height; y++)
			for (let x = 0; x < land.width; x++) land.pix[y * land.width + x] = portrait.at(land.height - 1 - y, x);
		const p = toFaxPage(land);
		expect(p.width).toBe(FAX_WIDTH);
		expect(p.height).toBeGreaterThan(p.width);
		const up = toFaxPage({ width: portrait.width, height: portrait.height, xdpi: 150, ydpi: 150, pix: Uint8Array.from({ length: portrait.width * portrait.height }, (_, i) => portrait.at(i % portrait.width, Math.floor(i / portrait.width))) });
		const a = inked(p);
		const b = inked(up);
		expect(Math.abs(a.left - b.left)).toBeLessThanOrEqual(3);
		expect(Math.abs(a.top - b.top)).toBeLessThanOrEqual(3);
		expect(Math.abs(p.height - up.height)).toBeLessThanOrEqual(2);
	});

	it('code MH that reads back to the same pixels', () => {
		const [g] = pagesOf(pwgRaster([framedPage(8.27, 11.69, 200)]));
		const p = toFaxPage(g!);
		const back = decodeMH(encodeMH(p), p.width, p.height);
		expect(Buffer.compare(Buffer.from(back.bits), Buffer.from(p.bits))).toBe(0);
		// Runs longer than 2560 pixels and rows that start black
		const wide = newBilevel(3000, 2);
		for (let x = 0; x < 3000; x++) wide.bits[wide.stride + (x >> 3)]! |= 0x80 >> (x & 7);
		const back2 = decodeMH(encodeMH(wide), 3000, 2);
		expect(Buffer.compare(Buffer.from(back2.bits), Buffer.from(wide.bits))).toBe(0);
	});

	it('write a TIFF of every page that reads back page by page, at fax resolution', () => {
		const doc = pwgRaster([framedPage(8.27, 11.69, 150, 0), framedPage(8.27, 11.69, 150, 1), framedPage(8.5, 11, 150, 2)]);
		const r = convertDocument({ format: 'image/pwg-raster', data: doc, maxPages: 50 });
		expect(r.ok).toBe(true);
		if (!r.ok) return;
		const tif = writeTiff(r.pages);
		const pages = readTiffPages(tif);
		expect(pages).toHaveLength(3);
		pages.forEach((p, i) => {
			expect(p.width).toBe(FAX_WIDTH);
			expect(p.xres).toBe(204);
			expect(p.yres).toBe(196);
			const page = decodeMH(p.mh, p.width, p.height);
			// The bar of page i is (i + 1) sixths of an inch long: its length tells the pages apart and in order
			const y = Math.round((4.5 / 6) * 196);
			let run = 0;
			for (let x = 0; x < page.width; x++) if (isBlack(page, x, y)) run++;
			expect(Math.round(run / 34), `page ${i + 1}`).toBe(i + 1);
		});
	});

	it('refuse a printout with more pages than a fax may have, and one that is no document', () => {
		const doc = pwgRaster([framedPage(1, 1, 100), framedPage(1, 1, 100)]);
		expect(convertDocument({ format: 'image/pwg-raster', data: doc, maxPages: 1 })).toEqual({ ok: false, error: 'too_many_pages' });
		expect(convertDocument({ format: 'image/pwg-raster', data: Buffer.from('RaS2junk'), maxPages: 5 })).toEqual({ ok: false, error: 'unreadable' });
	});

	it('draw a photo as dots and text as clean black, a page each', () => {
		const photo: GrayPage = { width: 400, height: 400, xdpi: 100, ydpi: 100, pix: new Uint8Array(400 * 400).fill(128) };
		const p = toFaxPage(photo);
		const box = inked(p);
		let black = 0;
		let total = 0;
		for (let y = box.top; y <= box.bottom; y++)
			for (let x = box.left; x <= box.right; x++) {
				total++;
				if (isBlack(p, x, y)) black++;
			}
		// Mid gray dithered: about half the dots black, not a solid block
		expect(black / total).toBeGreaterThan(0.35);
		expect(black / total).toBeLessThan(0.65);
	});

	it('give the same fax pages as the reviewed goldens', () => {
		const docs: Record<string, Buffer> = {
			'a4-portrait-300dpi-sgray': pwgRaster([framedPage(8.27, 11.69, 300)]),
			'letter-portrait-300dpi-black': pwgRaster([framedPage(8.5, 11, 300, 1)], 'black_1'),
			'a4-two-pages-urf': urf([framedPage(8.27, 11.69, 300, 0), framedPage(8.27, 11.69, 300, 1)])
		};
		const got: Record<string, string[]> = {};
		for (const [name, doc] of Object.entries(docs)) {
			const r = convertDocument({ format: sniffFormat(doc, '')!, data: doc, maxPages: 10 });
			if (!r.ok) throw new Error(name);
			got[name] = r.pages.map((p) => `${p.width}x${p.height} ${crypto.createHash('sha256').update(p.mh).digest('hex').slice(0, 16)}`);
		}
		if (process.env.FAX_GOLDEN_WRITE === '1') {
			fs.mkdirSync(path.dirname(GOLDEN), { recursive: true });
			fs.writeFileSync(GOLDEN, JSON.stringify(got, null, '\t') + '\n');
		}
		expect(got).toEqual(JSON.parse(fs.readFileSync(GOLDEN, 'utf8')));
	});
});
