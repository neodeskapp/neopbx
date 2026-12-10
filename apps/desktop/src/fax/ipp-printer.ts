/**
 * The printer "NeoPBX Fax": an IPP Everywhere printer (PWG 5100.14) that
 * takes print jobs and hands each finished document to the app, which shows
 * it in the fax window (docs/desktop-fax.md). It prints nothing: a job is
 * done once its pages arrived. Only the document data of the job being
 * received is held, in memory; finished jobs keep their attributes for
 * Get-Jobs and nothing else.
 *
 * The class answers one request at a time and knows nothing of HTTP: the
 * server (ipp-server.ts) checks the address, the secret and the size and
 * passes the request on.
 */

import crypto from 'node:crypto';
import zlib from 'node:zlib';
import {
	attr,
	decodeMessage,
	encodeMessage,
	findAttr,
	IppParseError,
	TAG,
	textOf,
	type IppAttr,
	type IppGroup,
	type IppMessage,
	type IppValue
} from './ipp-codec.ts';
import { sniffFormat, type DocumentFormat } from './raster.ts';

export const OP = {
	printJob: 0x0002,
	validateJob: 0x0004,
	createJob: 0x0005,
	sendDocument: 0x0006,
	cancelJob: 0x0008,
	getJobAttributes: 0x0009,
	getJobs: 0x000a,
	getPrinterAttributes: 0x000b,
	cancelMyJobs: 0x0039,
	closeJob: 0x003b,
	identifyPrinter: 0x003c
} as const;

export const STATUS = {
	ok: 0x0000,
	okIgnored: 0x0001,
	badRequest: 0x0400,
	forbidden: 0x0401,
	notAuthorized: 0x0403,
	notPossible: 0x0404,
	notFound: 0x0406,
	tooLarge: 0x0408,
	formatNotSupported: 0x040a,
	attributesNotSupported: 0x040b,
	conflicting: 0x040e,
	compressionNotSupported: 0x040f,
	compressionError: 0x0410,
	formatError: 0x0411,
	internal: 0x0500,
	operationNotSupported: 0x0501,
	versionNotSupported: 0x0503,
	notAcceptingJobs: 0x0506,
	multipleDocumentsNotSupported: 0x0509
} as const;

/** Job states of RFC 8011. */
export const JOB_STATE = { pending: 3, held: 4, processing: 5, stopped: 6, canceled: 7, aborted: 8, completed: 9 };

/** The media the printer takes: a fax page is A4 or Letter. Sizes in hundredths of a millimetre. */
export const MEDIA = {
	iso_a4_210x297mm: { x: 21000, y: 29700 },
	na_letter_8$5x11in: { x: 21590, y: 27940 }
} as const;
export const MEDIA_NAMES = ['iso_a4_210x297mm', 'na_letter_8.5x11in'] as const;
export type MediaName = (typeof MEDIA_NAMES)[number];
const mediaSize = (m: MediaName) => (m === 'iso_a4_210x297mm' ? MEDIA.iso_a4_210x297mm : MEDIA.na_letter_8$5x11in);

/** The margins a fax page keeps: 1/6 inch, as most printers have, so nothing is cut at the edge. */
export const MARGIN = 423;

/** The raster resolution the system draws pages at; the app scales them to fax resolution. */
export const RASTER_DPI = 300;

/** A finished document, handed to the app. */
export interface ReceivedJob {
	id: number;
	name: string;
	user: string;
	format: DocumentFormat;
	data: Buffer;
	media: MediaName;
	/** 3 portrait, 4 landscape, 5 reverse landscape, 6 reverse portrait */
	orientation: number;
	receivedAt: Date;
}

export interface PrinterOptions {
	/** The name people see, "NeoPBX Fax" */
	info: string;
	/** A urn:uuid: kept per person, so the system knows the printer again */
	uuid: string;
	/** The largest document in bytes, after decompression */
	maxBytes: number;
	/** The media the printer starts with: A4, or Letter where people use it */
	defaultMedia: MediaName;
	/** Where the printer's icons are, http://127.0.0.1:<port>/icon-<size>.png */
	iconUri: (size: number) => string;
	/** Called once a job's document has arrived whole */
	onJob: (job: ReceivedJob) => void;
	/** Called when Identify-Printer asks the printer to show itself */
	onIdentify?: () => void;
	now?: () => Date;
}

interface Job {
	id: number;
	uuid: string;
	name: string;
	user: string;
	state: number;
	reasons: string[];
	format: string;
	media: MediaName;
	orientation: number;
	createdAt: Date;
	processingAt: Date | null;
	completedAt: Date | null;
	bytes: number;
	documents: number;
	/** Waiting for Send-Document or Close-Job */
	open: boolean;
}

/** What the request came in on, for the answers' URIs. */
export interface RequestContext {
	/** ipp://127.0.0.1:<port>/ipp/print (with the secret's path when the request used it) */
	printerUri: string;
	/** The account that may print; requests that name another account are refused (Get-Jobs my-jobs etc. follow it) */
	user: string;
	/** The request carried the secret: job operations need it */
	authorized: boolean;
}

const SUPPORTED_OPS = Object.values(OP);
const FORMATS = ['application/octet-stream', 'image/jpeg', 'image/pwg-raster', 'image/urf'];
const KEEP_JOBS = 50;
const MAX_JOB_NAME = 255;

