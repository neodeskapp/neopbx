## users

Accounts: create, change, disable, delete, and their system role.

### neopbx users add-person

Add a person with their extension, desk phone and voicemail in one step.

What Add a person in the console makes, all or nothing: the account (as users create), with --extension its extension, a desk phone on it and its voicemail box. A number that is taken or outside the department's range makes nothing. A desk phone needs device.edit, switching voicemail off needs voicemail.edit.

```sh
neopbx users add-person --username USERNAME [flags]
```

| Flag | What it is |
|---|---|
| `--username USERNAME` | the sign-in name (required) |
| `--department-id DEPARTMENT_ID` | the department (default: the default department) |
| `--role ROLE` | the role in the department: manager, group_admin, receptionist, user or a custom role's key |
| `--password-stdin` | read the password from standard input (its first line), so it stays out of the command line |
| `--password-fd N` | read the password from the open file descriptor N, 3 or higher (its first line) |
| `--password PASSWORD` | the first password; prefer --password-stdin |
| `--email EMAIL` | the mail address |
| `--first-name FIRST_NAME` | the first name |
| `--last-name LAST_NAME` | the last name |
| `--language LANGUAGE` | the language code (de, en) |
| `--time-zone TIME_ZONE` | the time zone (Europe/Berlin) |
| `--send-mail` | mail the password link to the account's address (default true) |
| `--extension JSON` | the extension as JSON: number, and desk_phone (true adds a desk phone), desk_phone_name, voicemail (false switches the box off) |

Needs the permission account.create; changes something, so the token needs read and write access; changes who may do what; the answer holds secrets. Calls `POST /api/people`.

```sh
neopbx users add-person --username lena --first-name Lena --department-id 2 --extension '{"number":"205","desk_phone":true}'
```

### neopbx users app-invitations

List an account's app invitations, open ones first.

```sh
neopbx users app-invitations <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the account's id |

Needs the permission account.view; only reads. Calls `GET /api/users/{id}/app-invitations`.

### neopbx users app-invite

Invite a person to set up the phone app.

Only for an account that never signed in and has no password or passkey. The link works once, in the phone app's scanner or in a browser to choose the password, for 24 hours or the --hours you choose (1, 24, 72 or 168); the account's open invitation ends. On a terminal the command also draws the QR code. With --send-mail the link also goes to the account's address.

```sh
neopbx users app-invite <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the account's id, from neopbx users list |

| Flag | What it is |
|---|---|
| `--hours N` | how long it works: 1, 24, 72 or 168 hours |
| `--send-mail` | mail the link to the account's address |

Needs the permission account.edit; changes something, so the token needs read and write access; changes who may do what; the answer holds secrets. Calls `POST /api/users/{id}/app-invitations`.

```sh
neopbx users app-invite 15
neopbx users app-invite 15 --hours 72 --send-mail
```

### neopbx users app-sessions

List an account’s app sessions.

```sh
neopbx users app-sessions <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the id |

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission account.sessions; only reads. Calls `GET /api/users/{id}/app-sessions`.

### neopbx users avatar

Download an account's profile picture, a JPEG or PNG square (use --output).

```sh
neopbx users avatar <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the account's id, from neopbx users list |

| Flag | What it is |
|---|---|
| `--size small\|large` | small (96 pixels) or large (up to 512, the default) |

Needs a signed-in account; only reads. Calls `GET /api/users/{id}/avatar`.

```sh
neopbx users avatar 15 --output anna.jpg
neopbx users avatar 15 --size small --output anna-small.jpg
```

### neopbx users avatars

List the accounts with a profile picture whose name you see, with their extension numbers.

```sh
neopbx users avatars [flags]
```

Needs a signed-in account; only reads. Calls `GET /api/users/avatars`.

```sh
neopbx users avatars
```

### neopbx users confirm-emails

Mark the addresses of many accounts as confirmed at once.

Only after you checked that each address is its person's: a confirmed address can link the account to a sign-in provider. Each account must be one you may manage, never your own and never an owner, with an address no other account has as a confirmed one; the others are listed as skipped with the reason. Each confirmation is audited. Find the accounts with neopbx users reach --flag email_unconfirmed.

```sh
neopbx users confirm-emails --ids A,B [flags]
```

| Flag | What it is |
|---|---|
| `--ids A,B` | the accounts' ids, from neopbx users reach --flag email_unconfirmed (required) |

