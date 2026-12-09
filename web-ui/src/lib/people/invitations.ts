/**
 * The words of app invitations on a person's page (docs/app-sign-in.md,
 * Invitation): the lifetimes an admin picks and one line per invitation
 * saying where it stands, with when, where and in which install it was used.
 */
import type { AppInvitation, InvitationHours } from '#lib/api/users.ts';

/** The label key of each lifetime */
export const HOURS_KEY: Readonly<Record<InvitationHours, string>> = {
	1: 'people.invite_hours_1',
	24: 'people.invite_hours_24',
	72: 'people.invite_hours_72',
	168: 'people.invite_hours_168'
};

/** A text key and its values */
export interface Line {
	key: string;
	vars: Record<string, string>;
	/** The invitation can still be used, so it can be withdrawn */
	open: boolean;
}

/** What an invitation's row says; date formats a time of the API */
export function invitationLine(inv: AppInvitation, date: (time: string) => string): Line {
	const ended = inv.ended_at ? date(inv.ended_at) : '';
	switch (inv.state) {
		case 'open':
			return { key: 'people.invitation_open', vars: { date: date(inv.expires_at) }, open: true };
		case 'unusable':
			// Its use would be refused now: the maker no longer manages the
			// account, or the account cannot take an invitation any more
			return { key: 'people.invitation_unusable', vars: {}, open: false };
		case 'used':
			return inv.used_via === 'app'
				? {
						key: 'people.invitation_used_app',
						vars: { date: ended, install: inv.used_install, address: inv.used_ip },
						open: false
					}
				: { key: 'people.invitation_used_browser', vars: { date: ended, address: inv.used_ip }, open: false };
		case 'withdrawn':
			return { key: 'people.invitation_withdrawn', vars: { date: ended }, open: false };
		case 'replaced':
			return { key: 'people.invitation_replaced', vars: { date: ended }, open: false };
		case 'expired':
			return { key: 'people.invitation_expired', vars: { date: ended }, open: false };
	}
}