/** The attributes a job may carry, with whether the printer takes the value. */
type Check = (a: IppAttr) => boolean;
const one = (a: IppAttr) => a.values.length === 1;
const isInt = (a: IppAttr, ok: (n: number) => boolean) =>
	one(a) && (a.tag === TAG.integer || a.tag === TAG.enum) && ok(a.values[0] as number);
const isKeyword = (a: IppAttr, ok: readonly string[]) =>
	one(a) && (a.tag === TAG.keyword || a.tag === TAG.name) && ok.includes(a.values[0] as string);

function mediaFromCol(col: IppAttr[]): MediaName | null | undefined {
	const size = col.find((m) => m.name === 'media-size');
	if (!size) return undefined;
	const dims = size.values[0] as IppAttr[];
	const x = dims.find((m) => m.name === 'x-dimension')?.values[0];
	const y = dims.find((m) => m.name === 'y-dimension')?.values[0];
	if (typeof x !== 'number' || typeof y !== 'number') return null;
	for (const name of MEDIA_NAMES) {
		const s = mediaSize(name);
		// Portrait or landscape, within a millimetre
		if ((Math.abs(s.x - x) <= 100 && Math.abs(s.y - y) <= 100) || (Math.abs(s.x - y) <= 100 && Math.abs(s.y - x) <= 100))
			return name;
	}
	return null;
}

const JOB_TEMPLATE: Record<string, Check> = {
	copies: (a) => isInt(a, (n) => n === 1),
	finishings: (a) => a.values.every((v) => v === 3),
	'job-priority': (a) => isInt(a, (n) => n >= 1 && n <= 100),
	'job-sheets': (a) => isKeyword(a, ['none']),
	'job-hold-until': (a) => isKeyword(a, ['no-hold']),
	media: (a) => isKeyword(a, MEDIA_NAMES),
	'media-col': (a) => one(a) && a.tag === TAG.begCollection && mediaFromCol(a.values[0] as IppAttr[]) !== null,
	'multiple-document-handling': (a) =>
		isKeyword(a, ['separate-documents-uncollated-copies', 'separate-documents-collated-copies']),
	'number-up': (a) => isInt(a, (n) => n === 1),
	'orientation-requested': (a) => isInt(a, (n) => n >= 3 && n <= 6),
	'output-bin': (a) => isKeyword(a, ['face-down']),
	'page-ranges': () => false,
	'print-color-mode': (a) => isKeyword(a, ['auto', 'monochrome', 'color']),
	'print-content-optimize': (a) => isKeyword(a, ['auto', 'text', 'graphic', 'photo', 'text-and-graphic']),
	'print-quality': (a) => isInt(a, (n) => n >= 3 && n <= 5),
	'print-rendering-intent': (a) => isKeyword(a, ['auto']),
	'print-scaling': (a) => isKeyword(a, ['auto', 'auto-fit', 'fill', 'fit', 'none']),
	'printer-resolution': (a) =>
		one(a) &&
		a.tag === TAG.resolution &&
		(a.values[0] as { x: number; y: number; units: number }).x === RASTER_DPI &&
		(a.values[0] as { x: number; y: number; units: number }).y === RASTER_DPI &&
		(a.values[0] as { x: number; y: number; units: number }).units === 3,
	sides: (a) => isKeyword(a, ['one-sided'])
};

/** Attributes of the request that are not job template ones but may arrive in the job group. */
const JOB_DESCRIPTION = new Set(['job-name', 'job-account-id', 'job-accounting-user-id']);

export class FaxPrinter {
	private readonly jobs: Job[] = [];
	private nextId = 1;
	private readonly startedAt: Date;
	private stateChangedAt: Date;
	private readonly now: () => Date;
	/** The data of the documents being received: only while a job is open */
	private readonly pending = new Map<number, Buffer>();

	private readonly o: PrinterOptions;

	constructor(o: PrinterOptions) {
		this.o = o;
		this.now = o.now ?? (() => new Date());
		this.startedAt = this.now();
		this.stateChangedAt = this.startedAt;
	}

	/** Seconds since the printer started, as IPP's printer-up-time counts. */
	private upTime(at: Date = this.now()): number {
		return Math.max(1, Math.floor((at.getTime() - this.startedAt.getTime()) / 1000) + 1);
	}

	/** Handles one request; a request that does not parse answers bad-request. */
	handle(body: Buffer, ctx: RequestContext): Buffer {
		let req: IppMessage;
		try {
			req = decodeMessage(body);
		} catch (e) {
			const id = body.length >= 8 ? body.readInt32BE(4) : 0;
			return this.answer({ major: 2, minor: 0, requestId: id }, STATUS.badRequest, [
				e instanceof IppParseError ? `The request does not read: ${e.message}.` : 'The request does not read.'
			]);
		}
		return this.dispatch(req, ctx);
	}

	private answer(
		req: { major: number; minor: number; requestId: number },
		status: number,
		message: string[] = [],
		groups: IppGroup[] = [],
		unsupported: IppAttr[] = []
	): Buffer {
		const op: IppAttr[] = [attr.charset('attributes-charset', 'utf-8'), attr.language('attributes-natural-language', 'en')];
		if (message.length) op.push(attr.text('status-message', message.join(' ')));
		const all: IppGroup[] = [{ tag: TAG.operation, attrs: op }];
		if (unsupported.length) all.push({ tag: TAG.unsupported, attrs: unsupported });
		all.push(...groups);
		const major = req.major === 1 || req.major === 2 ? req.major : 2;
		const minor = major === 1 ? 1 : 0;
		return encodeMessage({ major, minor, code: status, requestId: req.requestId, groups: all, data: Buffer.alloc(0) });
	}