Needs the permission account.edit; changes something, so the token needs read and write access; changes who may do what. Calls `POST /api/users/email-confirmations`.

```sh
neopbx users confirm-emails --ids 14,15,22
```

### neopbx users create

Add an account to a department with a role.

Without --password the answer holds a one-time link (72 hours) with which the person sets a password. When the server can send mail and the account has an address, the link also goes there by mail (mail_queued); --send-mail=false only answers it. The password takes 8 to 128 characters. You may give only roles below your own rank.

```sh
neopbx users create --username USERNAME [flags]
```

| Flag | What it is |
|---|---|
| `--username USERNAME` | the sign-in name (required) |
| `--department-id DEPARTMENT_ID` | the department (default: the default department) |
| `--role ROLE` | the role in the department: manager, group_admin, receptionist, user or a custom role's key |
| `--password-stdin` | read the password from standard input (its first line), so it stays out of the command line |
| `--password-fd N` | read the password from the open file descriptor N, 3 or higher (its first line) |
| `--password PASSWORD` | the first password; prefer --password-stdin |
| `--email EMAIL` | the mail address |
| `--first-name FIRST_NAME` | the first name |
| `--last-name LAST_NAME` | the last name |
| `--language LANGUAGE` | the language code (de, en) |
| `--time-zone TIME_ZONE` | the time zone (Europe/Berlin) |
| `--send-mail` | mail the password link to the account's address (default true) |

Needs the permission account.create; changes something, so the token needs read and write access; changes who may do what; the answer holds secrets. Calls `POST /api/users`.

```sh
neopbx users create --username anna --department-id 2 --role user --email anna@example.com
printf '%s\n' "$PASSWORD" | neopbx users create --username ben --role manager --password-stdin
```

### neopbx users delete

Delete an account for good.

Its sessions and tokens end with it. The last active owner cannot be deleted.

```sh
neopbx users delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the account's id, from neopbx users list |

Needs the permission account.delete; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; changes who may do what. Calls `DELETE /api/users/{id}`.

```sh
neopbx users delete 15 --yes
```

### neopbx users disable

Disable an account: it cannot sign in, its sessions end and its tokens are refused.

```sh
neopbx users disable <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the account's id, from neopbx users list |

Needs the permission account.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; changes who may do what. Calls `POST /api/users/{id}/disable`.

```sh
neopbx users disable 15 --yes
```

### neopbx users enable

Enable a disabled account again.

```sh
neopbx users enable <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the account's id, from neopbx users list |

Needs the permission account.edit; changes something, so the token needs read and write access; changes who may do what. Calls `POST /api/users/{id}/enable`.

```sh
neopbx users enable 15
```

### neopbx users list

List the accounts you may see, with their status and system role.

```sh
neopbx users list [flags]
```

| Flag | What it is |
|---|---|
| `--search SEARCH` | only accounts whose username, name or mail address holds this |
| `--status active\|disabled` | only active or disabled accounts |
| `--department-id DEPARTMENT_ID` | only members of this department |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission account.view; only reads. Calls `GET /api/users`.

```sh
neopbx users list --search anna
neopbx users list --department-id 2 --all --value username
```

### neopbx users password-link

Make a one-time link with which the account sets a new password.

The link works once, for 72 hours; older links of the account end. With --send-mail it also goes to the account's address by mail; else pass it on.

```sh
neopbx users password-link <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the account's id, from neopbx users list |

| Flag | What it is |
|---|---|
| `--send-mail` | mail the link to the account's address |

Needs the permission account.edit; changes something, so the token needs read and write access; changes who may do what; the answer holds secrets. Calls `POST /api/users/{id}/password-link`.

```sh
neopbx users password-link 15 --value url
neopbx users password-link 15 --send-mail
```

### neopbx users reach

List the people you may see with their extension and whether calls reach them now.

reach is reachable (a device is registered), unreachable (none is), no_device, no_extension, extension_off, disabled or unknown (you may not see the devices, or the server has no connection to Asterisk). Each part shows only what the separate commands would show you.

```sh
neopbx users reach [flags]
```

