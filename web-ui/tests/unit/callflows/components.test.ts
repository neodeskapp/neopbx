/**
 * The canvas, the outline and the properties panel with the real English
 * strings and the order line recorded from a seeded server: nodes named
 * for screen readers, the keyboard's way between them, moving a node,
 * delete and open by key, connecting in the panel, and the outline's
 * order.
 */
import { fireEvent, render, screen, within } from '@testing-library/svelte';
import * as v from 'valibot';
import { beforeEach, describe, expect, test, vi } from 'vitest';
import en from '../../../../neopbx-server/console/static/files/lang/en.json';
import catalogueJSON from '../../fixtures/callflows/components.json';
import detailJSON from '../../fixtures/callflows/detail.json';
import { CallFlowDetail, Catalogue, type Finding } from '../../../src/lib/api/callflows.ts';
import Canvas from '../../../src/lib/callflows/Canvas.svelte';
import { FlowEditor } from '../../../src/lib/callflows/editor.svelte.ts';
import NodePanel from '../../../src/lib/callflows/NodePanel.svelte';
import Outline from '../../../src/lib/callflows/Outline.svelte';
import { setStrings } from '../../../src/lib/i18n/i18n.svelte.ts';

type Strings = Parameters<typeof setStrings>[2];

const catalogue = v.parse(Catalogue, catalogueJSON);
const detail = v.parse(CallFlowDetail, detailJSON);

beforeEach(() => {
	setStrings('en', 'ltr', en as unknown as Strings);
	// jsdom lays nothing out; requestAnimationFrame runs at once here
	vi.stubGlobal('requestAnimationFrame', (fn: FrameRequestCallback) => {
		fn(0);
		return 0;
	});
});

function editor(): FlowEditor {
	const e = new FlowEditor();
	e.load(detail.draft);
	return e;
}

const canvas = () => screen.getByRole('group', { name: 'Canvas' });
const nodeButton = (name: string) => within(canvas()).getByRole('button', { name });

describe('Canvas', () => {
	test('names every node, describes its outputs and problems, and gives one tab stop', () => {
		const e = editor();
		const findings: Finding[] = [
			{
				severity: 'error',
				code: 'port_unconnected',
				node_id: 'ask',
				field: '',
				params: { port: 'timeout' },
				message: 'x'
			}
		];
		render(Canvas, { editor: e, catalogue, findings });
		const ask = nodeButton('Input');
		expect(ask.getAttribute('aria-describedby')).toBeTruthy();
		const desc = document.getElementById(ask.getAttribute('aria-describedby') ?? '');
		expect(desc?.textContent).toContain('3 outputs');
		expect(desc?.textContent).toContain('1 errors');
		const stops = within(canvas())
			.getAllByRole('button')
			.filter((b) => b.getAttribute('tabindex') === '0');
		expect(stops).toEqual([nodeButton('Start')]);
	});

	test('the arrow keys move the selection, Shift with an arrow moves the node, Ctrl+Z undoes it', async () => {
		const e = editor();
		render(Canvas, { editor: e, catalogue, findings: [] });
		nodeButton('Start').focus();
		await fireEvent.keyDown(nodeButton('Start'), { key: 'ArrowDown' });
		expect(e.selected).toBe('ask');
		expect(document.activeElement).toBe(nodeButton('Input'));
		const before = e.doc.nodes.find((n) => n.id === 'ask')?.x ?? 0;
		await fireEvent.keyDown(nodeButton('Input'), { key: 'ArrowRight', shiftKey: true });
		await fireEvent.keyDown(nodeButton('Input'), { key: 'ArrowRight', shiftKey: true });
		expect(e.doc.nodes.find((n) => n.id === 'ask')?.x).toBe(before + 32);
		expect(e.dirty).toBe(true);
		await fireEvent.keyDown(nodeButton('Input'), { key: 'z', ctrlKey: true });
		expect(e.doc.nodes.find((n) => n.id === 'ask')?.x).toBe(before);
		expect(e.dirty).toBe(false);
		await fireEvent.keyDown(nodeButton('Input'), { key: 'Home' });
		expect(e.selected).toBe('start');
	});

	test('Enter opens a node and Delete asks to delete it, but never the start', async () => {
		const onopen = vi.fn();
		const ondelete = vi.fn();
		render(Canvas, { editor: editor(), catalogue, findings: [], onopen, ondelete });
		await fireEvent.keyDown(nodeButton('Input'), { key: 'Enter' });
		expect(onopen).toHaveBeenCalledWith('ask');
		await fireEvent.keyDown(nodeButton('Input'), { key: 'Delete' });
		expect(ondelete).toHaveBeenCalledWith('ask');
		await fireEvent.keyDown(nodeButton('Start'), { key: 'Delete' });
		expect(ondelete).toHaveBeenCalledTimes(1);
	});

	test('a read-only canvas moves nothing', async () => {
		const e = editor();
		render(Canvas, { editor: e, catalogue, findings: [], readonly: true });
		await fireEvent.keyDown(nodeButton('Input'), { key: 'ArrowRight', shiftKey: true });
		expect(e.dirty).toBe(false);
	});
});

describe('Outline', () => {
	test('lists the nodes in the order a call meets them, with where each output leads', async () => {
		const e = editor();
		const onselect = vi.fn();
		render(Outline, { editor: e, catalogue, findings: [], onselect });
		const list = screen.getByRole('list', { name: 'The flow in the order a call meets it' });
		const items = within(list)
			.getAllByRole('listitem')
			.filter((li) => li.parentElement === list);
		expect(items[0]?.textContent).toContain('The call starts here.');
		expect(items[1]?.textContent).toContain('Reached from Start by Next.');
		expect(items[1]?.textContent).toContain('Valid leads to');
		await fireEvent.click(within(items[1]!).getByRole('button', { name: /Input/ }));
		expect(onselect).toHaveBeenCalledWith('ask');
	});

	test('says when an output leads nowhere', () => {
		const e = editor();
		e.load({
			...detail.draft,
			edges: detail.draft.edges.filter((x) => !(x.from === 'ask' && x.port === 'timeout'))
		});
		render(Outline, { editor: e, catalogue, findings: [], onselect: () => {} });
		expect(screen.getByText('No key leads nowhere')).toBeTruthy();
	});
});

describe('NodePanel', () => {
	test('asks how to choose a node while none is selected', () => {
		render(NodePanel, {
			editor: editor(),
			catalogue,
			findings: [],
			extensions: [],
			schedules: [],
			departmentId: '1',
			ondelete: () => {}
		});
		expect(screen.getByText(/Select a component on the canvas or in the outline/)).toBeTruthy();
	});

	test('connects an output with its select and renames the node', async () => {
		const e = editor();
		e.selected = 'ask';
		render(NodePanel, {
			editor: e,
			catalogue,
			findings: [],
			extensions: [],
			schedules: [],
			departmentId: '1',
			ondelete: () => {}
		});
		const select = screen.getByRole('combobox', { name: 'Where No key leads' }) as HTMLSelectElement;
		await fireEvent.change(select, { target: { value: 'agent' } });
		expect(e.doc.edges.find((x) => x.from === 'ask' && x.port === 'timeout')?.to).toBe('agent');
		await fireEvent.input(screen.getByRole('textbox', { name: 'Label' }), {
			target: { value: 'Order number' }
		});
		expect(e.doc.nodes.find((n) => n.id === 'ask')?.label).toBe('Order number');
		expect(screen.getByRole('heading', { level: 2, name: 'Order number' })).toBeTruthy();
	});
});