	private dispatch(req: IppMessage, ctx: RequestContext): Buffer {
		if (req.major !== 1 && req.major !== 2) return this.answer(req, STATUS.versionNotSupported, ['Only IPP/1.1 and 2.x.']);
		if (req.requestId <= 0) return this.answer(req, STATUS.badRequest, ['The request-id must be above 0.']);
		const first = req.groups[0];
		if (!first || first.tag !== TAG.operation)
			return this.answer(req, STATUS.badRequest, ['The request has no operation attributes.']);
		// The order RFC 8011 4.1.4 asks: charset first, language second
		const [charset, language] = first.attrs;
		if (
			!charset ||
			charset.name !== 'attributes-charset' ||
			charset.tag !== TAG.charset ||
			!language ||
			language.name !== 'attributes-natural-language' ||
			language.tag !== TAG.naturalLanguage
		)
			return this.answer(req, STATUS.badRequest, ['attributes-charset and attributes-natural-language come first.']);
		if (String(charset.values[0]).toLowerCase() !== 'utf-8' && String(charset.values[0]).toLowerCase() !== 'us-ascii')
			return this.answer(req, 0x040d, ['Only utf-8.']);
		// Each group at most once, the operation group first
		const seen = new Set<number>();
		for (const g of req.groups) {
			if (seen.has(g.tag)) return this.answer(req, STATUS.badRequest, ['A group came twice.']);
			seen.add(g.tag);
		}
		const target = findAttr(req, TAG.operation, 'printer-uri') ?? findAttr(req, TAG.operation, 'job-uri');
		if (!target || target.tag !== TAG.uri) return this.answer(req, STATUS.badRequest, ['The request names no printer-uri.']);
		if (!(SUPPORTED_OPS as readonly number[]).includes(req.code))
			return this.answer(req, STATUS.operationNotSupported, ['The printer does not do this.']);
		const anonymous = req.code === OP.getPrinterAttributes || req.code === OP.validateJob || req.code === OP.identifyPrinter;
		if (!anonymous && !ctx.authorized) return this.answer(req, STATUS.notAuthorized, ['Not this printer’s address.']);
		switch (req.code) {
			case OP.getPrinterAttributes:
				return this.getPrinterAttributes(req, ctx);
			case OP.validateJob:
				return this.createOrValidate(req, ctx, 'validate');
			case OP.printJob:
				return this.createOrValidate(req, ctx, 'print');
			case OP.createJob:
				return this.createOrValidate(req, ctx, 'create');
			case OP.sendDocument:
				return this.sendDocument(req, ctx);
			case OP.closeJob:
				return this.closeJob(req, ctx);
			case OP.cancelJob:
				return this.cancelJob(req, ctx);
			case OP.cancelMyJobs:
				return this.cancelMyJobs(req, ctx);
			case OP.getJobAttributes:
				return this.getJobAttributes(req, ctx);
			case OP.getJobs:
				return this.getJobs(req, ctx);
			case OP.identifyPrinter:
				this.o.onIdentify?.();
				return this.answer(req, STATUS.ok);
		}
		return this.answer(req, STATUS.operationNotSupported);
	}

	// ---- the printer's attributes

	private printerState(): number {
		return this.jobs.some((j) => j.state === JOB_STATE.processing) ? 4 : 3;
	}

	private mediaCol(name: MediaName): IppAttr[] {
		const s = mediaSize(name);
		return [
			attr.keyword('media-key', name),
			attr.collection('media-size', [attr.int('x-dimension', s.x), attr.int('y-dimension', s.y)]),
			attr.text('media-size-name', name),
			attr.int('media-bottom-margin', MARGIN),
			attr.int('media-left-margin', MARGIN),
			attr.int('media-right-margin', MARGIN),
			attr.int('media-top-margin', MARGIN),
			attr.keyword('media-source', 'auto'),
			attr.keyword('media-type', 'stationery')
		].filter((a) => a.name !== 'media-key' && a.name !== 'media-size-name');
	}

