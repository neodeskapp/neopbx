/**
 * Turns printed pages into fax pages and the fax into the file the send
 * route takes (docs/fax.md, POST /api/faxes): every page 1728 pixels wide at
 * 204 dpi and at 196 dpi down (fine), black and white, written as a TIFF of
 * MH-coded pages, which the server reads page by page (fax/document,
 * ReadTIFF). A4 and Letter keep their size; a page wider than the fax line
 * is scaled to fit, so nothing at the margins is cut. A landscape page is
 * turned to stand upright, as a fax machine prints it.
 */

import zlib from 'node:zlib';
import { encodeMH, newBilevel, type Bilevel } from './ccitt.ts';
import type { GrayPage } from './raster.ts';

export const FAX_WIDTH = 1728;
export const FAX_XRES = 204;
export const FAX_YRES = 196;

/** Turns a page 90 degrees counter-clockwise: the top of a landscape page goes to the left edge. */
export function rotateLeft(p: GrayPage): GrayPage {
	const out = new Uint8Array(p.width * p.height);
	const w = p.height;
	const h = p.width;
	for (let y = 0; y < p.height; y++) {
		for (let x = 0; x < p.width; x++) {
			// (x, y) goes to (y, width - 1 - x)
			out[(p.width - 1 - x) * w + y] = p.pix[y * p.width + x]!;
		}
	}
	return { width: w, height: h, xdpi: p.ydpi, ydpi: p.xdpi, pix: out };
}

/** Scales gray by area averaging (each target pixel the mean of the source pixels it covers). */
export function resample(p: GrayPage, tw: number, th: number): Uint8Array {
	const out = new Uint8Array(tw * th);
	const sx = p.width / tw;
	const sy = p.height / th;
	const acc = new Float64Array(tw);
	const weight = new Float64Array(tw);
	// Column spans, computed once
	const x0 = new Int32Array(tw);
	const x1 = new Int32Array(tw);
	const xw0 = new Float64Array(tw);
	const xw1 = new Float64Array(tw);
	for (let tx = 0; tx < tw; tx++) {
		const a = tx * sx;
		const b = Math.min(p.width, (tx + 1) * sx);
		x0[tx] = Math.floor(a);
		x1[tx] = Math.min(p.width - 1, Math.ceil(b) - 1);
		xw0[tx] = 1 - (a - Math.floor(a));
		xw1[tx] = b - Math.floor(b) || 1;
	}
	for (let ty = 0; ty < th; ty++) {
		acc.fill(0);
		weight.fill(0);
		const a = ty * sy;
		const b = Math.min(p.height, (ty + 1) * sy);
		const y0 = Math.floor(a);
		const y1 = Math.min(p.height - 1, Math.ceil(b) - 1);
		for (let y = y0; y <= y1; y++) {
			const wy = y === y0 ? 1 - (a - y0) : y === y1 ? b - Math.floor(b) || 1 : 1;
			const row = y * p.width;
			for (let tx = 0; tx < tw; tx++) {
				const s = x0[tx]!;
				const e = x1[tx]!;
				for (let x = s; x <= e; x++) {
					const wx = x === s ? xw0[tx]! : x === e ? xw1[tx]! : 1;
					const w = wx * wy;
					acc[tx]! += p.pix[row + x]! * w;
					weight[tx]! += w;
				}
			}
		}
		for (let tx = 0; tx < tw; tx++) out[ty * tw + tx] = weight[tx]! > 0 ? Math.round(acc[tx]! / weight[tx]!) : 255;
	}
	return out;
}

/** Whether a page is mostly a picture: then gray is drawn as dots, else cut at the middle like text. */
export function looksLikePhoto(gray: Uint8Array): boolean {
	let mid = 0;
	for (let i = 0; i < gray.length; i++) {
		const v = gray[i]!;
		if (v > 40 && v < 215) mid++;
	}
	return mid / gray.length > 0.08;
}

/** Makes a fax page of a printed page. */
export function toFaxPage(page: GrayPage): Bilevel {
	let p = page;
	// A page that lies on its side stands up
	if (p.width / p.xdpi > p.height / p.ydpi) p = rotateLeft(p);
	const widthIn = p.width / p.xdpi;
	const heightIn = p.height / p.ydpi;
	const scale = Math.min(1, FAX_WIDTH / (widthIn * FAX_XRES));
	const tw = Math.max(1, Math.min(FAX_WIDTH, Math.round(widthIn * FAX_XRES * scale)));
	const th = Math.max(1, Math.round(heightIn * FAX_YRES * scale));
	const gray = resample(p, tw, th);
	const out = newBilevel(FAX_WIDTH, th);
	const left = (FAX_WIDTH - tw) >> 1;
	const set = (x: number, y: number) => {
		out.bits[y * out.stride + ((left + x) >> 3)]! |= 0x80 >> ((left + x) & 7);
	};
	if (looksLikePhoto(gray)) {
		// Floyd and Steinberg's error diffusion
		let cur = new Float32Array(tw + 2);
		let next = new Float32Array(tw + 2);
		for (let y = 0; y < th; y++) {
			for (let x = 0; x < tw; x++) {
				const v = gray[y * tw + x]! + cur[x + 1]!;
				const ink = v < 128;
				if (ink) set(x, y);
				const err = v - (ink ? 0 : 255);
				cur[x + 2]! += (err * 7) / 16;
				next[x]! += (err * 3) / 16;
				next[x + 1]! += (err * 5) / 16;
				next[x + 2]! += err / 16;
			}
			[cur, next] = [next, cur];
			next.fill(0);
		}
	} else {
		for (let y = 0; y < th; y++) for (let x = 0; x < tw; x++) if (gray[y * tw + x]! < 128) set(x, y);
	}
	return out;
}

