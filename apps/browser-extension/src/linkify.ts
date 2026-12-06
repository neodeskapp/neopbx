/**
 * Turns the phone numbers in the text of a part of a page into links
 * (detect.ts). Text inside links, controls, code and editable areas stays
 * as it is; a page gets at most MAX_LINKS links, so a huge page stays fast.
 */

import { findNumbers, type Plan } from './detect.ts';
import type { T } from './strings.ts';

export const MARK = 'data-neopbx-number';
export const LINK_CLASS = 'neopbx-click-to-call';
/** Elements whose text never gets links */
export const SKIP =
	'a,button,input,textarea,select,option,label,script,style,noscript,template,code,pre,kbd,samp,var,svg,math,time,[contenteditable=""],[contenteditable="true"],[role="textbox"],[aria-hidden="true"]';
export const MAX_LINKS = 500;

export class Linkifier {
	made = 0;

	constructor(
		private readonly doc: Document,
		private readonly home: Plan,
		private readonly plans: readonly Plan[],
		private readonly t: T,
		private readonly max = MAX_LINKS
	) {}

	text(node: Text): void {
		const text = node.data;
		if (this.made >= this.max || text.length < 6 || !/\d/.test(text)) return;
		const parent = node.parentElement;
		if (!parent || parent.closest(SKIP) || parent.isContentEditable) return;
		const found = findNumbers(text, this.home, this.plans);
		if (!found.length) return;
		const frag = this.doc.createDocumentFragment();
		let at = 0;
		for (const f of found) {
			if (this.made >= this.max) break;
			frag.append(text.slice(at, f.start));
			const a = this.doc.createElement('a');
			a.href = `tel:${f.dial}`;
			a.className = LINK_CLASS;
			a.setAttribute(MARK, f.dial);
			a.title = this.t('extension.link_title', { number: f.text });
			a.textContent = f.text;
			frag.append(a);
			at = f.end;
			this.made++;
		}
		frag.append(text.slice(at));
		node.replaceWith(frag);
	}

	scan(root: Node): void {
		if (this.made >= this.max) return;
		const walker = this.doc.createTreeWalker(root, 4 /* NodeFilter.SHOW_TEXT */);
		const nodes: Text[] = [];
		for (let n = walker.nextNode(); n; n = walker.nextNode()) nodes.push(n as Text);
		for (const n of nodes) this.text(n);
	}
}
