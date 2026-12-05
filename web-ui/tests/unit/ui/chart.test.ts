import { render, screen, within } from '@testing-library/svelte';
import userEvent from '@testing-library/user-event';
import { describe, expect, test } from 'vitest';
import Chart from '../../../src/lib/ui/Chart.svelte';

const week = {
	label: 'Devices online',
	summary: 'Between 3 and 9 devices were online this week.',
	labels: ['Mon', 'Tue', 'Wed', 'Thu'],
	series: [
		{ name: 'Online', values: [3, 9, null, 5] },
		{ name: 'Away', values: [1, 2, 4, 0] }
	],
	xHeading: 'Day'
};

const plot = () => screen.getByRole('group', { name: /devices online/i });
const live = () => document.querySelector('figure.chart [aria-live="polite"]')!;

describe('Chart', () => {
	test('draws one mark group per series, a legend naming each and the summary above', () => {
		render(Chart, { ...week });
		expect(screen.getByText(week.summary)).toHaveClass('chart-summary');
		const svg = plot().querySelector('svg')!;
		expect(svg.querySelectorAll('.chart-series-1 .chart-line')).toHaveLength(1);
		expect(svg.querySelectorAll('.chart-series-2 .chart-line')).toHaveLength(1);
		// The gap splits the first series into two pieces
		expect(svg.querySelector('.chart-series-1 .chart-line')!.getAttribute('d')!.match(/M/g)).toHaveLength(2);
		const legend = document.querySelector('.chart-legend')!;
		expect(
			within(legend as HTMLElement)
				.getAllByRole('listitem')
				.map((li) => li.textContent?.trim())
		).toEqual(['Online', 'Away']);
		expect(plot()).toHaveAttribute('aria-label', `${week.label}. ${week.summary}`);
		expect(plot()).toHaveAttribute('aria-roledescription', 'chart');
	});

	test('columns draw a bar per positive value and the legend keys become blocks', () => {
		render(Chart, { ...week, kind: 'columns' });
		const svg = plot().querySelector('svg')!;
		expect(svg.querySelectorAll('.chart-series-1 .chart-bar')).toHaveLength(3);
		expect(svg.querySelectorAll('.chart-series-2 .chart-bar')).toHaveLength(3);
		expect(document.querySelectorAll('.chart-legend .chart-key.is-block')).toHaveLength(2);
	});

	test('one series has no legend', () => {
		render(Chart, { ...week, series: [week.series[0]!] });
		expect(document.querySelector('.chart-legend')).toBeNull();
	});

	test('the arrow keys, Home and End move the crosshair and announce the values', async () => {
		const user = userEvent.setup();
		render(Chart, { ...week });
		expect(plot()).toHaveAttribute('tabindex', '0');
		await user.tab();
		expect(plot()).toHaveFocus();
		expect(plot().querySelector('.chart-cross')).toBeNull();

		await user.keyboard('{Home}');
		expect(live()).toHaveTextContent('Mon: Online 3, Away 1');
		const x0 = Number(plot().querySelector('.chart-cross')!.getAttribute('x1'));
		expect(plot().querySelector('.chart-tip')).toHaveTextContent('Mon');

		await user.keyboard('{ArrowRight}');
		expect(live()).toHaveTextContent('Tue: Online 9, Away 2');
		expect(Number(plot().querySelector('.chart-cross')!.getAttribute('x1'))).toBeGreaterThan(x0);

		await user.keyboard('{ArrowRight}');
		// A gap reads as a dash, not as zero
		expect(live()).toHaveTextContent('Wed: Online –, Away 4');

		await user.keyboard('{End}');
		expect(live()).toHaveTextContent('Thu: Online 5, Away 0');
		await user.keyboard('{ArrowRight}');
		expect(live()).toHaveTextContent('Thu: Online 5, Away 0');

		await user.keyboard('{ArrowLeft}');
		expect(live()).toHaveTextContent('Wed:');

		await user.keyboard('{Escape}');
		expect(plot().querySelector('.chart-cross')).toBeNull();
		expect(plot().querySelector('.chart-tip')).toBeNull();
	});

	test('"Show the numbers" has a table with every value, formatted', async () => {
		const user = userEvent.setup();
		render(Chart, {
			...week,
			series: [{ name: 'CPU', values: [12, 50, null, 100] }],
			format: 'percent',
			yMax: 100
		});
		await user.click(screen.getByText('Show the numbers'));
		const region = screen.getByRole('region', { name: 'Devices online as a table' });
		const table = within(region).getByRole('table');
		expect(
			within(table)
				.getAllByRole('columnheader')
				.map((th) => th.textContent)
		).toEqual(['Day', 'CPU']);
		const rows = within(table).getAllByRole('row').slice(1);
		expect(rows.map((r) => [...r.children].map((c) => c.textContent))).toEqual([
			['Mon', '12%'],
			['Tue', '50%'],
			['Wed', '–'],
			['Thu', '100%']
		]);
		// The y ticks use the same format
		expect([...plot().querySelectorAll('svg text')].map((t) => t.textContent)).toContain('100%');
	});

	test('labels and names from data stay text', () => {
		const evil = '<img src=x onerror=alert(1)>';
		render(Chart, {
			...week,
			labels: [evil, 'Tue'],
			series: [{ name: evil, values: [1, 2] }],
			summary: evil
		});
		expect(document.querySelector('img')).toBeNull();
		expect(screen.getAllByText(evil).length).toBeGreaterThan(1);
	});
});
