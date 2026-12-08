# NeoPBX console, Rail

Phone, Supervisor and Admin sit on a slim rail at the left edge so switching areas takes one click and never hides where you are. Next to the rail, each area lists its entries as a short flat list of words with nothing nested, while related sections live as tabs under the page title. Forms keep a fixed reading width and lists use the full width; on a phone screen the rail moves to a bottom bar and the entry list opens as a sheet.

`tokens.css` extends Quiet's tokens (`../quiet/tokens.json`) for the console shell.

## Menu tree and addresses

```
Rail (hidden when the signed-in role has only one area)
├── Phone (/phone, Quiet web caller plus personal console pages)
│   ├── Phone (/phone, dial pad, recent, team, chat, voicemail, contacts, settings)
│   ├── Chat (/phone/chat/manage, full console chat with group rename, members and read receipts)
│   ├── Meetings (/phone/meetings)
│   ├── My queues (/phone/queues)
│   ├── Status and forwarding (/phone/status)
│   ├── Voicemail settings (/phone/voicemail/manage)
│   ├── Fax (/phone/fax)
│   ├── Recordings (/phone/recordings)
│   ├── Transcripts (/phone/transcripts)
│   ├── Call log (/phone/calls)
│   └── Click to call (/phone/click-to-call)
├── Supervisor (/supervisor)
│   ├── Live (/supervisor/live)
│   │   ├── Live calls (/supervisor/live)
│   │   ├── Queue monitor (/supervisor/live/queues)
│   │   ├── Statuses (/supervisor/live/statuses)
│   │   ├── Switchboard (/supervisor/live/switchboard)
│   │   └── Parking (/supervisor/live/parking)
│   ├── Wallboard (/supervisor/wallboard)
│   ├── Calls (/supervisor/calls)
│   │   ├── Call log (/supervisor/calls)
│   │   ├── Recordings (/supervisor/calls/recordings)
│   │   ├── Transcripts (/supervisor/calls/transcripts)
│   │   └── Faxes (/supervisor/calls/faxes)
│   └── Reports (/supervisor/reports)
├── Admin (/admin)
│   ├── Home (/admin)
│   ├── People (/admin/people)
│   │   ├── People (/admin/people, a person's page /admin/people/users/<id>)
│   │   ├── Departments (/admin/people/departments)
│   │   ├── Roles (/admin/people/roles)
│   │   └── Phonebook (/admin/people/phonebook)
│   ├── Incoming calls (/admin/incoming-calls)
│   │   ├── Numbers (/admin/incoming-calls)
│   │   ├── Office hours (/admin/incoming-calls/office-hours)
│   │   ├── Menus (/admin/incoming-calls/menus)
│   │   ├── Ring groups (/admin/incoming-calls/ring-groups)
│   │   ├── Queues (/admin/incoming-calls/queues)
│   │   ├── Call flows (/admin/incoming-calls/call-flows)
│   │   ├── Announcements and music (/admin/incoming-calls/announcements)
│   │   ├── Shared voicemail (/admin/incoming-calls/voicemail)
│   │   └── Fax numbers (/admin/incoming-calls/fax)
│   ├── Lines (/admin/lines)
│   │   ├── Providers (/admin/lines)
│   │   ├── Outgoing rules (/admin/lines/outgoing-rules)
│   │   ├── Emergency calls (/admin/lines/emergency)
│   │   ├── Sites (/admin/lines/sites)
│   │   └── Links (/admin/lines/links)
│   ├── Devices (/admin/devices)
│   │   ├── Desk phones (/admin/devices)
│   │   ├── Rooms and doors (/admin/devices/rooms, extensions of no person and the number plan)
│   │   ├── Hot desking (/admin/devices/hot-desking)
│   │   ├── Paging (/admin/devices/paging)
│   │   ├── Parking slots (/admin/devices/parking)
│   │   └── Conference rooms (/admin/devices/conferences)
│   ├── Messaging (/admin/messaging)
│   │   ├── Team chat (/admin/messaging)
│   │   ├── Live chat (/admin/messaging/live-chat)
│   │   ├── SMS (/admin/messaging/sms)
│   │   └── Meetings (/admin/messaging/meetings)
│   └── Settings (/admin/settings, vertical side list of eight sections)
│       ├── Server (/admin/settings/server, /appearance, /calling)
│       ├── Network and certificates (/admin/settings/network, /media, /certificates, /phone-engine)
│       ├── Sign-in and security (/admin/settings/security, /sso, /directory, /protection)
│       ├── Mail and fax (/admin/settings/mail, /fax)
│       ├── Recording and speech (/admin/settings/recording, /rules, /speech)
│       ├── Backup and updates (/admin/settings/backup, /system)
│       ├── Integrations and API (/admin/settings/integrations, /lookup, /tokens, /api, /click-to-call)
│       └── Logs (/admin/settings/logs, /events)
├── Help (rail bottom: Docs, keyboard shortcuts, version)
└── Account (rail bottom: status, Your account, theme, language, accessibility, sign out)
```

Entries whose pages are merged into one place in later rebuild steps use temporary plain-word tabs under the page title (for example Live calls, Queue monitor, Statuses, Switchboard and Parking under Live; Call log, Recordings, Transcripts and Faxes under Calls; Sites and Links under Lines).

## Rules for builders

- Structure: keep the rail to at most three areas (Phone, Supervisor, Admin). Hide areas the signed-in role cannot open; hide the rail altogether when the user has only one area. Never add collapsing groups, chevrons or "show more" to the flat entry list.
- Tabs and settings: sub-pages of an entry go into one horizontal tab row under the page title, hidden when only one tab is visible. Settings uses its own vertical side list next to the content column, aligned flush with the Settings heading, and collapses to a native select on narrow screens.
- Column widths: forms and detail pages stay within 720 px so labels and inputs never stretch across wide screens. Lists and the Supervisor Live board use the full content width.
- Colour: ink on the background with 1 px hairlines by default. Blue is only for links and the one primary action on a page. Lime is only for calling, picking up, active call accents and Available dots. Red is only for destructive actions, outages and recording dots. Amber is only for warnings and unreachable states. Keep WCAG AA in both light and dark themes (dark blue button uses dark text `--np-on-blue`).
- Typography: IBM Plex Sans with tabular lining numerals everywhere; Funnel Display only for page titles and large summary figures; IBM Plex Mono only for copyable hostnames, links and dial codes.
- Density and copy: plain sentence-case words, no Asterisk/trunk/IVR/DID menu labels, no filler captions under headings, no middle dots between attributes, no exclamation marks, no emoji.
- Keyboard and phone: `Ctrl+K` (or `Cmd+K` or `/`) opens search from anywhere, arrow keys and Enter navigate results, `Escape` closes every dialog, drawer and sheet. Below tablet width the rail moves to a bottom bar and the flat entry list opens as a bottom sheet, with 44 px minimum touch targets.
