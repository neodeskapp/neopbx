/**
 * Whose pages a fax shows: its own, or for a fax of the example data
 * (fax-demo.ts, kit builds only) those of a real fax of the seed.
 */

export const exampleSources = new Map<string, string>();

export function exampleSource(id: string): string {
	return exampleSources.get(id) ?? id;
}