	/** Every attribute the printer has, in the order the specification lists them. */
	printerAttributes(ctx: RequestContext): IppAttr[] {
		const now = this.now();
		const queued = this.jobs.filter((j) => j.state < JOB_STATE.canceled).length;
		const media = [...MEDIA_NAMES];
		const def = this.o.defaultMedia;
		const ordered = [def, ...media.filter((m) => m !== def)];
		const uriAuth = ctx.printerUri.includes('/ipp/print/') ? 'none' : 'basic';
		return [
			attr.charset('charset-configured', 'utf-8'),
			attr.charset('charset-supported', 'us-ascii', 'utf-8'),
			attr.bool('color-supported', false),
			attr.keyword('compression-supported', 'none', 'deflate', 'gzip'),
			attr.int('copies-default', 1),
			attr.range('copies-supported', { lower: 1, upper: 1 }),
			attr.mime('document-format-default', 'application/octet-stream'),
			attr.mime('document-format-supported', ...FORMATS),
			attr.enum('finishings-default', 3),
			attr.enum('finishings-supported', 3),
			attr.language('generated-natural-language-supported', 'en'),
			attr.keyword('identify-actions-default', 'display'),
			attr.keyword('identify-actions-supported', 'display'),
			attr.keyword('ipp-features-supported', 'ipp-everywhere'),
			attr.keyword('ipp-versions-supported', '1.1', '2.0'),
			attr.keyword(
				'job-creation-attributes-supported',
				'copies',
				'finishings',
				'ipp-attribute-fidelity',
				'job-name',
				'job-priority',
				'media',
				'media-col',
				'multiple-document-handling',
				'orientation-requested',
				'output-bin',
				'print-color-mode',
				'print-content-optimize',
				'print-quality',
				'print-rendering-intent',
				'print-scaling',
				'printer-resolution',
				'sides'
			),
			attr.keyword('job-hold-until-default', 'no-hold'),
			attr.keyword('job-hold-until-supported', 'no-hold'),
			attr.bool('job-ids-supported', true),
			attr.range('job-impressions-supported', { lower: 0, upper: 1000 }),
			attr.range('job-k-octets-supported', { lower: 0, upper: Math.ceil(this.o.maxBytes / 1024) }),
			attr.int('job-priority-default', 50),
			attr.int('job-priority-supported', 100),
			attr.keyword('job-sheets-default', 'none'),
			attr.keyword('job-sheets-supported', 'none'),
			attr.range('jpeg-k-octets-supported', { lower: 0, upper: Math.ceil(this.o.maxBytes / 1024) }),
			attr.range('jpeg-x-dimension-supported', { lower: 1, upper: 12000 }),
			attr.range('jpeg-y-dimension-supported', { lower: 1, upper: 12000 }),
			attr.int('media-bottom-margin-supported', MARGIN),
			attr.collection('media-col-database', ...ordered.map((m) => this.mediaCol(m))),
			attr.collection('media-col-default', this.mediaCol(def)),
			attr.collection('media-col-ready', ...ordered.map((m) => this.mediaCol(m))),
			attr.keyword(
				'media-col-supported',
				'media-bottom-margin',
				'media-left-margin',
				'media-right-margin',
				'media-size',
				'media-source',
				'media-top-margin',
				'media-type'
			),
			attr.keyword('media-default', def),
			attr.int('media-left-margin-supported', MARGIN),
			attr.keyword('media-ready', ...ordered),
			attr.int('media-right-margin-supported', MARGIN),
			attr.collection(
				'media-size-supported',
				...ordered.map((m) => {
					const s = mediaSize(m);
					return [attr.int('x-dimension', s.x), attr.int('y-dimension', s.y)];
				})
			),
			attr.keyword('media-source-supported', 'auto'),
			attr.keyword('media-supported', ...ordered),
			attr.int('media-top-margin-supported', MARGIN),
			attr.keyword('media-type-supported', 'stationery'),
			attr.keyword('multiple-document-handling-supported', 'separate-documents-uncollated-copies'),
			attr.bool('multiple-document-jobs-supported', false),
			attr.int('multiple-operation-time-out', 60),
			attr.keyword('multiple-operation-time-out-action', 'abort-job'),
			attr.language('natural-language-configured', 'en'),
			attr.int('number-up-default', 1),
			attr.int('number-up-supported', 1),
			attr.enum('operations-supported', ...SUPPORTED_OPS),
			attr.enum('orientation-requested-default', 3),
			attr.enum('orientation-requested-supported', 3, 4, 5, 6),
			attr.keyword('output-bin-default', 'face-down'),
			attr.keyword('output-bin-supported', 'face-down'),
			attr.keyword('overrides-supported', 'document-number', 'pages'),
			attr.bool('page-ranges-supported', false),
			attr.int('pages-per-minute', 20),
			attr.keyword('pdl-override-supported', 'attempted'),
			attr.bool('preferred-attributes-supported', false),
			attr.keyword('print-color-mode-default', 'monochrome'),
			attr.keyword('print-color-mode-supported', 'auto', 'monochrome'),
			attr.keyword('print-content-optimize-default', 'auto'),
			attr.keyword('print-content-optimize-supported', 'auto', 'text', 'graphic', 'photo', 'text-and-graphic'),
			attr.enum('print-quality-default', 4),
			attr.enum('print-quality-supported', 4),
			attr.keyword('print-rendering-intent-default', 'auto'),
			attr.keyword('print-rendering-intent-supported', 'auto'),
			attr.keyword('print-scaling-default', 'auto'),
			attr.keyword('print-scaling-supported', 'auto', 'auto-fit', 'fill', 'fit', 'none'),
			attr.date('printer-config-change-date-time', this.startedAt),
			attr.int('printer-config-change-time', 1),
			attr.date('printer-current-time', now),
			attr.text('printer-device-id', 'MFG:NeoPBX;MDL:Fax;CMD:PWGRaster,URF,JPEG;CLS:PRINTER;'),
			attr.unknown('printer-geo-location'),
			attr.keyword('printer-get-attributes-supported', 'document-format'),
			attr.uri('printer-icons', this.o.iconUri(48), this.o.iconUri(128), this.o.iconUri(512)),
			attr.text('printer-info', this.o.info),
			attr.bool('printer-is-accepting-jobs', true),
			attr.keyword('printer-kind', 'document'),
			attr.text('printer-location', ''),
			attr.text('printer-make-and-model', 'NeoPBX Fax'),
			attr.uri('printer-more-info', this.o.iconUri(0).replace(/icon-0\.png$/, '')),
			attr.name('printer-name', this.o.info),
			attr.text('printer-organization', ''),
			attr.text('printer-organizational-unit', ''),
			attr.resolution('printer-resolution-default', { x: RASTER_DPI, y: RASTER_DPI, units: 3 }),
			attr.resolution('printer-resolution-supported', { x: RASTER_DPI, y: RASTER_DPI, units: 3 }),
			attr.date('printer-state-change-date-time', this.stateChangedAt),
			attr.int('printer-state-change-time', this.upTime(this.stateChangedAt)),
			attr.enum('printer-state', this.printerState()),
			attr.text('printer-state-message', this.printerState() === 4 ? 'Receiving a document.' : 'Ready.'),
			attr.keyword('printer-state-reasons', 'none'),
			attr.octets(
				'printer-supply',
				Buffer.from('index=1;class=supplyThatIsConsumed;type=toner;unit=percent;maxcapacity=100;level=100;colorantname=black;')
			),
			attr.text('printer-supply-description', 'Black'),
			attr.uri('printer-supply-info-uri', this.o.iconUri(0).replace(/icon-0\.png$/, '')),
			attr.int('printer-up-time', this.upTime(now)),
			attr.uri('printer-uri-supported', ctx.printerUri),
			attr.text('printer-uuid', this.o.uuid),
			attr.resolution('pwg-raster-document-resolution-supported', { x: RASTER_DPI, y: RASTER_DPI, units: 3 }),
			attr.keyword('pwg-raster-document-sheet-back', 'normal'),
			attr.keyword('pwg-raster-document-type-supported', 'black_1', 'sgray_8', 'srgb_8'),
			attr.int('queued-job-count', queued),
			attr.uriScheme('reference-uri-schemes-supported', 'file'),
			attr.keyword('sides-default', 'one-sided'),
			attr.keyword('sides-supported', 'one-sided'),
			attr.keyword('uri-authentication-supported', uriAuth),
			attr.keyword('uri-security-supported', 'none'),
			attr.keyword('urf-supported', 'V1.4', 'CP1', 'W8', 'SRGB24', 'RS300', 'DM1', 'IS1', 'MT1', 'OB10', 'PQ4'),
			attr.keyword('which-jobs-supported', 'completed', 'not-completed', 'all')
		].map((a) => (a.name === 'printer-uuid' ? { ...a, tag: TAG.uri } : a));
	}

