/**
 * /api/console/*: what the console needs before it can draw a page. The
 * shapes are written down for the server in web-ui/API-NEEDS.md.
 */

import * as v from 'valibot';
import { Ok, api, wrapped, TimeMsSet } from './client.ts';
import { AccessibilitySaved } from './accessibility.ts';

/** A page of the navigation, as the server sends it: it decides which pages a person sees */
export const NavPage = v.object({
	/** The page's id, unique in the navigation */
	page: v.string(),
	/** Its address without the base: "/extensions", "/settings?tab=mail" */
	href: v.string(),
	/** Its name in the console language */
	text: v.string(),
	/** The group heading it sits under in "More" ('' for none) */
	group: v.string(),
	/** Shown all the time; the other pages of a section sit under "More" */
	core: v.boolean(),
	/** More words the search finds it by, in the console language */
	keywords: v.string(),
	/** Opens in a new tab */
	external: v.boolean(),
	/** A Material Symbols name, shown in the bottom bar on phones */
	icon: v.string(),
	/** In the bottom bar on phones */
	bottom: v.boolean()
});
export type NavPage = v.InferOutput<typeof NavPage>;

export const NavSection = v.object({
	id: v.string(),
	icon: v.string(),
	text: v.string(),
	pages: v.array(NavPage)
});
export type NavSection = v.InferOutput<typeof NavSection>;

export const Language = v.object({
	code: v.string(),
	name: v.string(),
	native: v.string(),
	flag: v.string(),
	rtl: v.boolean()
});

const Palette = v.nullable(v.record(v.string(), v.string()));

/**
 * The person's panel access policy: each section's level, which page
 * belongs to which section (path exact, or prefix with its sub-pages), and
 * the read and write permission each section stands for.
 */
export const PanelAccess = v.object({
	sections: v.record(v.string(), v.picklist(['none', 'read', 'write'])),
	pages: v.array(
		v.object({ path: v.optional(v.string()), prefix: v.optional(v.string()), section: v.string() })
	),
	catalog: v.array(v.object({ key: v.string(), read: v.nullable(v.string()), write: v.nullable(v.string()) }))
});
export type PanelAccess = v.InferOutput<typeof PanelAccess>;

/** When the session signs the person out, as the session guard reads it */
export const SessionPolicy = v.object({
	idle_timeout_ms: v.number(),
	warn_before_ms: v.number(),
	/** 0: no fixed end */
	max_age_ms: v.number()
});
export type SessionPolicy = v.InferOutput<typeof SessionPolicy>;

export const Bootstrap = v.object({
	user: v.object({
		id: v.string(),
		username: v.string(),
		/** First and last name, else the username */
		display_name: v.string(),
		role: v.string(),
		/** The role's name in the console language (a custom role's own name) */
		role_label: v.string(),
		preferred_language: v.nullable(v.string()),
		/** Changes when the picture changes; null without a picture */
		avatar_version: v.nullable(v.string()),
		/** The account's accessibility settings, null when it never saved any */
		accessibility: v.nullable(AccessibilitySaved),
		/** How the person reads dates and numbers: IANA zone ('' for the browser's), Formats, Clock */
		time_zone: v.string(),
		formats: v.string(),
		clock: v.string(),
		/** The account's own theme: '' follows the console's default */
		theme: v.string()
	}),
	permissions: v.array(v.string()),
	access: v.nullable(PanelAccess),
	/** The owner: every permission, whatever the role table says */
	is_owner: v.boolean(),
	nav: v.array(NavSection),
	lang: v.object({
		code: v.string(),
		dir: v.picklist(['ltr', 'rtl']),
		strings_url: v.string(),
		available: v.array(Language)
	}),
	branding: v.object({
		app_name: v.string(),
		app_description: v.string(),
		theme_mode: v.string(),
		/** An uploaded logo for light backgrounds ('' for the NeoPBX logo) */
		logo_url: v.string(),
		/** The logo for dark backgrounds, shown instead while the console is dark ('' for none) */
		logo_dark_url: v.string(),
		footer_text: v.string(),
		revision: v.string()
	}),
	palettes: v.object({ light: Palette, dark: Palette }),
	session_policy: SessionPolicy,
	csrf_token: v.string(),
	app_version: v.string(),
	/** The server's time zone: schedules, backups and reports count their days in it */
	server_time_zone: v.string(),
	/** Settings › General: the server's name ('' for none), default formats and clock ('' for none) */
	server_name: v.string(),
	default_formats: v.string(),
	default_clock: v.string(),
	/** The Formats locales Your account › Preferences offers */
	formats_locales: v.array(v.string()),
	/** Only while an admin views the console as this account (Sign in as) */
	impersonation: v.nullable(
		v.object({
			admin_username: v.string(),
			/** The admin's first and last name, else the username */
			admin_display_name: v.string(),
			reason: v.string(),
			started_at: TimeMsSet,
			expires_at: TimeMsSet,
			can_extend: v.boolean(),
			server_now: TimeMsSet
		})
	)
});
export type Bootstrap = v.InferOutput<typeof Bootstrap>;

export function getBootstrap(): Promise<Bootstrap> {
	return api(wrapped(Bootstrap), '/api/console/bootstrap');
}

/** Save the console language on the account (and in the language cookie) */
export function saveLanguage(code: string): Promise<unknown> {
	return api(Ok, '/api/console/language', { method: 'PUT', body: { code } });
}
