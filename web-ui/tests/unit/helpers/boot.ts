/**
 * A bootstrap answer for tests: tests/fixtures/bootstrap.json (the answer
 * the fixture server sends) with the members a test changes, checked
 * against the console's own schema, so a test never builds a shape the
 * server would not send.
 */
import * as v from 'valibot';
import { Bootstrap } from '../../../src/lib/api/console.ts';
import fixture from '../../fixtures/bootstrap.json';

export type BootInput = v.InferInput<typeof Bootstrap>;

/** The fixture's data, as the server sends it (before the schema's transforms) */
export function bootInput(): BootInput {
	return structuredClone(fixture.data) as BootInput;
}

/** The fixture with some members replaced, as the console reads it */
export function bootstrap(
	over: Partial<Omit<BootInput, 'user' | 'branding'>> & {
		user?: Partial<BootInput['user']>;
		branding?: Partial<BootInput['branding']>;
	} = {}
): Bootstrap {
	const base = bootInput();
	const { user, branding, ...rest } = over;
	return v.parse(Bootstrap, {
		...base,
		...rest,
		user: { ...base.user, ...user },
		branding: { ...base.branding, ...branding }
	});
}