/** A fax page and its coded rows, as the fax keeps it until it is sent. */
export interface FaxPage {
	width: number;
	height: number;
	mh: Uint8Array;
	/** The page as a small PNG for the window */
	preview: Buffer;
}

/** Codes a page and draws its preview. */
export function keepPage(p: Bilevel, previewWidth = 420): FaxPage {
	return { width: p.width, height: p.height, mh: encodeMH(p), preview: previewPng(p, previewWidth) };
}

// ---- TIFF

const TIFF_TAG = {
	newSubfileType: 254,
	imageWidth: 256,
	imageLength: 257,
	bitsPerSample: 258,
	compression: 259,
	photometric: 262,
	fillOrder: 266,
	stripOffsets: 273,
	samplesPerPixel: 277,
	rowsPerStrip: 278,
	stripByteCounts: 279,
	xResolution: 282,
	yResolution: 283,
	t4Options: 292,
	resolutionUnit: 296,
	pageNumber: 297
};

/** Writes the pages as one TIFF, little-endian, one strip a page: what POST /api/faxes takes as the file. The coded pages come first, then one IFD a page. */
export function writeTiff(pages: readonly FaxPage[]): Buffer {
	const ENTRIES = 16;
	const ifdSize = 2 + ENTRIES * 12 + 4 + 16;
	const header = Buffer.alloc(8);
	header.write('II', 0, 'latin1');
	header.writeUInt16LE(42, 2);
	const parts: Buffer[] = [header];
	let offset = 8;
	const dataAt: number[] = [];
	for (const p of pages) {
		dataAt.push(offset);
		const data = Buffer.from(p.mh);
		parts.push(data);
		offset += data.length;
		if (offset & 1) {
			parts.push(Buffer.alloc(1));
			offset++;
		}
	}
	header.writeUInt32LE(pages.length ? offset : 0, 4);
	const SHORT = 3;
	const LONG = 4;
	const RATIONAL = 5;
	pages.forEach((p, i) => {
		const ifdAt = offset + i * ifdSize;
		const rationalAt = ifdAt + ifdSize - 16;
		const next = i === pages.length - 1 ? 0 : ifdAt + ifdSize;
		const ifd = Buffer.alloc(ifdSize);
		ifd.writeUInt16LE(ENTRIES, 0);
		let e = 2;
		const entry = (tag: number, type: number, count: number, value: number, value2?: number) => {
			ifd.writeUInt16LE(tag, e);
			ifd.writeUInt16LE(type, e + 2);
			ifd.writeUInt32LE(count, e + 4);
			if (type === SHORT) {
				ifd.writeUInt16LE(value, e + 8);
				if (value2 !== undefined) ifd.writeUInt16LE(value2, e + 10);
			} else ifd.writeUInt32LE(value, e + 8);
			e += 12;
		};
		// In the order of their numbers, as TIFF asks
		entry(TIFF_TAG.newSubfileType, LONG, 1, 2);
		entry(TIFF_TAG.imageWidth, LONG, 1, p.width);
		entry(TIFF_TAG.imageLength, LONG, 1, p.height);
		entry(TIFF_TAG.bitsPerSample, SHORT, 1, 1);
		entry(TIFF_TAG.compression, SHORT, 1, 3);
		entry(TIFF_TAG.photometric, SHORT, 1, 0);
		entry(TIFF_TAG.fillOrder, SHORT, 1, 1);
		entry(TIFF_TAG.stripOffsets, LONG, 1, dataAt[i]!);
		entry(TIFF_TAG.samplesPerPixel, SHORT, 1, 1);
		entry(TIFF_TAG.rowsPerStrip, LONG, 1, p.height);
		entry(TIFF_TAG.stripByteCounts, LONG, 1, p.mh.length);
		entry(TIFF_TAG.xResolution, RATIONAL, 1, rationalAt);
		entry(TIFF_TAG.yResolution, RATIONAL, 1, rationalAt + 8);
		entry(TIFF_TAG.t4Options, LONG, 1, 0);
		entry(TIFF_TAG.resolutionUnit, SHORT, 1, 2);
		entry(TIFF_TAG.pageNumber, SHORT, 2, i, pages.length);
		ifd.writeUInt32LE(next, e);
		ifd.writeUInt32LE(FAX_XRES, ifdSize - 16);
		ifd.writeUInt32LE(1, ifdSize - 12);
		ifd.writeUInt32LE(FAX_YRES, ifdSize - 8);
		ifd.writeUInt32LE(1, ifdSize - 4);
		parts.push(ifd);
	});
	return Buffer.concat(parts);
}

