/**
 * The binary encoding of IPP messages (RFC 8010): a version, an operation
 * or status code, a request id, groups of attributes and the document data
 * after them. The printer of print to fax (docs/desktop-fax.md) reads every
 * request with this, so the reader treats its input as hostile: every
 * length is checked against the message, and the number of attributes,
 * values and nested collections is capped.
 */

export const TAG = {
	operation: 0x01,
	job: 0x02,
	end: 0x03,
	printer: 0x04,
	unsupported: 0x05,
	document: 0x09,
	// out of band
	unsupportedValue: 0x10,
	unknown: 0x12,
	noValue: 0x13,
	// values
	integer: 0x21,
	boolean: 0x22,
	enum: 0x23,
	octetString: 0x30,
	dateTime: 0x31,
	resolution: 0x32,
	rangeOfInteger: 0x33,
	begCollection: 0x34,
	textWithLanguage: 0x35,
	nameWithLanguage: 0x36,
	endCollection: 0x37,
	text: 0x41,
	name: 0x42,
	keyword: 0x44,
	uri: 0x45,
	uriScheme: 0x46,
	charset: 0x47,
	naturalLanguage: 0x48,
	mimeMediaType: 0x49,
	memberAttrName: 0x4a
} as const;

export interface Resolution {
	x: number;
	y: number;
	/** 3 dots per inch, 4 dots per centimetre */
	units: number;
}

export interface Range {
	lower: number;
	upper: number;
}

/** A value with a language, as textWithLanguage and nameWithLanguage carry it. */
export interface WithLanguage {
	language: string;
	text: string;
}

export type IppValue = number | boolean | string | Buffer | Date | Resolution | Range | WithLanguage | IppAttr[] | null;

/** An attribute: its value tag, its name and one or more values. A collection's values are lists of member attributes. */
export interface IppAttr {
	tag: number;
	name: string;
	values: IppValue[];
}

export interface IppGroup {
	tag: number;
	attrs: IppAttr[];
}

export interface IppMessage {
	major: number;
	minor: number;
	/** The operation of a request, the status of a response */
	code: number;
	requestId: number;
	groups: IppGroup[];
	data: Buffer;
}

export class IppParseError extends Error {}

/** The limits of a message: far over what a print request needs. */
export const PARSE_LIMITS = { attributes: 4096, values: 16384, depth: 8 };

const isDelimiter = (t: number) => t <= 0x0f;
const STRING_TAGS = new Set<number>([
	TAG.text,
	TAG.name,
	TAG.keyword,
	TAG.uri,
	TAG.uriScheme,
	TAG.charset,
	TAG.naturalLanguage,
	TAG.mimeMediaType,
	TAG.memberAttrName
]);

class Reader {
	pos = 0;
	attrs = 0;
	values = 0;
	readonly buf: Buffer;
	constructor(buf: Buffer) {
		this.buf = buf;
	}

	need(n: number): void {
		if (this.pos + n > this.buf.length) throw new IppParseError('the message ends early');
	}
	u8(): number {
		this.need(1);
		return this.buf[this.pos++]!;
	}
	u16(): number {
		this.need(2);
		const v = this.buf.readUInt16BE(this.pos);
		this.pos += 2;
		return v;
	}
	bytes(n: number): Buffer {
		this.need(n);
		const v = this.buf.subarray(this.pos, this.pos + n);
		this.pos += n;
		return v;
	}
	peek(): number {
		this.need(1);
		return this.buf[this.pos]!;
	}
}

