# The neopbx command line

The command line of NeoPBX: every action of the API, with an API token.

```sh
neopbx <group> <action> [arguments] [flags]
neopbx <group> --help
neopbx login --url https://pbx.example.com
```

The command line is the server binary under the name `neopbx`; `neopbx-server cli` works too. Sign in once with an API token. Make one in the console: account menu, API tokens. A token can do only what its permissions and its account allow, and a read-only token only reads. `neopbx login` keeps the address and the token in neopbx/config.json in your config folder, readable by you only.

## Groups

| Group | What it is for | Commands |
|---|---|---|
| [account](account.md) | You: the account the token acts as. | 5 |
| [api-tokens](api-tokens.md) | API tokens for scripts, this command line and AI agents. | 3 |
| [audit](audit.md) | The audit log: who changed what, when and from where. | 1 |
| [call-flows](call-flows.md) | Call flows: voice applications built from components, with drafts, versions and test runs. | 21 |
| [certificates](certificates.md) | The server's certificate for HTTPS and SIP over TLS: its source, uploads and Let's Encrypt. | 6 |
| [departments](departments.md) | Departments and their members, with each member's role. | 10 |
| [ldap](ldap.md) | Sign-in with the password of an LDAP directory or Active Directory: its settings and a connection test. | 3 |
| [notifications](notifications.md) | The notifications of the account the token acts as. | 3 |
| [oidc](oidc.md) | Sign-in through OpenID Connect identity providers: the providers and their settings. | 10 |
| [panel-access](panel-access.md) | Which console sections a role or an account may read or change. | 4 |
| [pbx](pbx.md) | Asterisk under the server: the link's state, writing its configuration and restarting it. | 4 |
| [roles](roles.md) | Built-in and custom roles with their permissions. | 7 |
| [server](server.md) | The server itself: whether it runs, its version, its API description, its languages and its metrics. | 7 |
| [sessions](sessions.md) | Console sign-ins: the browsers an account is signed in on. | 4 |
| [settings](settings.md) | Server settings: general, network for calls, appearance, sign-in. | 17 |
| [users](users.md) | Accounts: create, change, disable, delete, and their system role. | 20 |
| [backups](backups.md) | Backups of the whole server: make, download, restore and delete them, their schedule and the targets they are copied to. | 15 |
| [phones](phones.md) | Desk phones: provisioning, keys, resync and reboot, the fetch log, models and vendors. | 22 |
| [prompt-sets](prompt-sets.md) | Prompt sets: recordings admins upload that take the place of the sound packs' prompts. | 5 |
| [prompts](prompts.md) | What the phone system says: the prompt catalogue, the sound packs and the recordings of each prompt set. | 8 |
| [extensions](extensions.md) | Extensions: the internal numbers of people, with their departments and accounts. | 7 |
| [devices](devices.md) | Devices of extensions: phones, web callers and apps, each with its own SIP login. | 11 |
| [numbers](numbers.md) | The number space: which internal numbers are taken and which are free. | 4 |
| [trunks](trunks.md) | Trunks to providers, the provider templates they are made from, and the departments that may use them. | 13 |
| [dids](dids.md) | DIDs: the providers' numbers that reach the server, and where their calls go. | 8 |
| [call-rules](call-rules.md) | Inbound and outbound rules, blocked numbers and refused ranges, with the dry run of a number. | 19 |
| [emergency](emergency.md) | The emergency route and the calling settings: country, area code, journal retention. | 7 |
| [calls](calls.md) | The call journal, the calls up now, and making, holding, transferring, merging and ending calls. | 18 |
| [queues](queues.md) | Call queues: callers wait with music while agents are offered their calls. | 18 |
| [security](security.md) | Attack protection: blocked and allowed addresses, the thresholds of automatic blocks, address feeds, the security events, the password rules and the limits of outside calls. | 22 |
| [ring-groups](ring-groups.md) | Ring groups: a number that rings its members by a strategy. | 5 |
| [paging-groups](paging-groups.md) | Paging groups: a number that speaks through its members' phones, one way. | 5 |
| [intercom](intercom.md) | Intercom: the code that calls an extension and lets it answer by itself. | 2 |
| [statuses](statuses.md) | Statuses of extensions: available, away, do not disturb and two of your own, with a message and an end. | 6 |
| [forwarding](forwarding.md) | Where an extension's calls go per status on no answer, busy and not registered, its exceptions and its status schedule. | 9 |
| [dial-codes](dial-codes.md) | The dial codes phones use to start features, such as *32 for do not disturb. | 2 |
| [presence](presence.md) | BLF and presence: what extensions are doing right now. | 2 |
| [office-hours](office-hours.md) | Office hours: weekly hours, breaks, holidays and public holiday sets, opened or closed by hand. | 10 |
| [ivr-menus](ivr-menus.md) | Digital receptionists: IVR menus with greetings, keys and office hours. | 8 |
| [parking](parking.md) | Shared parking slots, the calls parked on them, and parking and retrieving calls. | 9 |
| [conferences](conferences.md) | Audio conference rooms, who is in them, and the moderator's actions. | 12 |
| [hot-desking](hot-desking.md) | Shared desk phones people log in at with a dial code and their PIN. | 10 |
| [phonebook](phonebook.md) | The personal and the company phonebooks: people and companies outside the phone system. | 8 |
| [webcaller](webcaller.md) | The web caller: what it offers you, the browsers that get your calls by push, and the push settings. | 7 |
| [my-devices](my-devices.md) | Your own devices: the browsers, desktop apps and phone apps you call from, and the desk phones of your extension. | 3 |
| [my-calls](my-calls.md) | Your live calls on all your devices, and moving one to another device of yours. | 6 |
| [recordings](recordings.md) | Call recordings: list, play, download and delete them, and the recording settings. | 7 |
| [recording-rules](recording-rules.md) | Recording rules: which calls are recorded, with announcement, control and retention. | 5 |
| [speech](speech.md) | Transcripts, summaries and the speech engines: the local engine and an OpenAI-compatible service. | 15 |
| [voicemail](voicemail.md) | Voicemail: boxes, messages, greetings and the settings. | 23 |
| [meetings](meetings.md) | Video meetings: your meetings and personal room, their participants, recordings and settings. | 19 |
| [webhooks](webhooks.md) | Webhooks: signed HTTP deliveries of events to other systems, and their delivery log. | 10 |
| [events](events.md) | The catalogue of events that webhooks and the API's events socket send. | 1 |
| [route-points](route-points.md) | Route points: numbers whose calls an application decides through the call control API. | 8 |
| [monitor](monitor.md) | Listen, whisper and barge: a supervisor joins a live call. | 6 |
| [supervisor](supervisor.md) | The live queue monitor: queues, their agents and who waits. | 5 |
| [wallboards](wallboards.md) | Wallboards of queues and their kiosk links. | 8 |
| [switchboard](switchboard.md) | The receptionist's view: extensions, their calls and the calls that wait. | 1 |
| [bridges](bridges.md) | Bridges to other phone systems: pairing codes, the prefix to dial, what calls from there reach, their state. | 9 |
| [sites](sites.md) | Remote sites whose phones reach the server through a gateway: pairing codes, devices, the tunnel's state. | 12 |
| [media](media.md) | Media settings: codecs, SRTP, TLS, DTMF and NAT per device kind, for trunks and per device or trunk; STUN, TURN and the tone zone. | 8 |
| [music](music.md) | Music on hold: classes, their files, how they play, and the class of each department. | 11 |
| [fax](fax.md) | Fax: boxes, faxes received and sent, fax detection and the settings. | 25 |
| [reports](reports.md) | Reports over the calls, queues, agents, groups, trunks and the audit log, as tables, CSV and PDF. | 4 |
| [report-schedules](report-schedules.md) | Reports mailed on a schedule as CSV or PDF, and their runs. | 7 |
| [event-log](event-log.md) | The server's event log and how long the logs are kept. | 5 |
| [chat](chat.md) | Team chat, conversations with people outside the company, SMS numbers, quick replies and the chat settings. | 40 |
| [lookup](lookup.md) | Lookup providers: the systems the server asks who a number belongs to, NeoDesk first. | 10 |
| [live-chat](live-chat.md) | The live chat widget on websites: widgets, their embed code, visitors and department visitor blocks. | 14 |
| [updates](updates.md) | Updates of the server: what is available, installing a signed release, the channel. | 7 |
| [storage](storage.md) | What the server keeps on disk, how long, and how full the disks are. | 4 |
| [alerts](alerts.md) | System notifications: which events of the event log are mailed to the admins. | 3 |
| [mail-templates](mail-templates.md) | The texts of the mails the server sends, per mail and language. | 5 |
| [standby](standby.md) | The standby server: the role, the settings, a sync and a takeover. | 4 |
| [discord](discord.md) | Discord voice channels callers can dial: the bots, the channels and who may call in. | 15 |

