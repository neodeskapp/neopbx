/**
 * A choice of a few options is a radio group (APG radio group): the arrow
 * keys move the choice, the group has one name, and each choice has its
 * own.
 */
import { render, screen } from '@testing-library/svelte';
import userEvent from '@testing-library/user-event';
import { expect, test } from 'vitest';
import ChoiceList from '../../../src/lib/ui/ChoiceList.svelte';

test('a choice list: one named group, arrow keys move the choice', async () => {
	render(ChoiceList, {
		label: 'Ring strategy',
		value: 'all',
		choices: [
			{ value: 'all', title: 'Ring all' },
			{ value: 'order', title: 'In order' },
			{ value: 'random', title: 'At random' }
		]
	});
	const all = screen.getByRole('radio', { name: /Ring all/ });
	expect(screen.getAllByRole('radiogroup', { name: 'Ring strategy' })).toHaveLength(1);
	expect(all).toBeChecked();
	all.focus();
	await userEvent.keyboard('{ArrowDown}');
	expect(screen.getByRole('radio', { name: /In order/ })).toBeChecked();
	expect(screen.getByRole('radio', { name: /In order/ })).toHaveFocus();
	await userEvent.keyboard('{ArrowUp}');
	expect(all).toBeChecked();
});
