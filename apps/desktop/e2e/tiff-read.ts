/**
 * Reads the fax TIFF the app sends (written by neopbx-fax-printer with the
 * server's fax/document package: T.4 one-dimensional coding, an EOL before
 * every row) back into pages, for the tests that check what arrived. The
 * code tables are the standard's, as in neopbx-server/fax/ccitt.
 */

type Code = [number, string];

const WHITE: Code[] = [
	[0, '00110101'], [1, '000111'], [2, '0111'], [3, '1000'], [4, '1011'], [5, '1100'],
	[6, '1110'], [7, '1111'], [8, '10011'], [9, '10100'], [10, '00111'], [11, '01000'],
	[12, '001000'], [13, '000011'], [14, '110100'], [15, '110101'], [16, '101010'],
	[17, '101011'], [18, '0100111'], [19, '0001100'], [20, '0001000'], [21, '0010111'],
	[22, '0000011'], [23, '0000100'], [24, '0101000'], [25, '0101011'], [26, '0010011'],
	[27, '0100100'], [28, '0011000'], [29, '00000010'], [30, '00000011'], [31, '00011010'],
	[32, '00011011'], [33, '00010010'], [34, '00010011'], [35, '00010100'], [36, '00010101'],
	[37, '00010110'], [38, '00010111'], [39, '00101000'], [40, '00101001'], [41, '00101010'],
	[42, '00101011'], [43, '00101100'], [44, '00101101'], [45, '00000100'], [46, '00000101'],
	[47, '00001010'], [48, '00001011'], [49, '01010010'], [50, '01010011'], [51, '01010100'],
	[52, '01010101'], [53, '00100100'], [54, '00100101'], [55, '01011000'], [56, '01011001'],
	[57, '01011010'], [58, '01011011'], [59, '01001010'], [60, '01001011'], [61, '00110010'],
	[62, '00110011'], [63, '00110100'],
	[64, '11011'], [128, '10010'], [192, '010111'], [256, '0110111'], [320, '00110110'],
	[384, '00110111'], [448, '01100100'], [512, '01100101'], [576, '01101000'],
	[640, '01100111'], [704, '011001100'], [768, '011001101'], [832, '011010010'],
	[896, '011010011'], [960, '011010100'], [1024, '011010101'], [1088, '011010110'],
	[1152, '011010111'], [1216, '011011000'], [1280, '011011001'], [1344, '011011010'],
	[1408, '011011011'], [1472, '010011000'], [1536, '010011001'], [1600, '010011010'],
	[1664, '011000'], [1728, '010011011']
];

const BLACK: Code[] = [
	[0, '0000110111'], [1, '010'], [2, '11'], [3, '10'], [4, '011'], [5, '0011'],
	[6, '0010'], [7, '00011'], [8, '000101'], [9, '000100'], [10, '0000100'],
	[11, '0000101'], [12, '0000111'], [13, '00000100'], [14, '00000111'], [15, '000011000'],
	[16, '0000010111'], [17, '0000011000'], [18, '0000001000'], [19, '00001100111'],
	[20, '00001101000'], [21, '00001101100'], [22, '00000110111'], [23, '00000101000'],
	[24, '00000010111'], [25, '00000011000'], [26, '000011001010'], [27, '000011001011'],
	[28, '000011001100'], [29, '000011001101'], [30, '000001101000'], [31, '000001101001'],
	[32, '000001101010'], [33, '000001101011'], [34, '000011010010'], [35, '000011010011'],
	[36, '000011010100'], [37, '000011010101'], [38, '000011010110'], [39, '000011010111'],
	[40, '000001101100'], [41, '000001101101'], [42, '000011011010'], [43, '000011011011'],
	[44, '000001010100'], [45, '000001010101'], [46, '000001010110'], [47, '000001010111'],
	[48, '000001100100'], [49, '000001100101'], [50, '000001010010'], [51, '000001010011'],
	[52, '000000100100'], [53, '000000110111'], [54, '000000111000'], [55, '000000100111'],
	[56, '000000101000'], [57, '000001011000'], [58, '000001011001'], [59, '000000101011'],
	[60, '000000101100'], [61, '000001011010'], [62, '000001100110'], [63, '000001100111'],
	[64, '0000001111'], [128, '000011001000'], [192, '000011001001'], [256, '000001011011'],
	[320, '000000110011'], [384, '000000110100'], [448, '000000110101'],
	[512, '0000001101100'], [576, '0000001101101'], [640, '0000001001010'],
	[704, '0000001001011'], [768, '0000001001100'], [832, '0000001001101'],
	[896, '0000001110010'], [960, '0000001110011'], [1024, '0000001110100'],
	[1088, '0000001110101'], [1152, '0000001110110'], [1216, '0000001110111'],
	[1280, '0000001010010'], [1344, '0000001010011'], [1408, '0000001010100'],
	[1472, '0000001010101'], [1536, '0000001011010'], [1600, '0000001011011'],
	[1664, '0000001100100'], [1728, '0000001100101']
];

