/**
 * The documents the fax printer's end-to-end tests print, and the reader of
 * the PDF the server keeps of a fax. Every page has a frame 15 mm inside
 * its edges and, 40 mm from the top, a bar whose length says which page it
 * is: 30 mm on the first page of a document, 60 mm on the second and so on.
 */

import zlib from 'node:zlib';

const MM = 72 / 25.4;

/** A PDF of A4 (or Letter) pages drawn with filled rectangles; landscape lays the page on its side. */
export function testPdf(pages: number, o: { letter?: boolean; landscape?: boolean } = {}): Buffer {
	let w = o.letter ? 612 : 595.28;
	let h = o.letter ? 792 : 841.89;
	if (o.landscape) [w, h] = [h, w];
	const objects: string[] = [];
	const kids: number[] = [];
	// 1 catalog, 2 pages, then page and content pairs
	for (let i = 0; i < pages; i++) {
		const m = 15 * MM;
		const t = 1.5 * MM;
		const barLen = (i + 1) * 30 * MM;
		const content = [
			'0 0 0 rg',
			// The frame
			`${m} ${m} ${w - 2 * m} ${t} re f`,
			`${m} ${h - m - t} ${w - 2 * m} ${t} re f`,
			`${m} ${m} ${t} ${h - 2 * m} re f`,
			`${w - m - t} ${m} ${t} ${h - 2 * m} re f`,
			// The bar that names the page
			`${25 * MM} ${h - 40 * MM - 4 * MM} ${barLen} ${4 * MM} re f`
		].join('\n');
		const pageNo = 3 + i * 2;
		kids.push(pageNo);
		objects[pageNo] = `<< /Type /Page /Parent 2 0 R /MediaBox [0 0 ${w.toFixed(2)} ${h.toFixed(2)}] /Contents ${pageNo + 1} 0 R /Resources << >> >>`;
		objects[pageNo + 1] = `<< /Length ${content.length} >>\nstream\n${content}\nendstream`;
	}
	objects[1] = '<< /Type /Catalog /Pages 2 0 R >>';
	objects[2] = `<< /Type /Pages /Kids [${kids.map((k) => `${k} 0 R`).join(' ')}] /Count ${pages} >>`;
	let out = '%PDF-1.4\n';
	const offsets: number[] = [];
	for (let n = 1; n < objects.length; n++) {
		offsets[n] = Buffer.byteLength(out, 'latin1');
		out += `${n} 0 obj\n${objects[n]}\nendobj\n`;
	}
	const xref = Buffer.byteLength(out, 'latin1');
	out += `xref\n0 ${objects.length}\n0000000000 65535 f \n`;
	for (let n = 1; n < objects.length; n++) out += `${String(offsets[n]).padStart(10, '0')} 00000 n \n`;
	out += `trailer\n<< /Size ${objects.length} /Root 1 0 R >>\nstartxref\n${xref}\n%%EOF\n`;
	return Buffer.from(out, 'latin1');
}

export interface PdfPage {
	width: number;
	height: number;
	/** Rows of bits, 1 is black (the server writes Decode [1 0]) */
	bits: Uint8Array;
	stride: number;
}

/** The page images of a fax's PDF as the server writes it (fax/document/pdf.go). */
export function pdfImages(pdf: Buffer): PdfPage[] {
	const s = pdf.toString('latin1');
	const out: PdfPage[] = [];
	const re = /\/Subtype \/Image \/Width (\d+) \/Height (\d+) [^>]*\/Length (\d+) >>\nstream\n/g;
	for (let m = re.exec(s); m; m = re.exec(s)) {
		const width = Number(m[1]);
		const height = Number(m[2]);
		const len = Number(m[3]);
		const at = m.index + m[0].length;
		const bits = new Uint8Array(zlib.inflateSync(pdf.subarray(at, at + len)));
		out.push({ width, height, bits, stride: (width + 7) >> 3 });
	}
	return out;
}

/** The length in millimetres of the longest black run on the rows of a band of the page (from mm to mm, from the top). */
export function barAt(p: PdfPage, fromMm: number, toMm: number, dpiAcross = 204, dpiDown = 196): number {
	let best = 0;
	for (let y = Math.round((fromMm / 25.4) * dpiDown); y < Math.min(p.height, Math.round((toMm / 25.4) * dpiDown)); y++) {
		let run = 0;
		for (let x = 0; x < p.width; x++) {
			if (p.bits[y * p.stride + (x >> 3)]! & (0x80 >> (x & 7))) best = Math.max(best, ++run);
			else run = 0;
		}
	}
	return Math.round((best / dpiAcross) * 25.4);
}
