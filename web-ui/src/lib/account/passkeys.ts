/**
 * Your account › Passkeys: the words for a passkey (no DOM, unit tested).
 */

import type { Passkey } from '#lib/api/passkeys.ts';

/** What kind of passkey it is, as a language key */
export function passkeyKind(p: Pick<Passkey, 'synced' | 'passwordless'>): string {
	if (p.synced) return 'account.passkey_kind_synced';
	return p.passwordless ? 'account.passkey_kind_device' : 'account.passkey_kind_key';
}

/** Whether removing this passkey turns the second factor off */
export function removesLastFactor(count: number, methods: readonly string[]): boolean {
	return count <= 1 && !methods.includes('totp');
}
