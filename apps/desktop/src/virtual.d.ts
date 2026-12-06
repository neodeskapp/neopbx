// The texts of every language from the server's files (build.ts).
declare module 'neopbx:strings' {
	const table: Record<string, Record<string, string>>;
	export default table;
}
