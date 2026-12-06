/** The app's texts from the server's language files: keys desktop.* and apps.*, by language, then by key. */

import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const langDir = path.resolve(
	path.dirname(fileURLToPath(import.meta.url)),
	'../../neopbx-server/console/static/files/lang'
);

type Tree = { [k: string]: string | Tree };

export function strings(): Record<string, Record<string, string>> {
	const table: Record<string, Record<string, string>> = {};
	for (const f of fs.readdirSync(langDir).filter((x) => x.endsWith('.json'))) {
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
		table[f.slice(0, -5)] = out;
	}
	return table;
}
