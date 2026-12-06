/**
 * /api/tokens: API tokens (npt_...). The list shows one's own tokens, or
 * everyone's with ?all=1 and token.manage. The secret comes once, in the
 * answer that creates it. Shapes as in openapi.json (Token, TokenPage,
 * TokenCreated).
 */

import * as v from 'valibot';
import { Ok, api, wrapped } from './client.ts';
import { pageOf } from './users.ts';

export const Token = v.object({
	id: v.string(),
	name: v.string(),
	user_id: v.string(),
	username: v.string(),
	/** Acts with all of its creator's permissions at every use */
	full: v.boolean(),
	/** The permissions chosen at creation (scoped tokens) */
	permissions: v.array(v.string()),
	read_only: v.boolean(),
	/** '' for a token people make; click_to_call for the browser extension's */
	purpose: v.picklist(['', 'click_to_call']),
	created_at: v.string(),
	expires_at: v.nullable(v.string()),
	last_used_at: v.nullable(v.string()),
	last_used_ip: v.string(),
	revoked_at: v.nullable(v.string())
});
export type Token = v.InferOutput<typeof Token>;

export const TokenPage = pageOf(Token);
export type TokenPage = v.InferOutput<typeof TokenPage>;

export const TokenCreated = v.object({
	/** npt_<id>_<secret>: shown this once */
	token: v.string(),
	item: Token
});
export type TokenCreated = v.InferOutput<typeof TokenCreated>;

export function listTokens(
	query: { all?: boolean; limit: number; offset: number },
	signal?: AbortSignal
): Promise<TokenPage> {
	return api(wrapped(TokenPage), '/api/tokens', {
		query: { all: query.all ? '1' : undefined, limit: query.limit, offset: query.offset },
		signal
	});
}

export interface NewToken {
	name: string;
	full: boolean;
	permissions?: string[];
	read_only: boolean;
	/** RFC 3339; null for no end */
	expires_at: string | null;
}

export function createToken(body: NewToken): Promise<TokenCreated> {
	return api(wrapped(TokenCreated), '/api/tokens', { method: 'POST', body });
}

export function revokeToken(id: string): Promise<unknown> {
	return api(Ok, `/api/tokens/${encodeURIComponent(id)}`, { method: 'DELETE' });
}
