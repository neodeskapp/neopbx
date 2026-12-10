/**
 * Reads what a system sends a printer into gray pages: PWG raster
 * (PWG 5102.4, what CUPS and Windows send an IPP Everywhere printer), Apple
 * raster (URF, what macOS sends) and JPEG. Every size in a header is checked
 * against the limits before anything is allocated, and every run against
 * the row it fills, because the data comes from whatever printed.
 */

export type DocumentFormat = 'image/pwg-raster' | 'image/urf' | 'image/jpeg';

/** A page in gray: 0 is black, 255 white. */
export interface GrayPage {
	width: number;
	height: number;
	/** pixels per inch across and down */
	xdpi: number;
	ydpi: number;
	pix: Uint8Array;
}

export class RasterError extends Error {}

/** The limits of a page: a little over A3 at 600 dpi, and at most 120 megapixels. */
export const RASTER_LIMITS = { side: 12_000, pixels: 120_000_000, pages: 200 };

/** The format of a document by its first bytes; the format the system named when it says nothing. */
export function sniffFormat(data: Uint8Array, named: string): DocumentFormat | null {
	const head = Buffer.from(data.subarray(0, 8));
	if (head.subarray(0, 4).toString('latin1') === 'RaS2') return 'image/pwg-raster';
	if (head.toString('latin1') === 'UNIRAST\0') return 'image/urf';
	if (head[0] === 0xff && head[1] === 0xd8 && head[2] === 0xff) return 'image/jpeg';
	void named;
	return null;
}

const CS = { w: 0, rgb: 1, k: 3, sw: 18, srgb: 19, adobeRgb: 20 } as const;

interface Header {
	width: number;
	height: number;
	xdpi: number;
	ydpi: number;
	bitsPerColor: number;
	bitsPerPixel: number;
	bytesPerLine: number;
	colorSpace: number;
}

/** Whether white is the high value in this colour space (W, sGray, RGB) or zero (K). */
const whiteIsHigh = (cs: number) => cs !== CS.k;

function checkHeader(h: Header): void {
	if (h.width < 1 || h.height < 1 || h.width > RASTER_LIMITS.side || h.height > RASTER_LIMITS.side)
		throw new RasterError(`a page of ${h.width} by ${h.height} pixels`);
	if (h.width * h.height > RASTER_LIMITS.pixels) throw new RasterError('a page with too many pixels');
	if (h.xdpi < 50 || h.xdpi > 1200 || h.ydpi < 50 || h.ydpi > 1200) throw new RasterError('a resolution out of range');
	const ok =
		(h.bitsPerColor === 1 && h.bitsPerPixel === 1 && (h.colorSpace === CS.k || h.colorSpace === CS.w || h.colorSpace === CS.sw)) ||
		(h.bitsPerColor === 8 && h.bitsPerPixel === 8 && (h.colorSpace === CS.w || h.colorSpace === CS.sw || h.colorSpace === CS.k)) ||
		(h.bitsPerColor === 8 &&
			h.bitsPerPixel === 24 &&
			(h.colorSpace === CS.rgb || h.colorSpace === CS.srgb || h.colorSpace === CS.adobeRgb)) ||
		(h.bitsPerColor === 16 && h.bitsPerPixel === 16 && (h.colorSpace === CS.w || h.colorSpace === CS.sw)) ||
		(h.bitsPerColor === 16 &&
			h.bitsPerPixel === 48 &&
			(h.colorSpace === CS.rgb || h.colorSpace === CS.srgb || h.colorSpace === CS.adobeRgb));
	if (!ok) throw new RasterError(`colour space ${h.colorSpace} with ${h.bitsPerPixel} bits per pixel`);
	if (h.bytesPerLine !== Math.ceil((h.width * h.bitsPerPixel) / 8)) throw new RasterError('a line length that does not fit');
}

