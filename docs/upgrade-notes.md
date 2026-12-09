# Upgrade notes

What an admin has to do, or will notice, after updating to a version. The newest first; the
release notes of each version repeat its paragraph.

## Addresses that link single sign-on (migration 0050, 0.0.158)

**Link accounts by e-mail address** now links a provider's person only to a local account whose
address is confirmed: set or vouched for by an admin, or confirmed through the link mailed to it.
The update leaves every address that existed unconfirmed, except a directory account's, because
until now anyone could type any address under Your account. On a server where a provider had
**Link accounts by e-mail address** on, the first provider sign-in of a person whose local account
was not linked yet gets "no account" (or a new account, with **Create accounts at sign-in**) until
the address is confirmed. After the update, the Admin home shows **N addresses do not link to
single sign-on** under Needs attention. Open it: People lists those accounts with **Address not
confirmed**. Check that each address is its person's, then mark them with **Mark addresses as
confirmed** (or one by one on the person's page), or ask the people to open Your account and
press **Send a confirmation link**. From the command line: `neopbx users reach --flag
email_unconfirmed`, then `neopbx users confirm-emails --ids ...`. An address confirmed on two
accounts links neither; the Admin home shows those as **N accounts share a confirmed address**
([accounts.md](accounts.md#e-mail-addresses)).

## Directory accounts whose entry is gone (migration 0051)

A directory account whose entry the directory no longer has, or Active Directory marks disabled,
can no longer sign in with a passkey, and the server disables it within 30 minutes, which ends its
sessions and stops its API tokens. It enables it again when the entry is back; an entry that was
deleted and made again may be another person's, so that account comes back with its passkeys,
API tokens and second factor ended. Nothing is
disabled while the directory cannot be reached, or when it says too many entries are gone at once
([identity.md](identity.md#accounts)). Giving a directory account another entry
(`forget-directory-entry`) and a provider's link now also reset the extension's voicemail PIN and
PIN for shared phones; the people affected are told by mail, and the admins hear which desk phones
kept working.
