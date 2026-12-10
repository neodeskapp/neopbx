import '@testing-library/jest-dom/vitest';
import { beforeAll } from 'vitest';

// The shared UI kit reads NeoPBX's data, as the root layout hands it over.
// Loaded in a hook, after the test file's vi.mock calls: kit-host imports the
// session, the API client and $app/paths, which tests replace.
beforeAll(async () => {
	const { setupNeoPBXKit } = await import('#lib/kit-host.ts');
	setupNeoPBXKit();
});
