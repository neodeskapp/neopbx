import type { WebCallerProfile } from '#lib/api/webcaller.ts';
import type { CredentialsFailure, SoftphoneDeps } from '#lib/softphone/softphone.ts';

/**
 * The softphone's dependencies with a credentials request that waits for the
 * person's profile first. A person without an extension gets "no_extension"
 * without asking the server, which would refuse with 409; a profile that
 * could not be read lets the request go out as before.
 */
export function afterProfile(
	deps: SoftphoneDeps,
	profile: () => Promise<WebCallerProfile | null>
): SoftphoneDeps {
	return {
		...deps,
		async credentials() {
			const p = await profile();
			if (p && !p.extension) {
				const failure: CredentialsFailure = { status: 409, code: 'no_extension' };
				throw failure;
			}
			return deps.credentials();
		}
	};
}