	private requested(req: IppMessage): Set<string> | null {
		const r = findAttr(req, TAG.operation, 'requested-attributes');
		if (!r) return null;
		return new Set(r.values.map((v) => String(v)));
	}

	private getPrinterAttributes(req: IppMessage, ctx: RequestContext): Buffer {
		const wanted = this.requested(req);
		const format = findAttr(req, TAG.operation, 'document-format');
		if (format && !FORMATS.includes(String(format.values[0])))
			return this.answer(req, STATUS.formatNotSupported, ['Not a document format the printer takes.']);
		let attrs = this.printerAttributes(ctx);
		if (wanted && !wanted.has('all')) {
			const groups = {
				'printer-description': (n: string) =>
					!n.endsWith('-default') && !n.endsWith('-supported') && !n.endsWith('-ready') && !n.endsWith('-database'),
				'job-template': (n: string) =>
					n.endsWith('-default') || n.endsWith('-supported') || n.endsWith('-ready') || n.endsWith('-database')
			};
			attrs = attrs.filter(
				(a) =>
					wanted.has(a.name) ||
					(wanted.has('printer-description') && groups['printer-description'](a.name)) ||
					(wanted.has('job-template') && groups['job-template'](a.name)) ||
					(wanted.has('media-col-database') && a.name === 'media-col-database')
			);
		} else if (wanted?.has('all') && !wanted.has('media-col-database'))
			attrs = attrs.filter((a) => a.name !== 'media-col-database');
		return this.answer(req, STATUS.ok, [], [{ tag: TAG.printer, attrs }]);
	}

	// ---- jobs

	private userOf(req: IppMessage, ctx: RequestContext): string {
		const u = textOf(findAttr(req, TAG.operation, 'requesting-user-name')?.values[0]);
		return u || ctx.user;
	}

	/** Checks the job template attributes: the unsupported ones are answered back; with fidelity the job is refused. */
	private checkTemplate(req: IppMessage): { unsupported: IppAttr[]; fidelity: boolean } {
		const unsupported: IppAttr[] = [];
		const job = req.groups.find((g) => g.tag === TAG.job);
		const fidelity = findAttr(req, TAG.operation, 'ipp-attribute-fidelity')?.values[0] === true;
		for (const a of job?.attrs ?? []) {
			if (JOB_DESCRIPTION.has(a.name)) continue;
			const check = JOB_TEMPLATE[a.name];
			if (!check || !check(a)) unsupported.push(a);
		}
		return { unsupported, fidelity };
	}

	private jobMedia(req: IppMessage): MediaName {
		const job = req.groups.find((g) => g.tag === TAG.job);
		const m = job?.attrs.find((a) => a.name === 'media');
		if (m && (MEDIA_NAMES as readonly string[]).includes(String(m.values[0]))) return m.values[0] as MediaName;
		const col = job?.attrs.find((a) => a.name === 'media-col');
		if (col) {
			const found = mediaFromCol(col.values[0] as IppAttr[]);
			if (found) return found;
		}
		return this.o.defaultMedia;
	}

