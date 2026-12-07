/**
 * Builds the app's code into dist/: the main process, the two preloads
 * and the app's own pages, with the texts of every language (keys
 * desktop.* and apps.* of the server's language files) built in. The
 * version is the repository's VERSION; electron-builder then packages
 * dist/ (electron-builder.yml).
 *
 *   node build.ts
 */

import { build, type Plugin } from 'esbuild';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { strings } from './sources.ts';

const here = path.dirname(fileURLToPath(import.meta.url));
const dist = path.join(here, 'dist');

const virtual: Plugin = {
	name: 'neopbx-strings',
	setup(b) {
		b.onResolve({ filter: /^neopbx:strings$/ }, (a) => ({ path: a.path, namespace: 'neopbx' }));
		b.onLoad({ filter: /.*/, namespace: 'neopbx' }, () => ({
			contents: JSON.stringify(strings()),
			loader: 'json'
		}));
	}
};

fs.rmSync(dist, { recursive: true, force: true });
fs.mkdirSync(path.join(dist, 'pages'), { recursive: true });
const common = {
	bundle: true,
	legalComments: 'none' as const,
	logLevel: 'warning' as const,
	plugins: [virtual]
};
await Promise.all([
	build({
		...common,
		entryPoints: ['main', 'preload', 'pages-preload'].map((n) => path.join(here, 'src', `${n}.ts`)),
		outdir: dist,
		platform: 'node',
		format: 'cjs',
		target: 'node22',
		external: ['electron'],
		outExtension: { '.js': '.cjs' }
	}),
	build({
		...common,
		entryPoints: ['setup', 'incoming'].map((n) => path.join(here, 'src/pages', `${n}.ts`)),
		outdir: path.join(dist, 'pages'),
		platform: 'browser',
		format: 'iife',
		target: 'chrome140'
	})
]);
for (const f of fs.readdirSync(path.join(here, 'src/pages')).filter((x) => /\.(html|css|png)$/.test(x)))
	fs.copyFileSync(path.join(here, 'src/pages', f), path.join(dist, 'pages', f));
// electron-builder reads the version from package.json: write the repository's
const version = fs.readFileSync(path.join(here, '../../VERSION'), 'utf8').trim();
fs.writeFileSync(path.join(dist, 'version.json'), JSON.stringify({ version }) + '\n');
console.log(`built dist (version ${version})`);