| Flag | What it is |
|---|---|
| `--search SEARCH` | only people whose name, username, mail address, extension or direct number holds this |
| `--department-id DEPARTMENT_ID` | only members of this department |
| `--status active\|disabled` | only active or disabled accounts |
| `--reach reachable\|unreachable\|no_device` | only people with this reach |
| `--flag email_unconfirmed\|email_duplicate\|directory_entry_gone\|directory_unchecked` | only accounts with this flag: an address nobody confirmed, an address confirmed on several accounts, a directory account disabled because its entry is gone, or one whose entry could not be checked for a while |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission account.view; only reads. Calls `GET /api/people`.

```sh
neopbx users reach --reach unreachable
neopbx users reach --reach no_device --all --value user.username
```

### neopbx users reach-show

Show one person with their extension, devices and whether calls reach them now.

```sh
neopbx users reach-show <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the account's id, from neopbx users list |

Needs the permission account.view; only reads. Calls `GET /api/people/{id}`.

```sh
neopbx users reach-show 15
```

### neopbx users remove-app-session

Remove one of an account's app sessions.

```sh
neopbx users remove-app-session <id> <session_id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the id |
| `<session_id>` | the session id |

Needs the permission account.sessions; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; changes who may do what. Calls `DELETE /api/users/{id}/app-sessions/{session_id}`.

### neopbx users remove-avatar

Remove an account's profile picture; the initials show again.

A picture from the sign-in provider or the directory is not taken again until it changes there.

```sh
neopbx users remove-avatar <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the account's id, from neopbx users list |

Needs the permission account.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/users/{id}/avatar`.

```sh
neopbx users remove-avatar 15 --yes
```

### neopbx users set-avatar

Set an account's profile picture from a JPEG, PNG, WebP or GIF file of up to 8 MiB.

The server cuts the middle square and keeps its own copy without the file's metadata. It wins over the picture from the sign-in provider or the directory until it is removed.

```sh
neopbx users set-avatar <id> --file PATH [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the account's id, from neopbx users list |

| Flag | What it is |
|---|---|
| `--file PATH` | the file to upload |

Needs the permission account.edit; changes something, so the token needs read and write access. Calls `PUT /api/users/{id}/avatar`.

```sh
neopbx users set-avatar 15 --file anna.jpg
```

### neopbx users show

Show one account with its departments and roles.

```sh
neopbx users show <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the account's id, from neopbx users list |

Needs the permission account.view; only reads. Calls `GET /api/users/{id}`.

```sh
neopbx users show 15
```

### neopbx users system-role

Give an account a system role, valid in every department, or take it away.

Only the owner may. An empty role takes it away; the last owner keeps the owner role.

```sh
neopbx users system-role <id> --role ROLE [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the account's id, from neopbx users list |

| Flag | What it is |
|---|---|
| `--role ROLE` | owner, system_admin, a custom role on system_admin, or "" to take it away (required) |

Needs the permission role.assign; changes something, so the token needs read and write access; changes who may do what. Calls `PUT /api/users/{id}/system-role`.

```sh
neopbx users system-role 15 --role system_admin
neopbx users system-role 15 --role ""
```

### neopbx users update

Change an account's profile. Give only what changes.

Roles change with neopbx departments member-set and neopbx users system-role.

```sh
neopbx users update <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the account's id, from neopbx users list |

| Flag | What it is |
|---|---|
| `--email EMAIL` | the mail address |
| `--email-confirmed` | vouch that the account's address is its own (true) or take that back (false); an address set here is confirmed anyway |
| `--first-name FIRST_NAME` | the first name |
| `--last-name LAST_NAME` | the last name |
| `--language LANGUAGE` | the language code (de, en) |
| `--time-zone TIME_ZONE` | the time zone (Europe/Berlin) |
| `--formats FORMATS` | the locale for dates and numbers (de-DE) |
| `--clock 12\|24` | 12 or 24 hours |

Needs the permission account.edit; changes something, so the token needs read and write access. Calls `PATCH /api/users/{id}`.

```sh
neopbx users update 15 --last-name Meyer
neopbx users update 15 --language de --time-zone Europe/Berlin
neopbx users update 15 --email-confirmed=true
```

### neopbx users withdraw-app-invitation

Withdraw an open app invitation so its code stops working.

```sh
neopbx users withdraw-app-invitation <id> <invitation_id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the account's id |
| `<invitation_id>` | the invitation's id, from neopbx users app-invitations |

Needs the permission account.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; changes who may do what. Calls `DELETE /api/users/{id}/app-invitations/{invitation_id}`.