	private createOrValidate(req: IppMessage, ctx: RequestContext, mode: 'validate' | 'print' | 'create'): Buffer {
		const { unsupported, fidelity } = this.checkTemplate(req);
		if (unsupported.length && fidelity)
			return this.answer(req, STATUS.attributesNotSupported, ['The printer cannot keep every attribute.'], [], unsupported);
		const formatAttr = findAttr(req, TAG.operation, 'document-format');
		const format = formatAttr ? String(formatAttr.values[0]) : 'application/octet-stream';
		if (mode !== 'create' && !FORMATS.includes(format))
			return this.answer(
				req,
				STATUS.formatNotSupported,
				['The printer takes PWG raster, Apple raster and JPEG.'],
				[],
				[attr.mime('document-format', format)]
			);
		const compression = String(findAttr(req, TAG.operation, 'compression')?.values[0] ?? 'none');
		if (mode !== 'create' && !['none', 'deflate', 'gzip'].includes(compression))
			return this.answer(req, STATUS.compressionNotSupported, [], [], [attr.keyword('compression', compression)]);
		const nameAttr =
			findAttr(req, TAG.operation, 'job-name') ?? req.groups.find((g) => g.tag === TAG.job)?.attrs.find((a) => a.name === 'job-name');
		const name = textOf(nameAttr?.values[0]).slice(0, MAX_JOB_NAME);
		if (mode === 'validate') {
			if (req.data.length) return this.answer(req, STATUS.badRequest, ['Validate-Job takes no document.']);
			return this.answer(req, unsupported.length ? STATUS.okIgnored : STATUS.ok, [], [], unsupported);
		}
		const orientationAttr = req.groups.find((g) => g.tag === TAG.job)?.attrs.find((a) => a.name === 'orientation-requested');
		const orientation = typeof orientationAttr?.values[0] === 'number' ? (orientationAttr.values[0] as number) : 3;
		const now = this.now();
		const job: Job = {
			id: this.nextId++,
			uuid: `urn:uuid:${crypto.randomUUID()}`,
			name: name || 'Untitled',
			user: this.userOf(req, ctx),
			state: JOB_STATE.pending,
			reasons: mode === 'create' ? ['job-incoming'] : ['none'],
			format: mode === 'create' ? 'application/octet-stream' : format,
			media: this.jobMedia(req),
			orientation: orientation >= 3 && orientation <= 6 ? orientation : 3,
			createdAt: now,
			processingAt: null,
			completedAt: null,
			bytes: 0,
			documents: 0,
			open: mode === 'create'
		};
		this.jobs.push(job);
		this.trim();
		if (mode === 'print') {
			const err = this.receive(job, req.data, format, compression);
			if (err) return this.answer(req, err.status, [err.message], [{ tag: TAG.job, attrs: this.jobAttrs(job, ctx, null) }]);
		}
		return this.answer(req, unsupported.length ? STATUS.okIgnored : STATUS.ok, [], [{ tag: TAG.job, attrs: this.jobAttrs(job, ctx, new Set(['job-id', 'job-uri', 'job-state', 'job-state-reasons', 'job-state-message'])) }], unsupported);
	}

	/** Takes a document: decompresses it under the limit, checks its format and hands it on. */
	private receive(job: Job, raw: Buffer, format: string, compression: string): { status: number; message: string } | null {
		job.state = JOB_STATE.processing;
		job.processingAt = this.now();
		this.stateChangedAt = job.processingAt;
		let data: Buffer;
		try {
			data =
				compression === 'gzip'
					? zlib.gunzipSync(raw, { maxOutputLength: this.o.maxBytes })
					: compression === 'deflate'
						? zlib.inflateRawSync(raw, { maxOutputLength: this.o.maxBytes })
						: raw;
		} catch (e) {
			this.finish(job, JOB_STATE.aborted, ['compression-error']);
			const tooLarge = e instanceof RangeError || /maxOutputLength|buffer|too large/i.test(String((e as Error).message));
			return tooLarge
				? { status: STATUS.tooLarge, message: 'The document is larger than a fax may be.' }
				: { status: STATUS.compressionError, message: 'The document does not decompress.' };
		}
		if (data.length > this.o.maxBytes) {
			this.finish(job, JOB_STATE.aborted, ['job-canceled-at-device']);
			return { status: STATUS.tooLarge, message: 'The document is larger than a fax may be.' };
		}
		const kind = sniffFormat(data, format);
		if (!kind) {
			this.finish(job, JOB_STATE.aborted, ['document-format-error']);
			return { status: STATUS.formatError, message: 'The document is not PWG raster, Apple raster or JPEG.' };
		}
		job.bytes = data.length;
		job.documents = 1;
		job.format = format === 'application/octet-stream' ? kind : format;
		this.finish(job, JOB_STATE.completed, ['job-completed-successfully']);
		this.o.onJob({
			id: job.id,
			name: job.name,
			user: job.user,
			format: kind,
			data,
			media: job.media,
			orientation: job.orientation,
			receivedAt: this.now()
		});
		return null;
	}

	private finish(job: Job, state: number, reasons: string[]): void {
		job.state = state;
		job.reasons = reasons;
		job.open = false;
		job.completedAt = this.now();
		if (!job.processingAt) job.processingAt = job.completedAt;
		this.stateChangedAt = job.completedAt;
		this.pending.delete(job.id);
	}