/** The pages of a TIFF this module wrote: width, height and the coded rows. For the tests and the end-to-end checks. */
export function readTiffPages(tif: Uint8Array): { width: number; height: number; xres: number; yres: number; mh: Uint8Array }[] {
	const b = Buffer.from(tif.buffer, tif.byteOffset, tif.byteLength);
	if (b.toString('latin1', 0, 2) !== 'II' || b.readUInt16LE(2) !== 42) throw new Error('not a little-endian TIFF');
	const out = [];
	let at = b.readUInt32LE(4);
	const seen = new Set<number>();
	while (at) {
		if (seen.has(at) || at + 2 > b.length) throw new Error('a broken IFD chain');
		seen.add(at);
		const n = b.readUInt16LE(at);
		const tags = new Map<number, number>();
		for (let i = 0; i < n; i++) {
			const e = at + 2 + i * 12;
			const type = b.readUInt16LE(e + 2);
			tags.set(b.readUInt16LE(e), type === 3 ? b.readUInt16LE(e + 8) : b.readUInt32LE(e + 8));
		}
		const rational = (tag: number) => {
			const off = tags.get(tag) ?? 0;
			return off ? b.readUInt32LE(off) / b.readUInt32LE(off + 4) : 0;
		};
		const off = tags.get(TIFF_TAG.stripOffsets)!;
		const len = tags.get(TIFF_TAG.stripByteCounts)!;
		out.push({
			width: tags.get(TIFF_TAG.imageWidth)!,
			height: tags.get(TIFF_TAG.imageLength)!,
			xres: rational(TIFF_TAG.xResolution),
			yres: rational(TIFF_TAG.yResolution),
			mh: new Uint8Array(b.subarray(off, off + len))
		});
		at = b.readUInt32LE(at + 2 + n * 12);
	}
	return out;
}

// ---- PNG previews

const CRC_TABLE = (() => {
	const t = new Uint32Array(256);
	for (let n = 0; n < 256; n++) {
		let c = n;
		for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
		t[n] = c >>> 0;
	}
	return t;
})();

function crc32(buf: Buffer): number {
	let c = 0xffffffff;
	for (let i = 0; i < buf.length; i++) c = CRC_TABLE[(c ^ buf[i]!) & 0xff]! ^ (c >>> 8);
	return (c ^ 0xffffffff) >>> 0;
}

function chunk(type: string, data: Buffer): Buffer {
	const len = Buffer.alloc(4);
	len.writeUInt32BE(data.length, 0);
	const td = Buffer.concat([Buffer.from(type, 'latin1'), data]);
	const crc = Buffer.alloc(4);
	crc.writeUInt32BE(crc32(td), 0);
	return Buffer.concat([len, td, crc]);
}

/** Writes 8-bit gray pixels as a PNG. */
export function grayPng(width: number, height: number, gray: Uint8Array): Buffer {
	const raw = Buffer.alloc((width + 1) * height);
	for (let y = 0; y < height; y++) {
		raw[y * (width + 1)] = 0;
		raw.set(gray.subarray(y * width, (y + 1) * width), y * (width + 1) + 1);
	}
	const ihdr = Buffer.alloc(13);
	ihdr.writeUInt32BE(width, 0);
	ihdr.writeUInt32BE(height, 4);
	ihdr[8] = 8;
	ihdr[9] = 0;
	return Buffer.concat([
		Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
		chunk('IHDR', ihdr),
		chunk('IDAT', zlib.deflateSync(raw, { level: 6 })),
		chunk('IEND', Buffer.alloc(0))
	]);
}

/** A fax page drawn small, in gray, with its pixels made square again (the fax's rows are 196 to the inch, its columns 204). */
export function previewPng(p: Bilevel, width: number): Buffer {
	const height = Math.max(1, Math.round((p.height * (FAX_XRES / FAX_YRES) * width) / p.width));
	const gray = new Uint8Array(width * height);
	const sx = p.width / width;
	const sy = p.height / height;
	for (let ty = 0; ty < height; ty++) {
		const y0 = Math.floor(ty * sy);
		const y1 = Math.max(y0 + 1, Math.floor((ty + 1) * sy));
		for (let tx = 0; tx < width; tx++) {
			const x0 = Math.floor(tx * sx);
			const x1 = Math.max(x0 + 1, Math.floor((tx + 1) * sx));
			let black = 0;
			for (let y = y0; y < y1; y++)
				for (let x = x0; x < x1; x++) if (p.bits[y * p.stride + (x >> 3)]! & (0x80 >> (x & 7))) black++;
			gray[ty * width + tx] = 255 - Math.round((black * 255) / ((y1 - y0) * (x1 - x0)));
		}
	}
	return grayPng(width, height, gray);
}
