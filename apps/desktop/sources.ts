/**
 * The app's texts: keys desktop.*, apps.* and fax.error.* of the server's 26 language
 * files, overlaid with desktop-specific strings from apps/desktop/locales/*.json.
 */

import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const langDir = path.resolve(here, '../../neopbx-server/console/static/files/lang');
const localLangDir = path.resolve(here, 'locales');

type Tree = { [k: string]: string | Tree };

export function strings(): Record<string, Record<string, string>> {
	const table: Record<string, Record<string, string>> = {};
	for (const f of fs.readdirSync(langDir).filter((x) => x.endsWith('.json'))) {
		const code = f.slice(0, -5);
		const tree = JSON.parse(fs.readFileSync(path.join(langDir, f), 'utf8')) as Tree;
		const out: Record<string, string> = {};
		const walk = (node: Tree, at: string) => {
			for (const [k, v] of Object.entries(node)) {
				const key = `${at}.${k}`;
				if (typeof v === 'string') out[key] = v;
				else walk(v, key);
			}
		};
		for (const p of ['desktop', 'apps']) if (tree[p] && typeof tree[p] === 'object') walk(tree[p] as Tree, p);
		// The reasons a fax failed, for the fax printer's notifications
		const fax = tree.fax;
		if (fax && typeof fax === 'object' && typeof (fax as Tree).error === 'object') walk((fax as Tree).error as Tree, 'fax.error');
		const overlayPath = path.join(localLangDir, f);
		if (fs.existsSync(overlayPath)) {
			const extra = JSON.parse(fs.readFileSync(overlayPath, 'utf8')) as Record<string, string>;
			for (const [k, v] of Object.entries(extra)) {
				if (typeof v === 'string') out[k] = v;
			}
		}
		table[code] = out;
	}
	return table;
}