	private trim(): void {
		while (this.jobs.length > KEEP_JOBS) {
			const i = this.jobs.findIndex((j) => j.state >= JOB_STATE.canceled);
			if (i < 0) break;
			this.jobs.splice(i, 1);
		}
	}

	private findJob(req: IppMessage): Job | 'missing' | 'not-found' {
		const idAttr = findAttr(req, TAG.operation, 'job-id');
		const uriAttr = findAttr(req, TAG.operation, 'job-uri');
		let id: number | null = null;
		if (idAttr && typeof idAttr.values[0] === 'number') id = idAttr.values[0];
		else if (uriAttr) {
			const m = /\/(\d+)$/.exec(String(uriAttr.values[0]));
			if (m) id = Number(m[1]);
		}
		if (id === null) return 'missing';
		return this.jobs.find((j) => j.id === id) ?? 'not-found';
	}

	private sendDocument(req: IppMessage, ctx: RequestContext): Buffer {
		const job = this.findJob(req);
		if (job === 'missing') return this.answer(req, STATUS.badRequest, ['The request names no job.']);
		if (job === 'not-found') return this.answer(req, STATUS.notFound, ['No such job.']);
		if (job.user !== this.userOf(req, ctx)) return this.answer(req, STATUS.notAuthorized, ['Not your job.']);
		if (!job.open) {
			if (job.documents > 0) return this.answer(req, STATUS.multipleDocumentsNotSupported, ['One document a job.']);
			return this.answer(req, STATUS.notPossible, ['The job is over.']);
		}
		const lastAttr = findAttr(req, TAG.operation, 'last-document');
		if (!lastAttr || lastAttr.tag !== TAG.boolean) return this.answer(req, STATUS.badRequest, ['last-document is missing.']);
		const last = lastAttr.values[0] === true;
		const formatAttr = findAttr(req, TAG.operation, 'document-format');
		const format = formatAttr ? String(formatAttr.values[0]) : 'application/octet-stream';
		if (!FORMATS.includes(format))
			return this.answer(req, STATUS.formatNotSupported, [], [], [attr.mime('document-format', format)]);
		const compression = String(findAttr(req, TAG.operation, 'compression')?.values[0] ?? 'none');
		if (!['none', 'deflate', 'gzip'].includes(compression))
			return this.answer(req, STATUS.compressionNotSupported, [], [], [attr.keyword('compression', compression)]);
		if (!req.data.length && !last && job.documents === 0) {
			// Nothing yet: Close-Job or another Send-Document will finish it
			return this.answer(req, STATUS.ok, [], [{ tag: TAG.job, attrs: this.jobAttrs(job, ctx, null) }]);
		}
		if (!req.data.length && last) {
			this.finish(job, JOB_STATE.aborted, ['document-format-error']);
			return this.answer(req, STATUS.ok, [], [{ tag: TAG.job, attrs: this.jobAttrs(job, ctx, null) }]);
		}
		const err = this.receive(job, req.data, format, compression);
		if (err) return this.answer(req, err.status, [err.message], [{ tag: TAG.job, attrs: this.jobAttrs(job, ctx, null) }]);
		return this.answer(req, STATUS.ok, [], [{ tag: TAG.job, attrs: this.jobAttrs(job, ctx, null) }]);
	}

	private closeJob(req: IppMessage, ctx: RequestContext): Buffer {
		const job = this.findJob(req);
		if (job === 'missing') return this.answer(req, STATUS.badRequest, ['The request names no job.']);
		if (job === 'not-found') return this.answer(req, STATUS.notFound, ['No such job.']);
		if (job.user !== this.userOf(req, ctx)) return this.answer(req, STATUS.notAuthorized, ['Not your job.']);
		if (job.open) this.finish(job, job.documents ? JOB_STATE.completed : JOB_STATE.aborted, ['job-completed-with-errors']);
		return this.answer(req, STATUS.ok, [], [{ tag: TAG.job, attrs: this.jobAttrs(job, ctx, null) }]);
	}

	private cancelJob(req: IppMessage, ctx: RequestContext): Buffer {
		const job = this.findJob(req);
		if (job === 'missing') return this.answer(req, STATUS.badRequest, ['The request names no job.']);
		if (job === 'not-found') return this.answer(req, STATUS.notFound, ['No such job.']);
		if (job.user !== this.userOf(req, ctx)) return this.answer(req, STATUS.notAuthorized, ['Not your job.']);
		if (job.state >= JOB_STATE.canceled) return this.answer(req, STATUS.notPossible, ['The job is over.']);
		this.finish(job, JOB_STATE.canceled, ['job-canceled-by-user']);
		return this.answer(req, STATUS.ok);
	}

	private cancelMyJobs(req: IppMessage, ctx: RequestContext): Buffer {
		const user = this.userOf(req, ctx);
		const mine = this.jobs.filter((j) => j.user === user && j.state < JOB_STATE.canceled);
		for (const j of mine) this.finish(j, JOB_STATE.canceled, ['job-canceled-by-user']);
		return this.answer(req, STATUS.ok, [], mine.map((j) => ({ tag: TAG.job, attrs: [attr.int('job-id', j.id), attr.uri('job-uri', `${ctx.printerUri}/${j.id}`)] })));
	}

