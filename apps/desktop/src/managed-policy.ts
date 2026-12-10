/**
 * The policy an administrator rolls out to every computer: one JSON file the
 * app reads at start and never writes, in a folder only administrators may
 * change (docs/apps.md, "Policy for administrators"):
 *
 *   Windows  %ProgramData%\NeoPBX\policy.json
 *   macOS    /Library/Application Support/NeoPBX/policy.json
 *   Linux    /etc/neopbx/desktop-policy.json
 *
 * A setting the file names wins over the person's own and is shown as set
 * by the administrator. Unknown members are ignored, so a newer file works
 * with an older app.
 */

import fs from 'node:fs';
import path from 'node:path';

export interface ManagedPolicy {
	/** false turns the fax printer off and removes it; true or missing leaves the choice to the person */
	faxPrinter?: boolean;
}

export function policyPath(platform: NodeJS.Platform, env: NodeJS.ProcessEnv): string {
	if (platform === 'win32') return path.win32.join(env.ProgramData || 'C:\\ProgramData', 'NeoPBX', 'policy.json');
	if (platform === 'darwin') return '/Library/Application Support/NeoPBX/policy.json';
	return '/etc/neopbx/desktop-policy.json';
}

/** Reads the policy; a file that is missing, too large or not JSON is no policy. */
export function readPolicy(file: string, read: (f: string) => string = (f) => fs.readFileSync(f, 'utf8')): ManagedPolicy {
	let raw: unknown;
	try {
		const text = read(file);
		if (text.length > 64 * 1024) return {};
		raw = JSON.parse(text);
	} catch {
		return {};
	}
	if (!raw || typeof raw !== 'object' || Array.isArray(raw)) return {};
	const o = raw as Record<string, unknown>;
	const out: ManagedPolicy = {};
	if (typeof o.fax_printer === 'boolean') out.faxPrinter = o.fax_printer;
	return out;
}