## Commands of the command line itself

| Command | What it does |
|---|---|
| `neopbx api` | Send any request to the server's API: neopbx api GET /api/health |
| `neopbx completion` | Print a shell completion script: bash, zsh or fish |
| `neopbx config` | Show where the settings come from (never the token) |
| `neopbx describe` | Print every command with its arguments and permissions, as JSON or Markdown |
| `neopbx help` | Show help for a group or command: neopbx help server health |
| `neopbx local` | Run a command of the server binary on this machine (migrate, config check, ...) |
| `neopbx login` | Save the server's address and an API token for the next commands |
| `neopbx logout` | Forget the saved token (--revoke also revokes it on the server) |
| `neopbx mcp` | Serve the commands as tools to an AI agent over MCP (stdio); read only unless --allow-writes |
| `neopbx version` | Print this command line's version (the server's: neopbx server health) |
| `neopbx whoami` | Show the account and the token the commands use |

## Flags for every command

| Flag | What it does |
|---|---|
| `--url URL` | the server's address (or NEOPBX_URL) |
| `--token-file FILE` | read the API token from a file (or NEOPBX_TOKEN) |
| `--token TOKEN` | the API token; it shows in the process list, so prefer NEOPBX_TOKEN or the config file |
| `--config FILE` | the config file (or NEOPBX_CONFIG); default neopbx/config.json in the user's config folder |
| `--json` | print the server's answer as JSON |
| `--value FIELD` | print only this field of the answer, one line per row, for scripts; repeat for more fields, separated by a tab |
| `-o, --output FILE` | save the answer to a file (downloads) |
| `--limit N` | for a list: how many rows one page holds |
| `--offset N` | for a list: how many rows to skip |
| `--all` | for a list: read every page from --offset on |
| `-q key=value` | add a query parameter; repeat for more |
| `-f key=value` | add a text field to the request body |
| `-F key=json` | add a JSON value to the request body: a number, true or false, a list |
| `--data JSON` | the whole request body, or @file.json |
| `--file PATH` | the file to upload, for commands that take one |
| `-y, --yes` | do not ask before deleting or ending something |
| `--insecure` | do not check the server's certificate |
| `--ca-cert FILE` | trust this CA certificate for the server (or NEOPBX_CA_CERT) |
| `--allow-http` | allow plain HTTP to another machine (or NEOPBX_ALLOW_HTTP=1); the token is not encrypted then |
| `--timeout 60s` | how long to wait for an answer |
| `-v, --verbose` | print each request's method, address and status to standard error |
| `-h, --help` | help for the command |