const EXTENDED: Code[] = [
	[1792, '00000001000'], [1856, '00000001100'], [1920, '00000001101'],
	[1984, '000000010010'], [2048, '000000010011'], [2112, '000000010100'],
	[2176, '000000010101'], [2240, '000000010110'], [2304, '000000010111'],
	[2368, '000000011100'], [2432, '000000011101'], [2496, '000000011110'],
	[2560, '000000011111']
];

const fromMap = (...lists: Code[][]) => new Map(lists.flat().map(([n, b]) => [b, n]));
const WHITE_IN = fromMap(WHITE, EXTENDED);
const BLACK_IN = fromMap(BLACK, EXTENDED);

/** A bilevel page: rows of stride bytes, the leftmost pixel in the highest bit, 1 is black. */
export interface Bilevel {
	width: number;
	height: number;
	stride: number;
	bits: Uint8Array;
}

export function newBilevel(width: number, height: number): Bilevel {
	const stride = (width + 7) >> 3;
	return { width, height, stride, bits: new Uint8Array(stride * height) };
}

export const isBlack = (p: Bilevel, x: number, y: number) => (p.bits[y * p.stride + (x >> 3)]! & (0x80 >> (x & 7))) !== 0;

/** Reads MH data with EOLs back into a page; for the tests and the checks of what was sent. */
export function decodeMH(data: Uint8Array, width: number, height: number): Bilevel {
	const page = newBilevel(width, height);
	const total = data.length * 8;
	let pos = 0;
	const bit = () => {
		if (pos >= total) throw new Error('ccitt: the data ends early');
		const b = (data[pos >> 3]! >> (7 - (pos & 7))) & 1;
		pos++;
		return b;
	};
	const skipEOL = () => {
		let zeros = 0;
		for (;;) {
			const b = bit();
			if (b === 0) zeros++;
			else if (zeros >= 11) return;
			else throw new Error('ccitt: no EOL where one belongs');
		}
	};
	const code = (black: boolean): number => {
		const table = black ? BLACK_IN : WHITE_IN;
		let s = '';
		for (let i = 0; i < 13; i++) {
			s += bit() ? '1' : '0';
			const n = table.get(s);
			if (n !== undefined) return n;
		}
		throw new Error('ccitt: an unknown code');
	};
	for (let y = 0; y < height; y++) {
		skipEOL();
		let x = 0;
		let black = false;
		while (x < width) {
			let n = 0;
			for (;;) {
				const c = code(black);
				n += c;
				if (c < 64) break;
			}
			if (x + n > width) throw new Error('ccitt: a row longer than the page');
			if (black) for (let i = x; i < x + n; i++) page.bits[y * page.stride + (i >> 3)]! |= 0x80 >> (i & 7);
			x += n;
			black = !black;
		}
	}
	return page;
}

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

/** The pages of a fax TIFF (one strip a page, little-endian): width, height, resolution and the coded rows. */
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

