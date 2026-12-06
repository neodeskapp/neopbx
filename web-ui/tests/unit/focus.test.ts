/**
 * Where focus starts in a sheet or dialog.
 */
import { afterEach, describe, expect, test } from 'vitest';
import { focusInitial } from '../../src/lib/ui/focus.ts';

afterEach(() => {
	document.body.innerHTML = '';
});

function sheet(footer: string, body = '<p>Facts</p>'): HTMLElement {
	document.body.innerHTML = `<div class="sheet"><div class="sheet-body">${body}</div><div class="sheet-footer">${footer}</div></div>`;
	return document.querySelector<HTMLElement>('.sheet')!;
}

describe('focusInitial', () => {
	test('skips a destructive action on the page and the answer for the safe button', () => {
		const root = sheet(
			'<button class="btn btn-danger-quiet">Delete…</button><button class="btn">Close</button><button class="btn btn-primary">Download</button>'
		);
		focusInitial(root);
		expect(document.activeElement?.textContent).toBe('Close');
	});

	test('skips a destructive answer', () => {
		const root = sheet('<button class="btn btn-danger">Delete</button><button class="btn">Cancel</button>');
		focusInitial(root);
		expect(document.activeElement?.textContent).toBe('Cancel');
	});

	test('takes the first field of the body before any button', () => {
		const root = sheet('<button class="btn">Cancel</button>', '<input aria-label="Name">');
		focusInitial(root);
		expect(document.activeElement?.tagName).toBe('INPUT');
	});
});
