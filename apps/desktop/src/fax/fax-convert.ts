/**
 * A printed document to fax pages, in a worker thread so a long document
 * never holds up the app's main process (and with it the calls). The main
 * process decodes JPEG with Electron's image decoder first and sends the
 * pixels; raster formats are read here.
 */

import { parentPort } from 'node:worker_threads';
import { keepPage, toFaxPage, type FaxPage } from './fax-page.ts';
import { readDocument, RasterError, type DocumentFormat, type JpegDecoder } from './raster.ts';

export interface ConvertRequest {
	format: DocumentFormat;
	data: Uint8Array;
	/** JPEG only: the decoded picture */
	picture?: { width: number; height: number; rgba: Uint8Array; bgra?: boolean };
	maxPages: number;
}

export type ConvertAnswer = { ok: true; pages: FaxPage[] } | { ok: false; error: 'too_many_pages' | 'unreadable' };

/** Converts a document; pages over maxPages refuse the whole document. */
export function convertDocument(r: ConvertRequest): ConvertAnswer {
	const pages: FaxPage[] = [];
	const decode: JpegDecoder = () => r.picture ?? null;
	try {
		readDocument(r.format, r.data, decode, (g) => pages.push(keepPage(toFaxPage(g))), r.maxPages);
	} catch (e) {
		if (e instanceof RasterError && /more than \d+ pages/.test(e.message)) return { ok: false, error: 'too_many_pages' };
		return { ok: false, error: 'unreadable' };
	}
	return { ok: true, pages };
}

// In a worker: answer each request with its pages
if (parentPort) {
	const port = parentPort;
	port.on('message', (m: { id: number; request: ConvertRequest }) => {
		const answer = convertDocument(m.request);
		const transfer = answer.ok ? answer.pages.flatMap((p) => [p.mh.buffer as ArrayBuffer]) : [];
		port.postMessage({ id: m.id, answer }, transfer);
	});
}
