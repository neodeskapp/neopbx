// Modules the build makes (build.ts): the texts of every language and the
// number plans of every country, both from the server's files.
declare module 'neopbx:strings' {
	const table: Record<string, Record<string, string>>;
	export default table;
}
declare module 'neopbx:countries' {
	import type { Plan } from './detect.ts';
	const plans: Plan[];
	export default plans;
}