function decodeValue(tag: number, raw: Buffer): IppValue {
	switch (tag) {
		case TAG.integer:
		case TAG.enum:
			if (raw.length !== 4) throw new IppParseError('an integer of the wrong size');
			return raw.readInt32BE(0);
		case TAG.boolean:
			if (raw.length !== 1) throw new IppParseError('a boolean of the wrong size');
			return raw[0] !== 0;
		case TAG.dateTime: {
			if (raw.length !== 11) throw new IppParseError('a date of the wrong size');
			const sign = raw[8] === 0x2d ? -1 : 1;
			const offsetMin = sign * (raw[9]! * 60 + raw[10]!);
			const utc = Date.UTC(raw.readUInt16BE(0), raw[2]! - 1, raw[3], raw[4], raw[5], raw[6], raw[7]! * 100);
			return new Date(utc - offsetMin * 60_000);
		}
		case TAG.resolution:
			if (raw.length !== 9) throw new IppParseError('a resolution of the wrong size');
			return { x: raw.readInt32BE(0), y: raw.readInt32BE(4), units: raw[8]! };
		case TAG.rangeOfInteger:
			if (raw.length !== 8) throw new IppParseError('a range of the wrong size');
			return { lower: raw.readInt32BE(0), upper: raw.readInt32BE(4) };
		case TAG.textWithLanguage:
		case TAG.nameWithLanguage: {
			if (raw.length < 4) throw new IppParseError('a value with language of the wrong size');
			const ln = raw.readUInt16BE(0);
			if (2 + ln + 2 > raw.length) throw new IppParseError('a value with language of the wrong size');
			const tl = raw.readUInt16BE(2 + ln);
			if (2 + ln + 2 + tl !== raw.length) throw new IppParseError('a value with language of the wrong size');
			return {
				language: raw.subarray(2, 2 + ln).toString('utf8'),
				text: raw.subarray(4 + ln).toString('utf8')
			};
		}
		case TAG.unsupportedValue:
		case TAG.unknown:
		case TAG.noValue:
			return null;
		default:
			if (STRING_TAGS.has(tag)) return raw.toString('utf8');
			return Buffer.from(raw);
	}
}

function readCollection(r: Reader, depth: number): IppAttr[] {
	if (depth > PARSE_LIMITS.depth) throw new IppParseError('collections nested too deep');
	const members: IppAttr[] = [];
	let current: IppAttr | null = null;
	for (;;) {
		const tag = r.u8();
		if (isDelimiter(tag)) throw new IppParseError('a collection without its end');
		const nameLen = r.u16();
		if (nameLen !== 0) throw new IppParseError('a named attribute inside a collection');
		const valueLen = r.u16();
		const raw = r.bytes(valueLen);
		if (tag === TAG.endCollection) {
			if (valueLen !== 0) throw new IppParseError('an end of collection with a value');
			return members;
		}
		if (tag === TAG.memberAttrName) {
			if (!valueLen) throw new IppParseError('a member without a name');
			current = { tag: 0, name: raw.toString('utf8'), values: [] };
			members.push(current);
			if (++r.attrs > PARSE_LIMITS.attributes) throw new IppParseError('too many attributes');
			continue;
		}
		if (!current) throw new IppParseError('a member value without a name');
		if (++r.values > PARSE_LIMITS.values) throw new IppParseError('too many values');
		if (current.tag === 0) current.tag = tag;
		if (tag === TAG.begCollection) current.values.push(readCollection(r, depth + 1));
		else current.values.push(decodeValue(tag, raw));
	}
}