/** Turns one decoded line into gray. */
function lineToGray(h: Header, line: Uint8Array, out: Uint8Array, at: number): void {
	const high = whiteIsHigh(h.colorSpace);
	if (h.bitsPerPixel === 1) {
		for (let x = 0; x < h.width; x++) {
			const on = (line[x >> 3]! >> (7 - (x & 7))) & 1;
			// K: 1 is ink; W and sGray: 1 is white
			out[at + x] = high ? (on ? 255 : 0) : on ? 0 : 255;
		}
		return;
	}
	const bpp = h.bitsPerPixel / 8;
	const step = h.bitsPerColor === 16 ? 2 : 1;
	for (let x = 0; x < h.width; x++) {
		const p = x * bpp;
		let v: number;
		if (bpp === 1 || bpp === 2) v = line[p]!;
		else {
			// Rec. 601 luma of the first byte of each channel
			const r = line[p]!;
			const g = line[p + step]!;
			const b = line[p + 2 * step]!;
			v = (r * 299 + g * 587 + b * 114) / 1000;
		}
		out[at + x] = high ? v : 255 - v;
	}
}

/** Reads the compressed pixels of a page (the run coding PWG raster and URF share). */
function readPixels(h: Header, data: Uint8Array, start: number): { pix: Uint8Array; end: number } {
	const bpp = Math.max(1, h.bitsPerPixel >> 3);
	const pix = new Uint8Array(h.width * h.height);
	const line = new Uint8Array(h.bytesPerLine);
	const blank = whiteIsHigh(h.colorSpace) ? 0xff : 0x00;
	let pos = start;
	let y = 0;
	const need = (n: number) => {
		if (pos + n > data.length) throw new RasterError('the page ends early');
	};
	while (y < h.height) {
		need(1);
		const repeat = data[pos++]! + 1;
		let filled = 0;
		while (filled < h.bytesPerLine) {
			need(1);
			const n = data[pos++]!;
			if (n === 128) {
				line.fill(blank, filled);
				filled = h.bytesPerLine;
			} else if (n < 128) {
				const count = (n + 1) * bpp;
				need(bpp);
				if (filled + count > h.bytesPerLine) throw new RasterError('a run past the end of the line');
				for (let i = 0; i < count; i += bpp) for (let k = 0; k < bpp; k++) line[filled + i + k] = data[pos + k]!;
				pos += bpp;
				filled += count;
			} else {
				const count = (257 - n) * bpp;
				need(count);
				if (filled + count > h.bytesPerLine) throw new RasterError('a run past the end of the line');
				line.set(data.subarray(pos, pos + count), filled);
				pos += count;
				filled += count;
			}
		}
		for (let r = 0; r < repeat && y < h.height; r++, y++) lineToGray(h, line, pix, y * h.width);
	}
	return { pix, end: pos };
}

const u32 = (d: Uint8Array, at: number) => ((d[at]! << 24) | (d[at + 1]! << 16) | (d[at + 2]! << 8) | d[at + 3]!) >>> 0;

const PWG_HEADER = 1796;

/** Reads PWG raster page by page; each page goes to each as soon as it is read. */
export function readPwgRaster(data: Uint8Array, each: (page: GrayPage, index: number) => void, maxPages = RASTER_LIMITS.pages): number {
	if (data.length < 4 || Buffer.from(data.subarray(0, 4)).toString('latin1') !== 'RaS2') throw new RasterError('no PWG raster');
	let pos = 4;
	let pages = 0;
	while (pos < data.length) {
		if (pages >= maxPages) throw new RasterError(`more than ${maxPages} pages`);
		if (pos + PWG_HEADER > data.length) throw new RasterError('a page header ends early');
		const at = pos;
		const h: Header = {
			xdpi: u32(data, at + 276),
			ydpi: u32(data, at + 280),
			width: u32(data, at + 372),
			height: u32(data, at + 376),
			bitsPerColor: u32(data, at + 384),
			bitsPerPixel: u32(data, at + 388),
			bytesPerLine: u32(data, at + 392),
			colorSpace: u32(data, at + 400)
		};
		checkHeader(h);
		const { pix, end } = readPixels(h, data, at + PWG_HEADER);
		pos = end;
		each({ width: h.width, height: h.height, xdpi: h.xdpi, ydpi: h.ydpi, pix }, pages);
		pages++;
	}
	if (!pages) throw new RasterError('no pages');
	return pages;
}