## Environment

| Variable | What it is |
|---|---|
| `NEOPBX_URL` | the server's address |
| `NEOPBX_TOKEN` | the API token |
| `NEOPBX_CONFIG` | the config file |
| `NEOPBX_CA_CERT` | a CA certificate to trust for the server |
| `NEOPBX_ALLOW_HTTP` | 1 allows plain HTTP to another machine |

## Exit codes

| Code | Meaning |
|---|---|
| 0 | done |
| 1 | the server said no for another reason, or something unexpected went wrong |
| 2 | wrong command, argument or flag |
| 3 | no token, or the token was refused (HTTP 401) |
| 4 | the account or the token may not do this (HTTP 403) |
| 5 | nothing has that id or address (HTTP 404) |
| 6 | the server refused the input or it clashes with what is there (HTTP 400, 409, 413, 422) |
| 7 | too many requests, try again later (HTTP 429) |
| 8 | the server failed (HTTP 5xx) |
| 9 | the server could not be reached, or its certificate was refused |
| 10 | the config file cannot be used |

## AI agents

`neopbx mcp` serves the commands as MCP tools over standard input and output. It offers only the commands that read, without those that show secrets or run something, unless you allow more. Commands that delete, run something or change who may do what wait for your yes. Give the agent a token of its own with only the permissions it needs.

The routes the command line leaves out are in [excluded.md](excluded.md).
