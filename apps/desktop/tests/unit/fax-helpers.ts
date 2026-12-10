/** Test documents: PWG raster and Apple raster pages drawn from a function, coded as the systems code them. */

/** Codes one line with the run coding of PWG raster and URF (bytes per pixel bpp). */
function codeLine(line: Uint8Array, bpp: number): number[] {
	const out: number[] = [];
	const px = line.length / bpp;
	const same = (a: number, b: number) => {
		for (let k = 0; k < bpp; k++) if (line[a * bpp + k] !== line[b * bpp + k]) return false;
		return true;
	};
	let x = 0;
	while (x < px) {
		let run = 1;
		while (x + run < px && run < 128 && same(x, x + run)) run++;
		if (run > 1) {
			out.push(run - 1, ...line.subarray(x * bpp, x * bpp + bpp));
			x += run;
			continue;
		}
		let lit = 1;
		while (x + lit < px && lit < 128 && !(x + lit + 1 < px && same(x + lit, x + lit + 1))) lit++;
		out.push(257 - lit, ...line.subarray(x * bpp, (x + lit) * bpp));
		x += lit;
	}
	return out;
}

/** Codes a page's lines, joining equal lines into one with a repeat count. */
function codePage(lines: Uint8Array[], bpp: number): number[] {
	const out: number[] = [];
	for (let y = 0; y < lines.length; ) {
		let rep = 1;
		while (y + rep < lines.length && rep < 256 && Buffer.compare(lines[y]!, lines[y + rep]!) === 0) rep++;
		out.push(rep - 1, ...codeLine(lines[y]!, bpp));
		y += rep;
	}
	return out;
}

export interface TestPage {
	width: number;
	height: number;
	dpi: number;
	/** 0 black to 255 white at (x, y) */
	at: (x: number, y: number) => number;
}

/** A page with a black frame 1/6 inch inside the edge, a box at the top left and a bar whose width tells the page's number. */
export function framedPage(widthIn: number, heightIn: number, dpi: number, index = 0): TestPage {
	const width = Math.round(widthIn * dpi);
	const height = Math.round(heightIn * dpi);
	const m = Math.round(dpi / 6);
	const t = Math.max(2, Math.round(dpi / 50));
	return {
		width,
		height,
		dpi,
		at: (x, y) => {
			const frame =
				(x >= m && x < width - m && ((y >= m && y < m + t) || (y >= height - m - t && y < height - m))) ||
				(y >= m && y < height - m && ((x >= m && x < m + t) || (x >= width - m - t && x < width - m)));
			const box = x >= 2 * m && x < 3 * m && y >= 2 * m && y < 3 * m;
			const bar = y >= 4 * m && y < 5 * m && x >= 2 * m && x < 2 * m + (index + 1) * m;
			return frame || box || bar ? 0 : 255;
		}
	};
}

/** A PWG raster document of the pages: sgray_8 (8 bits), black_1 (1 bit) or srgb_8 (24 bits). */
export function pwgRaster(pages: TestPage[], kind: 'sgray_8' | 'black_1' | 'srgb_8' = 'sgray_8'): Buffer {
	const parts: Buffer[] = [Buffer.from('RaS2', 'latin1')];
	for (const p of pages) {
		const h = Buffer.alloc(1796);
		h.write('PwgRaster', 0, 'latin1');
		h.writeUInt32BE(p.dpi, 276);
		h.writeUInt32BE(p.dpi, 280);
		h.writeUInt32BE(p.width, 372);
		h.writeUInt32BE(p.height, 376);
		const bits = kind === 'black_1' ? 1 : 8;
		const bpp = kind === 'srgb_8' ? 24 : bits;
		h.writeUInt32BE(bits, 384);
		h.writeUInt32BE(bpp, 388);
		h.writeUInt32BE(Math.ceil((p.width * bpp) / 8), 392);
		h.writeUInt32BE(kind === 'black_1' ? 3 : kind === 'srgb_8' ? 19 : 18, 400);
		h.writeUInt32BE(kind === 'srgb_8' ? 3 : 1, 420);
		const lines: Uint8Array[] = [];
		for (let y = 0; y < p.height; y++) {
			const line = new Uint8Array(Math.ceil((p.width * bpp) / 8));
			for (let x = 0; x < p.width; x++) {
				const v = p.at(x, y);
				if (kind === 'black_1') {
					if (v < 128) line[x >> 3]! |= 0x80 >> (x & 7);
				} else if (kind === 'srgb_8') line.set([v, v, v], x * 3);
				else line[x] = v;
			}
			lines.push(line);
		}
		parts.push(h, Buffer.from(codePage(lines, Math.max(1, bpp >> 3))));
	}
	return Buffer.concat(parts);
}

/** An Apple raster (URF) document of the pages in sGray, 8 bits. */
export function urf(pages: TestPage[]): Buffer {
	const head = Buffer.alloc(12);
	head.write('UNIRAST\0', 0, 'latin1');
	head.writeUInt32BE(pages.length, 8);
	const parts: Buffer[] = [head];
	for (const p of pages) {
		const h = Buffer.alloc(32);
		h[0] = 8;
		h[1] = 0;
		h.writeUInt32BE(p.width, 12);
		h.writeUInt32BE(p.height, 16);
		h.writeUInt32BE(p.dpi, 20);
		const lines: Uint8Array[] = [];
		for (let y = 0; y < p.height; y++) {
			const line = new Uint8Array(p.width);
			for (let x = 0; x < p.width; x++) line[x] = p.at(x, y);
			lines.push(line);
		}
		parts.push(h, Buffer.from(codePage(lines, 1)));
	}
	return Buffer.concat(parts);
}
