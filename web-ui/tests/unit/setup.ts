import '@testing-library/jest-dom/vitest';
import { setupNeoPBXKit } from '#lib/kit-host.ts';

// The shared UI kit reads NeoPBX's data, as the root layout hands it over
setupNeoPBXKit();
