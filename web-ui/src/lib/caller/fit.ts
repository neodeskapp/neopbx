/**
 * The typed number's size steps: 44 px, then 32, then 24, so it never
 * wraps or runs out of its line (docs/caller-design.md). `widthAt` says how
 * wide the text is at a step; the first step that fits wins, the smallest
 * when none does.
 */

export type NumberStep = 6 | 5 | 4;

export const NUMBER_STEPS: readonly NumberStep[] = [6, 5, 4];

export function pickStep(widthAt: (step: NumberStep) => number, available: number): NumberStep {
	for (const step of NUMBER_STEPS) if (widthAt(step) <= available + 1) return step;
	return 4;
}

/**
 * The step for a text when nothing can be measured (no layout, as in a
 * test without a browser): by its length, with the widths of the steps'
 * digits on a 320 px line.
 */
export function stepByLength(text: string): NumberStep {
	const n = [...text].length;
	if (n <= 11) return 6;
	if (n <= 15) return 5;
	return 4;
}

/**
 * Svelte action: sets data-size on the element to the largest step at
 * which its text fits its width, after each change of the text.
 */
export function fitText(node: HTMLElement, text: string) {
	function apply(value: string) {
		if (!node.clientWidth) {
			node.dataset.size = String(stepByLength(value));
			return;
		}
		const step = pickStep((s) => {
			node.dataset.size = String(s);
			return node.scrollWidth;
		}, node.clientWidth);
		node.dataset.size = String(step);
	}
	apply(text);
	return { update: apply };
}
