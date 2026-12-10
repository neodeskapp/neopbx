/**
 * The story shows every flow truthfully, also the shapes a map allows and
 * a story does not draw as such: loops, a step reached from many places, a
 * way into the middle of another branch, steps no call reaches, ways that
 * lead nowhere or to a step that does not exist. Over many random flows:
 * every step is written exactly once, and every way of every step is a row
 * that leads where the document says.
 */
import * as v from 'valibot';
import { expect, test } from 'vitest';
import catalogueJSON from '../../fixtures/callflows/components.json';
import { Catalogue, type Edge, type FlowDocument, type FlowNode } from '../../../src/lib/api/callflows.ts';
import { portsOf, targetOf } from '../../../src/lib/callflows/model.ts';
import {
	copySteps,
	pasteSteps,
	removeStep,
	storyRows,
	wayGroups,
	wayInto,
	waysLeftOpen
} from '../../../src/lib/callflows/story.ts';

const cat = v.parse(Catalogue, catalogueJSON);

/** A small generator with a seed, so a failure names a flow that can be made again */
function random(seed: number): () => number {
	let s = seed >>> 0;
	return () => {
		s = (s * 1664525 + 1013904223) >>> 0;
		return s / 2 ** 32;
	};
}

const SHAPES: { type: string; config: FlowNode['config'] }[] = [
	{ type: 'play', config: { prompts: [] } },
	{ type: 'menu', config: { prompts: [], options: ['1', '2', '3'] } },
	{
		type: 'condition',
		config: {
			branches: [
				{ id: 'a', label: '', when: 'true' },
				{ id: 'b', label: '', when: 'true' }
			]
		}
	},
	{ type: 'office_hours', config: { schedule_id: '1' } },
	{ type: 'disconnect', config: { prompts: [] } }
];

function flow(seed: number): FlowDocument {
	const next = random(seed);
	const count = 2 + Math.floor(next() * 12);
	const nodes: FlowNode[] = [{ id: 'start', type: 'start', label: '', x: 0, y: 0, config: {} }];
	for (let i = 1; i < count; i++) {
		const shape = SHAPES[Math.floor(next() * SHAPES.length)]!;
		nodes.push({
			id: `n${i}`,
			type: shape.type,
			label: '',
			x: 0,
			y: 0,
			config: structuredClone(shape.config)
		});
	}
	const edges: Edge[] = [];
	for (const n of nodes)
		for (const port of portsOf(n, cat)) {
			const r = next();
			if (r < 0.1) continue; // leads nowhere
			const to = r < 0.13 ? 'gone' : (nodes[1 + Math.floor(next() * (count - 1))]?.id ?? 'start');
			edges.push({ from: n.id, port, to });
		}
	return {
		format: 'neopbx.call_flow',
		version: 1,
		time_zone: '',
		language: '',
		variables: [],
		nodes,
		edges,
		limits: { max_steps: 0, max_seconds: 0, max_requests: 0, max_mails: 0, max_calls: 0 },
		fallback: null
	};
}

test('every step is written once and every way leads where the document says, in 2000 random flows', () => {
	for (let seed = 1; seed <= 2000; seed++) {
		const doc = flow(seed);
		const rows = storyRows(doc, cat);
		const ids = new Set(doc.nodes.map((n) => n.id));
		for (const n of doc.nodes) {
			const written = rows.filter((r) => r.kind === 'step' && r.node.id === n.id);
			expect(written.length, `flow ${seed}: step ${n.id} is written ${written.length} times`).toBe(1);
			for (const g of wayGroups(doc, n, cat)) {
				const port = g.ports[0]!;
				const want = targetOf(doc, n.id, port);
				const shown = rows.filter(
					(r) => r.kind !== 'branch' && r.kind !== 'unreached' && r.via?.from === n.id && r.via.port === port
				);
				expect(shown.length, `flow ${seed}: way ${n.id}.${port} is shown ${shown.length} times`).toBe(1);
				const r = shown[0]!;
				const leads = r.kind === 'step' ? r.node.id : r.kind === 'jump' ? r.to : '';
				expect(leads, `flow ${seed}: way ${n.id}.${port}`).toBe(ids.has(want) ? want : '');
				for (const p of g.ports)
					expect(targetOf(doc, n.id, p), `flow ${seed}: ${n.id}.${p} joins ${port}`).toBe(want);
			}
		}
	}
});

/** A document with its nodes, edges and variables in one order, to compare two */
function normal(doc: FlowDocument) {
	const by =
		<T>(f: (x: T) => string) =>
		(a: T, b: T) =>
			f(a) < f(b) ? -1 : f(a) > f(b) ? 1 : 0;
	return {
		...doc,
		nodes: [...doc.nodes].sort(by((n) => n.id)),
		edges: [...doc.edges].sort(by((e) => `${e.from}|${e.port}|${e.to}`)),
		variables: [...doc.variables].sort(by((v) => v.name))
	};
}

test('a cut pasted where it came from gives the flow back, in 2000 random flows', () => {
	for (let seed = 1; seed <= 2000; seed++) {
		const doc = flow(seed);
		const rows = storyRows(doc, cat);
		for (const n of doc.nodes) {
			if (n.type === 'start') continue;
			const via = wayInto(rows, n.id);
			if (!via) continue;
			const frag = copySteps(doc, cat, n.id, via, 'f1');
			expect(frag, `flow ${seed}: ${n.id}`).not.toBeNull();
			const cut = removeStep(doc, cat, n.id, true);
			const back = pasteSteps(cut, cat, via, frag!, 'f1').doc;
			expect(normal(back), `flow ${seed}: cut and paste ${n.id}`).toEqual(normal(doc));
		}
	}
}, 60_000);

test('a removed step leaves open exactly the ways it names, and changes no other way, in 2000 random flows', () => {
	for (let seed = 1; seed <= 2000; seed++) {
		const doc = flow(seed);
		const rows = storyRows(doc, cat);
		for (const n of doc.nodes) {
			if (n.type === 'start') continue;
			for (const rest of [false, true]) {
				const via = wayInto(rows, n.id);
				const open = waysLeftOpen(doc, cat, n.id, rest, via);
				const after = removeStep(doc, cat, n.id, rest);
				const kept = new Set(after.nodes.map((x) => x.id));
				for (const e of doc.edges) {
					if (!kept.has(e.from)) continue;
					const now = targetOf(after, e.from, e.port);
					if (kept.has(e.to) || !doc.nodes.some((x) => x.id === e.to)) {
						expect(now, `flow ${seed}: ${e.from}.${e.port} changed`).toBe(e.to);
					} else if (now === '') {
						const named = open.some((w) => w.from === e.from && w.port === e.port);
						const isVia = via && via.from === e.from && via.port === e.port;
						expect(named || isVia, `flow ${seed}: ${e.from}.${e.port} left open without saying`).toBe(true);
					}
				}
			}
		}
	}
}, 60_000);
