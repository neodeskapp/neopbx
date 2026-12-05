import { request, type FullConfig } from '@playwright/test';
import fs from 'node:fs';
import { ROLES, authFile, e2ePassword, type Role } from './roles.ts';

/**
 * Sign each e2e account in once, through the API, and keep its session
 * for the tests (e2e/.auth/<role>.json). A still valid kept session is
 * used again. A server with one session per account would sign a kept
 * session out at another sign-in, so tests never sign in as these
 * accounts themselves. Accounts the server refuses are skipped; tests for
 * that role skip too.
 */
export default async function globalSetup(config: FullConfig): Promise<void> {
	fs.mkdirSync('e2e/.auth', { recursive: true });
	// The kit's runs against the fixture server need no accounts
	if (process.env.NEOPBX_FIXTURES === '1') {
		fs.writeFileSync('e2e/.auth/available.json', '[]');
		return;
	}
	const password = e2ePassword();
	if (!password)
		throw new Error('Set E2E_SECRETS_DIR (the test stack secrets), E2E_PASSWORD_FILE or E2E_PASSWORD');
	const baseURL = config.projects[0]?.use.baseURL ?? 'http://localhost:3376';
	const available: Role[] = [];
	for (const [role, username] of Object.entries(ROLES) as [Role, string][]) {
		if (fs.existsSync(authFile(role))) {
			const reuse = await request.newContext({ baseURL, storageState: authFile(role) });
			const r = await reuse.get('/api/console/bootstrap', { headers: { Accept: 'application/json' } });
			await reuse.dispose();
			if (r.ok()) {
				available.push(role);
				continue;
			}
		}
		const ctx = await request.newContext({ baseURL, extraHTTPHeaders: { Accept: 'application/json' } });
		const state = (await (await ctx.get('/api/auth/state')).json()) as { data: { csrf_token: string } };
		const login = await ctx.post('/api/auth/login', {
			data: { username, password, remember: false },
			headers: { 'X-CSRF-Token': state.data.csrf_token }
		});
		const body = (await login.json().catch(() => null)) as {
			data?: { second_factor_required?: boolean };
		} | null;
		const signedIn =
			login.ok() &&
			body?.data?.second_factor_required === false &&
			(await ctx.get('/api/console/bootstrap')).ok();
		if (signedIn) {
			await ctx.storageState({ path: authFile(role) });
			available.push(role);
		} else {
			console.warn(`e2e: ${username} did not sign in (${login.status()}); tests for ${role} skip`);
			fs.rmSync(authFile(role), { force: true });
		}
		await ctx.dispose();
	}
	fs.writeFileSync('e2e/.auth/available.json', JSON.stringify(available));
}