/** Reads a whole message; everything after the end tag is the document data. */
export function decodeMessage(buf: Buffer): IppMessage {
	const r = new Reader(buf);
	const major = r.u8();
	const minor = r.u8();
	const code = r.u16();
	r.need(4);
	const requestId = buf.readInt32BE(r.pos);
	r.pos += 4;
	const groups: IppGroup[] = [];
	let group: IppGroup | null = null;
	let last: IppAttr | null = null;
	for (;;) {
		const tag = r.u8();
		if (tag === TAG.end) break;
		if (isDelimiter(tag)) {
			if (tag === 0x00) throw new IppParseError('a reserved delimiter');
			group = { tag, attrs: [] };
			groups.push(group);
			last = null;
			continue;
		}
		if (!group) throw new IppParseError('an attribute outside a group');
		const nameLen = r.u16();
		const name = r.bytes(nameLen).toString('utf8');
		const valueLen = r.u16();
		const raw = r.bytes(valueLen);
		if (++r.values > PARSE_LIMITS.values) throw new IppParseError('too many values');
		let value: IppValue;
		if (tag === TAG.begCollection) {
			if (valueLen !== 0) throw new IppParseError('a collection with a value');
			value = readCollection(r, 1);
		} else if (tag === TAG.endCollection || tag === TAG.memberAttrName) {
			throw new IppParseError('a collection member outside a collection');
		} else value = decodeValue(tag, raw);
		if (nameLen === 0) {
			if (!last) throw new IppParseError('an additional value without an attribute');
			last.values.push(value);
			continue;
		}
		if (++r.attrs > PARSE_LIMITS.attributes) throw new IppParseError('too many attributes');
		last = { tag, name, values: [value] };
		group.attrs.push(last);
	}
	return { major, minor, code, requestId, groups, data: buf.subarray(r.pos) };
}

function encodeValue(tag: number, v: IppValue): Buffer {
	switch (tag) {
		case TAG.integer:
		case TAG.enum: {
			const b = Buffer.alloc(4);
			b.writeInt32BE(Number(v) | 0, 0);
			return b;
		}
		case TAG.boolean:
			return Buffer.from([v ? 1 : 0]);
		case TAG.dateTime: {
			const d = v as Date;
			const b = Buffer.alloc(11);
			b.writeUInt16BE(d.getUTCFullYear(), 0);
			b[2] = d.getUTCMonth() + 1;
			b[3] = d.getUTCDate();
			b[4] = d.getUTCHours();
			b[5] = d.getUTCMinutes();
			b[6] = d.getUTCSeconds();
			b[7] = Math.floor(d.getUTCMilliseconds() / 100);
			b[8] = 0x2b;
			return b;
		}
		case TAG.resolution: {
			const r = v as Resolution;
			const b = Buffer.alloc(9);
			b.writeInt32BE(r.x, 0);
			b.writeInt32BE(r.y, 4);
			b[8] = r.units;
			return b;
		}
		case TAG.rangeOfInteger: {
			const r = v as Range;
			const b = Buffer.alloc(8);
			b.writeInt32BE(r.lower, 0);
			b.writeInt32BE(r.upper, 4);
			return b;
		}
		case TAG.textWithLanguage:
		case TAG.nameWithLanguage: {
			const w = v as WithLanguage;
			const l = Buffer.from(w.language, 'utf8');
			const t = Buffer.from(w.text, 'utf8');
			const b = Buffer.alloc(4 + l.length + t.length);
			b.writeUInt16BE(l.length, 0);
			l.copy(b, 2);
			b.writeUInt16BE(t.length, 2 + l.length);
			t.copy(b, 4 + l.length);
			return b;
		}
		case TAG.unsupportedValue:
		case TAG.unknown:
		case TAG.noValue:
			return Buffer.alloc(0);
		default:
			if (Buffer.isBuffer(v)) return v;
			return Buffer.from(String(v), 'utf8');
	}
}

function pushItem(out: Buffer[], tag: number, name: string, value: Buffer): void {
	const n = Buffer.from(name, 'utf8');
	const head = Buffer.alloc(3);
	head[0] = tag;
	head.writeUInt16BE(n.length, 1);
	const len = Buffer.alloc(2);
	len.writeUInt16BE(value.length, 0);
	out.push(head, n, len, value);
}

