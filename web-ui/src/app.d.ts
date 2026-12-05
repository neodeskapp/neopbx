// See https://svelte.dev/docs/kit/types#app.d.ts
declare global {
	/** The build keeps the component kit (NEOPBX_KIT=1) */
	const __NEOPBX_KIT__: boolean;
	namespace App {
		interface Error {
			message: string;
			status?: number;
		}
	}
}

export {};
