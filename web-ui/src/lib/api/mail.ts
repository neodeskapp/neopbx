/**
 * /api/settings/mail: the SMTP connection, the sender, the security
 * notices that can be switched off, the test mail and the outbox of the
 * mail queue. Every call needs server.config; a save also needs a step-up.
 * Shapes as in openapi.json (MailSettings, MailTestSent, OutboxPage);
 * docs/mail.md describes the server's side.
 */

import * as v from 'valibot';
import { api, wrapped } from './client.ts';
import { pageOf } from './users.ts';

export const NOTICES = ['new_sign_in', 'password_changed', 'second_factor_changed', 'token_created'] as const;
export type Notice = (typeof NOTICES)[number];

export const SECURITY = ['starttls', 'tls', 'none'] as const;
export type Security = (typeof SECURITY)[number];

export const MailSettings = v.object({
	/** A host and a sender are set: the server sends mail */
	configured: v.boolean(),
	host: v.string(),
	port: v.number(),
	security: v.picklist(SECURITY),
	username: v.string(),
	/** A password is stored; the password itself never comes back */
	password_set: v.boolean(),
	from_address: v.string(),
	from_name: v.string(),
	notices: v.object({
		new_sign_in: v.boolean(),
		password_changed: v.boolean(),
		second_factor_changed: v.boolean(),
		token_created: v.boolean()
	}),
	/** Mails go into a test folder (NEOPBX_MAIL_SINK_DIR) and nothing is sent */
	sink: v.boolean()
});
export type MailSettings = v.InferOutput<typeof MailSettings>;

export interface MailSettingsChange {
	host: string;
	/** 0 is the security's default port */
	port: number;
	security: Security;
	username: string;
	/** Left out keeps the stored password; '' removes it */
	password?: string;
	from_address: string;
	from_name: string;
	notices: Record<Notice, boolean>;
}

export const OutboxEntry = v.object({
	id: v.string(),
	kind: v.string(),
	recipient: v.string(),
	subject: v.string(),
	status: v.picklist(['pending', 'sent', 'failed']),
	attempts: v.number(),
	last_error: v.string(),
	created_at: v.string(),
	next_attempt_at: v.nullable(v.string()),
	sent_at: v.nullable(v.string())
});
export type OutboxEntry = v.InferOutput<typeof OutboxEntry>;

export const OutboxPage = pageOf(OutboxEntry);
export type OutboxPage = v.InferOutput<typeof OutboxPage>;

export function getMailSettings(signal?: AbortSignal): Promise<MailSettings> {
	return api(wrapped(MailSettings), '/api/settings/mail', { signal });
}

/** Needs a step-up */
export function saveMailSettings(body: MailSettingsChange): Promise<MailSettings> {
	return api(wrapped(MailSettings), '/api/settings/mail', { method: 'PUT', body });
}

/** Sends the test mail now; '' sends it to the caller's own address. Answers where it went. */
export function sendTestMail(to: string): Promise<string> {
	return api(wrapped(v.object({ to: v.string() })), '/api/settings/mail/test', {
		method: 'POST',
		body: to ? { to } : {}
	}).then((r) => r.to);
}

export function listOutbox(
	query: { limit?: number; offset?: number } = {},
	signal?: AbortSignal
): Promise<OutboxPage> {
	return api(wrapped(OutboxPage), '/api/settings/mail/outbox', { query: { ...query }, signal });
}
