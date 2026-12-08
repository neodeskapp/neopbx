/**
 * One Save bar for a Settings section that is built from several parts
 * (Admin > Settings > Server holds the general settings, the appearance and
 * the calling defaults, each with its own draft and its own routes).
 *
 * SettingsSection.svelte provides a SectionSave. A part's ChangesBar finds it
 * and hands over its draft and its save instead of showing a bar of its own;
 * the section shows one bar for all of them. Save runs the parts' saves one
 * after the other, each through its own routes, so a part keeps its step-up,
 * its checks and its toast. Discard puts every part back.
 *
 * StepUpHost and SettingsGroup read the same context: one step-up dialog per
 * section, and group texts that the section already says once (when
 * changes apply) are left out.
 */

import { getContext, setContext } from 'svelte';
import type { Change } from '#lib/ui/settings/draft.svelte.ts';

/** What a Save bar needs to know of a draft */
export interface DraftLike {
	readonly changes: Change[];
	readonly busy: boolean;
	readonly error: string;
	discard(): void;
}

export interface SectionPart {
	draft: DraftLike;
	save: () => unknown;
}

const KEY = Symbol('settings-section');

export class SectionSave implements DraftLike {
	#parts = $state.raw<SectionPart[]>([]);

	/** The sentence that says once when this section's changes apply */
	readonly applies: string;
	readonly #covers: readonly string[];

	/** `covers`: the groups' own sentences that say the same as `applies` */
	constructor(applies = '', covers: readonly string[] = []) {
		this.applies = applies;
		this.#covers = covers;
	}

	/** Whether the section's Save bar already says this */
	says(text: string | undefined): boolean {
		return !!text && (text === this.applies || this.#covers.includes(text));
	}

	/** Add a part; returns its removal (fits an $effect) */
	register(part: SectionPart): () => void {
		this.#parts = [...this.#parts, part];
		return () => {
			this.#parts = this.#parts.filter((p) => p !== part);
		};
	}

	get parts(): readonly SectionPart[] {
		return this.#parts;
	}

	get changes(): Change[] {
		return this.#parts.flatMap((p) => p.draft.changes);
	}

	get busy(): boolean {
		return this.#parts.some((p) => p.draft.busy);
	}

	get error(): string {
		return this.#parts
			.map((p) => p.draft.error)
			.filter(Boolean)
			.join(' ');
	}

	discard(): void {
		for (const p of this.#parts) p.draft.discard();
	}

	/** Save every part that has changes, in the order they show; stops at the first that fails */
	async save(): Promise<void> {
		for (const p of [...this.#parts]) {
			if (!p.draft.changes.length) continue;
			await p.save();
			if (p.draft.changes.length) return;
		}
	}
}

export function provideSection(section: SectionSave): SectionSave {
	return setContext(KEY, section);
}

/** The section a part sits in, or null on a page of its own */
export function useSection(): SectionSave | null {
	return getContext<SectionSave | undefined>(KEY) ?? null;
}