function pushAttr(out: Buffer[], a: IppAttr): void {
	a.values.forEach((v, i) => {
		const name = i === 0 ? a.name : '';
		if (a.tag === TAG.begCollection) {
			pushItem(out, TAG.begCollection, name, Buffer.alloc(0));
			for (const m of v as IppAttr[]) {
				pushItem(out, TAG.memberAttrName, '', Buffer.from(m.name, 'utf8'));
				for (const mv of m.values) {
					if (m.tag === TAG.begCollection) pushAttr(out, { tag: m.tag, name: '', values: [mv] });
					else pushItem(out, m.tag, '', encodeValue(m.tag, mv));
				}
			}
			pushItem(out, TAG.endCollection, '', Buffer.alloc(0));
		} else pushItem(out, a.tag, name, encodeValue(a.tag, v));
	});
}

/** Writes a message: the groups in order and the data after the end tag. */
export function encodeMessage(m: IppMessage): Buffer {
	const head = Buffer.alloc(8);
	head[0] = m.major;
	head[1] = m.minor;
	head.writeUInt16BE(m.code, 2);
	head.writeInt32BE(m.requestId, 4);
	const out: Buffer[] = [head];
	for (const g of m.groups) {
		out.push(Buffer.from([g.tag]));
		for (const a of g.attrs) pushAttr(out, a);
	}
	out.push(Buffer.from([TAG.end]));
	if (m.data.length) out.push(m.data);
	return Buffer.concat(out);
}

/** The first attribute of a name in a group of a tag. */
export function findAttr(m: IppMessage, groupTag: number, name: string): IppAttr | undefined {
	for (const g of m.groups) {
		if (g.tag !== groupTag) continue;
		const a = g.attrs.find((x) => x.name === name);
		if (a) return a;
	}
	return undefined;
}

/** Builders for attributes, so answers read like the specification's tables. */
export const attr = {
	int: (name: string, ...v: number[]): IppAttr => ({ tag: TAG.integer, name, values: v }),
	enum: (name: string, ...v: number[]): IppAttr => ({ tag: TAG.enum, name, values: v }),
	bool: (name: string, v: boolean): IppAttr => ({ tag: TAG.boolean, name, values: [v] }),
	keyword: (name: string, ...v: string[]): IppAttr => ({ tag: TAG.keyword, name, values: v }),
	text: (name: string, ...v: string[]): IppAttr => ({ tag: TAG.text, name, values: v }),
	name: (name: string, ...v: string[]): IppAttr => ({ tag: TAG.name, name, values: v }),
	uri: (name: string, ...v: string[]): IppAttr => ({ tag: TAG.uri, name, values: v }),
	uriScheme: (name: string, ...v: string[]): IppAttr => ({ tag: TAG.uriScheme, name, values: v }),
	charset: (name: string, ...v: string[]): IppAttr => ({ tag: TAG.charset, name, values: v }),
	language: (name: string, ...v: string[]): IppAttr => ({ tag: TAG.naturalLanguage, name, values: v }),
	mime: (name: string, ...v: string[]): IppAttr => ({ tag: TAG.mimeMediaType, name, values: v }),
	octets: (name: string, ...v: Buffer[]): IppAttr => ({ tag: TAG.octetString, name, values: v }),
	date: (name: string, v: Date): IppAttr => ({ tag: TAG.dateTime, name, values: [v] }),
	resolution: (name: string, ...v: Resolution[]): IppAttr => ({ tag: TAG.resolution, name, values: v }),
	range: (name: string, ...v: Range[]): IppAttr => ({ tag: TAG.rangeOfInteger, name, values: v }),
	collection: (name: string, ...v: IppAttr[][]): IppAttr => ({ tag: TAG.begCollection, name, values: v }),
	noValue: (name: string): IppAttr => ({ tag: TAG.noValue, name, values: [null] }),
	unknown: (name: string): IppAttr => ({ tag: TAG.unknown, name, values: [null] })
};

/** The string of a value that should be text, keyword, name or uri; "" otherwise. */
export function textOf(v: IppValue | undefined): string {
	if (typeof v === 'string') return v;
	if (v && typeof v === 'object' && 'text' in v && 'language' in v) return v.text;
	return '';
}