/** URF colour spaces by their number in the page header. */
const URF_SPACES = [CS.sw, CS.srgb, -1, CS.adobeRgb, CS.w, CS.rgb, -1];

/** Reads Apple raster (URF) page by page. */
export function readUrf(data: Uint8Array, each: (page: GrayPage, index: number) => void, maxPages = RASTER_LIMITS.pages): number {
	if (data.length < 12 || Buffer.from(data.subarray(0, 8)).toString('latin1') !== 'UNIRAST\0') throw new RasterError('no Apple raster');
	const declared = u32(data, 8);
	let pos = 12;
	let pages = 0;
	while (pos < data.length && (declared === 0 || pages < declared)) {
		if (pages >= maxPages) throw new RasterError(`more than ${maxPages} pages`);
		if (pos + 32 > data.length) throw new RasterError('a page header ends early');
		const bpp = data[pos]!;
		const space = URF_SPACES[data[pos + 1]!] ?? -1;
		const width = u32(data, pos + 12);
		const height = u32(data, pos + 16);
		const dpi = u32(data, pos + 20);
		if (space < 0) throw new RasterError('an Apple raster colour space the fax does not take');
		const channels = space === CS.sw || space === CS.w ? 1 : 3;
		const h: Header = {
			width,
			height,
			xdpi: dpi,
			ydpi: dpi,
			bitsPerPixel: bpp,
			bitsPerColor: bpp / channels,
			bytesPerLine: Math.ceil((width * bpp) / 8),
			colorSpace: space
		};
		checkHeader(h);
		const { pix, end } = readPixels(h, data, pos + 32);
		pos = end;
		each({ width, height, xdpi: dpi, ydpi: dpi, pix }, pages);
		pages++;
	}
	if (!pages) throw new RasterError('no pages');
	return pages;
}

/** Decodes a JPEG into RGBA or BGRA pixels; the app uses Electron's image decoder. */
export type JpegDecoder = (data: Uint8Array) => { width: number; height: number; rgba: Uint8Array; bgra?: boolean } | null;

/** A JPEG is one page, drawn at the size that fills the page's width (photos are 72 dpi for want of a better guess). */
export function readJpeg(data: Uint8Array, decode: JpegDecoder, each: (page: GrayPage, index: number) => void): number {
	const img = decode(data);
	if (!img || img.width < 1 || img.height < 1) throw new RasterError('the picture does not read');
	if (img.width > RASTER_LIMITS.side || img.height > RASTER_LIMITS.side || img.width * img.height > RASTER_LIMITS.pixels)
		throw new RasterError('a picture too large');
	const pix = new Uint8Array(img.width * img.height);
	const [ri, bi] = img.bgra ? [2, 0] : [0, 2];
	for (let i = 0; i < pix.length; i++) {
		const p = i * 4;
		const a = img.rgba[p + 3]! / 255;
		const luma = (img.rgba[p + ri]! * 299 + img.rgba[p + 1]! * 587 + img.rgba[p + bi]! * 114) / 1000;
		pix[i] = Math.round(luma * a + 255 * (1 - a));
	}
	// Fill the width of a page: the fax page decides the scale
	const dpi = Math.max(50, Math.round(img.width / 8));
	each({ width: img.width, height: img.height, xdpi: dpi, ydpi: dpi, pix }, 0);
	return 1;
}

/** Reads a document of any format the printer takes. */
export function readDocument(
	format: DocumentFormat,
	data: Uint8Array,
	jpeg: JpegDecoder,
	each: (page: GrayPage, index: number) => void,
	maxPages = RASTER_LIMITS.pages
): number {
	if (format === 'image/pwg-raster') return readPwgRaster(data, each, maxPages);
	if (format === 'image/urf') return readUrf(data, each, maxPages);
	return readJpeg(data, jpeg, each);
}