	private jobAttrs(job: Job, ctx: RequestContext, only: Set<string> | null): IppAttr[] {
		const at = (d: Date | null): IppAttr[] => (d ? [] : []);
		void at;
		const date = (name: string, d: Date | null): IppAttr => (d ? attr.date(name, d) : attr.noValue(name));
		const time = (name: string, d: Date | null): IppAttr => (d ? attr.int(name, this.upTime(d)) : attr.noValue(name));
		const stateMessage: Record<number, string> = {
			3: 'Waiting for the document.',
			5: 'Receiving the document.',
			7: 'Cancelled.',
			8: 'Not received.',
			9: 'Handed to the fax window.'
		};
		const all: IppAttr[] = [
			attr.int('copies', 1),
			date('date-time-at-completed', job.completedAt),
			attr.date('date-time-at-creation', job.createdAt),
			date('date-time-at-processing', job.processingAt),
			attr.mime('document-format', job.format),
			attr.enum('finishings', 3),
			attr.keyword('job-hold-until', 'no-hold'),
			attr.int('job-id', job.id),
			attr.int('job-impressions', 0),
			attr.int('job-impressions-completed', 0),
			attr.int('job-k-octets', Math.ceil(job.bytes / 1024)),
			attr.int('job-k-octets-processed', job.state === JOB_STATE.completed ? Math.ceil(job.bytes / 1024) : 0),
			attr.name('job-name', job.name),
			attr.name('job-originating-user-name', job.user),
			attr.int('job-printer-up-time', this.upTime()),
			attr.uri('job-printer-uri', ctx.printerUri),
			attr.int('job-priority', 50),
			attr.keyword('job-sheets', 'none'),
			attr.enum('job-state', job.state),
			attr.text('job-state-message', stateMessage[job.state] ?? ''),
			attr.keyword('job-state-reasons', ...job.reasons),
			attr.uri('job-uri', `${ctx.printerUri}/${job.id}`),
			attr.uri('job-uuid', job.uuid),
			attr.keyword('media', job.media),
			attr.int('number-of-documents', job.documents),
			attr.int('number-of-intervening-jobs', 0),
			attr.int('number-up', 1),
			attr.enum('orientation-requested', job.orientation),
			attr.enum('print-quality', 4),
			attr.resolution('printer-resolution', { x: RASTER_DPI, y: RASTER_DPI, units: 3 }),
			attr.keyword('sides', 'one-sided'),
			time('time-at-completed', job.completedAt),
			attr.int('time-at-creation', this.upTime(job.createdAt)),
			time('time-at-processing', job.processingAt)
		];
		return only ? all.filter((a) => only.has(a.name)) : all;
	}

	private requestedJobAttrs(req: IppMessage, fallback: string[] | null): Set<string> | null {
		const wanted = this.requested(req);
		if (!wanted) return fallback ? new Set(fallback) : null;
		if (wanted.has('all') || wanted.has('job-description') || wanted.has('job-template')) return null;
		return wanted;
	}

	private getJobAttributes(req: IppMessage, ctx: RequestContext): Buffer {
		const job = this.findJob(req);
		if (job === 'missing') return this.answer(req, STATUS.badRequest, ['The request names no job.']);
		if (job === 'not-found') return this.answer(req, STATUS.notFound, ['No such job.']);
		return this.answer(req, STATUS.ok, [], [{ tag: TAG.job, attrs: this.jobAttrs(job, ctx, this.requestedJobAttrs(req, null)) }]);
	}

	private getJobs(req: IppMessage, ctx: RequestContext): Buffer {
		const which = String(findAttr(req, TAG.operation, 'which-jobs')?.values[0] ?? 'not-completed');
		if (!['completed', 'not-completed', 'all'].includes(which))
			return this.answer(req, STATUS.attributesNotSupported, [], [], [attr.keyword('which-jobs', which)]);
		const limitAttr = findAttr(req, TAG.operation, 'limit');
		const limit = typeof limitAttr?.values[0] === 'number' && limitAttr.values[0] > 0 ? limitAttr.values[0] : Infinity;
		const myJobs = findAttr(req, TAG.operation, 'my-jobs')?.values[0] === true;
		const user = this.userOf(req, ctx);
		const ids = findAttr(req, TAG.operation, 'job-ids');
		let list = [...this.jobs].reverse();
		if (ids) list = list.filter((j) => ids.values.includes(j.id));
		else if (which === 'completed') list = list.filter((j) => j.state >= JOB_STATE.canceled);
		else if (which === 'not-completed') list = list.filter((j) => j.state < JOB_STATE.canceled);
		if (myJobs) list = list.filter((j) => j.user === user);
		list = list.slice(0, limit);
		const only = this.requestedJobAttrs(req, ['job-id', 'job-uri']);
		const groups: IppGroup[] = list.map((j) => ({ tag: TAG.job, attrs: this.jobAttrs(j, ctx, only) }));
		return this.answer(req, STATUS.ok, [], groups);
	}

	/** Jobs still open: the server ends the ones the multiple-operation-time-out has passed. */
	expireOpenJobs(): void {
		const cutoff = this.now().getTime() - 60_000;
		for (const j of this.jobs) if (j.open && j.createdAt.getTime() < cutoff) this.finish(j, JOB_STATE.aborted, ['aborted-by-system']);
	}

	/** Counts of jobs, for the tests and the diagnostics. */
	jobCount(): number {
		return this.jobs.length;
	}
}

export type { IppValue };
