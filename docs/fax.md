# Fax

NeoPBX receives and sends faxes itself, over T.38 and as audio (G.711). A fax arrives in a fax box,
is kept as PDF, shows in the console and goes out by mail. People send faxes from the console or the
CLI by uploading a PDF or an image; the server turns it into a fax, queues it, retries it and reports
how it went.

Fax works without setup: every person with an extension and every department has a box of their
own, sending needs nothing but a file and a number, and a number takes faxes with one switch.

The code:

| Package | What it is |
|---|---|
| `neopbx-server/fax` | The model, the store, the settings, the queue, mails, retention and the engine resolver |
| `neopbx-server/fax/document` | TIFF, PDF and upload conversion, cover pages, the PDF rasterizer under limits |
| `neopbx-server/fax/ccitt` | The CCITT T.4 (MH, MR) and T.6 (MMR) codings in pure Go |
| `neopbx-server/engine/fax.go`, `engine/faxlisten.go` | Receiving and sending in the call engine; fax detection next to the call and taking a call as a fax |
| `neopbx-server/asterisk/astconf/fax.go` | The dialplan helpers and T.38 on device endpoints |
| `neopbx-server/console/routes/fax` | The API |
| `web-ui/src/routes/(console)/supervisor/calls/faxes`, `web-ui/src/lib/fax`, `web-ui/src/lib/settings/tabs/FaxTab.svelte` | The console pages ([In the console](#in-the-console)) |
| `web-ui/src/lib/caller/Fax*.svelte`, `fax.ts`, `fax.svelte.ts`, `fax-send.svelte.ts` | The web caller's Fax tab at `/phone/fax` |
| `neopbx-server/carriersim` | The carrier simulator's fax peer for the call tests |

## Fax boxes

A fax box has faxes received and sent. It belongs to one of:

| `kind` | Who reads it |
|---|---|
| `user` | The person it belongs to (`user_id`): the person of the extension it was made for. `extension_id` is the extension they have now |
| `department` | Every member of the department |
| `shared` | The accounts in `members` (at most 200; in multi-company mode only accounts of the box's department) |

| Member | What it holds |
|---|---|
| `name`, `department_id` | The name (at most 80 characters) |
| `automatic` | The box the server made for a person or a department (below) |
| `number` | The internal number, reserved in the number space (`calling.Reserve`, kind `fax`); empty for none. Devices and other boxes reach the box on it |
| `fax_number` | The outside number in E.164. Faxes sent from the box carry it as caller ID |
| `station_id` | What the box sends as its own number in the fax protocol (at most 20 digits, `+` and spaces); empty sends `fax_number` |
| `header` | Printed at the top of every sent page (at most 50 plain characters) |
| `mail_to`, `mail_members` | Addresses received faxes go to (at most 10), and whether the people who read the box get them too |

DIDs, inbound rules and IVR keys send calls to a box as the destination kind `fax`.

Who reaches a box (decision P107):

| Box | Read by | Sent from by |
|---|---|---|
| A person's own (`user`) | The person, and `fax.edit` in its department | The person |
| `department`, `shared` | Who reads it, and `fax.view` or `fax.edit` in its department | Who reads it, and `fax.send` together with `fax.view` or `fax.edit` in its department |

`fax.edit` changes boxes and, for a person's box, manages it and helps when a fax fails: it sends a
failed fax again and stops one in the queue. Nobody but the person reads or sends from a person's
box through `fax.view` or `fax.send`; an assistant who reads someone's faxes uses a shared box or the
box's mail addresses. A box the request may not reach answers 404 on every route, and the lists
leave it out. Sending also needs an extension of one's own, whose outbound rules decide whether the
number may be dialled, and for an API token on a box one reads `fax.send`.

Deleting a fax, received or sent, follows the same rule as sending: `fax.edit` in the box's
department, or reading the box. The boxes one reads are a session's to change; an API token deletes
from them only when it holds `fax.send`, so a token made to read faxes deletes none.

A box made by hand (`POST /api/fax/boxes`) needs only a name and who reads it: the kind (default
`department`), the extension of the person it is for, for a box of the kind `user`, or the members
of a shared box.
A person's box goes into their extension's department, any other into the default department unless
one is given; mails go to the people who read it.

### Every person and department has a box

The server makes a box of the kind `user` for every person with an extension and a box of the kind
`department` for every department that has none of that kind yet (`fax.EnsureBoxes`), with
`automatic` set. It does so at its start and once an hour, and before every request that lists or
picks boxes, so a person new to the server finds their own box at their first sign-in. A person or
department that has a box of that kind, made by hand before, gets no second one. An automatic box
takes no internal number; an admin may give it one.

- Its name is the person's (first and last name, else the username) or the department's, and follows
  a rename, until an admin gives it a name of its own; an empty name follows again.
- It is reached like any other box of its kind (the table above).
- It goes with its person or department and cannot be deleted on its own or given to someone else
  (`fax_box_automatic`, 409, for a delete or a change of the kind, the extension or the department).
  A person who moves to another department takes their box with its faxes along. A department that
  is deleted takes its automatic box with it (`access.RegisterDepartmentCleanup`); while that box
  holds faxes the department is not deleted (`department_has_faxes`, 409), since deleting a
  department needs no fax permission and deletes no fax.

A person's box belongs to the person, not to the extension (decision P108):

- When an extension changes hands, the next person starts with an empty box of their own and never
  sees the previous person's faxes.
- The previous person keeps their box and its faxes while their account exists, also without an
  extension: they read it, they cannot send from it (`sendable=true` leaves it out, `extension_id` is
  null, and sending answers `fax_no_extension`), and with another extension it is theirs to send
  from again. A fax of theirs in the queue fails with `no_extension` while they have none; one of a
  person who only changed extension goes out with the new one.
- Deleting an extension deletes no fax. The box and its faxes go when the account is deleted
  (`lifecycle.RegisterDeleteCleanup`, `fax_box.deleted` with the reason `account_deleted`), boxes
  made by hand too.

Migration 0063 adds the boxes to an install from before and gives each person's box made before the
person its extension has (`account_id`), so who reads it does not change. It turns listening on for
no number and moves no number to another box.

## Receiving

The engine resolves a call to a box and runs `FaxReceive` (`engine/fax.go`). ReceiveFAX and SendFAX
are dialplan applications of res_fax that ARI cannot run, so the engine answers the call, sets the
settings as channel variables and continues the channel into the helper context
`neopbx-fax-receive`:

```
NPBX_FAX_FILE       <spool>/fax/<token>.tif
NPBX_FAX_OPTIONS    f (fallback to audio), z when T.38 is on, F when it is off
NPBX_FAX_ECM        yes or no
NPBX_FAX_MINRATE    2400 to 14400
NPBX_FAX_MAXRATE    2400 to 14400
NPBX_FAX_STATIONID  the box's station ID
NPBX_FAX_HEADER     the box's header
```

The helper sets `FAXOPT(ecm)`, `minrate`, `maxrate`, `localstationid` and `headerinfo`, runs
`ReceiveFAX` and copies the result into `NPBX_FAX_STATUS`, `NPBX_FAX_ERROR`, `NPBX_FAX_PAGES`,
`NPBX_FAX_RATE`, `NPBX_FAX_REMOTE`, `NPBX_FAX_ECM_USED` and `NPBX_FAX_MODE`, then returns into
Stasis with the argument `fax-done`. A hangup handler sets the same variables when the caller hangs
up during the fax; the engine keeps the call open for up to three seconds after the hangup to read
them (`faxGoneWait`), so a fax that ended early still reports its pages.

The engine reads the variables through the port and hands `engine.FaxResult` to the fax service,
which reads the TIFF from Asterisk's spool, converts it to PDF, stores it in the media folder, writes
the row and removes the spool file. A fax with pages but an error is kept as `received` with the
error `incomplete`; one without pages is `failed` with `no_pages`. The audit log gets
`fax.received` or `fax.receive_failed` from the system.

The call is a segment of kind `fax` in the call journal, with the box as target.

### Converting received faxes

Received TIFFs are converted in pure Go (`document.ReadTIFF`, `fax/ccitt`), not with an outside
tool. The file comes from whoever called, so the reader treats it as hostile: it reads only the
codings fax machines use (uncompressed, CCITT RLE, MH, MR and MMR, one sample per pixel), checks every offset and count against
the file, and stops at 64 MiB, 200 pages and 4864 × 6000 pixels a page (`ReceiveLimits`). The CCITT
decoder caps width and rows and gives up after 64 broken rows. Pages are written into the PDF as
bilevel images with Flate, the fine and normal resolutions scaled to the right height.

## Printing to fax from the desktop

The desktop app brings a printer named NeoPBX Fax: a print from any program opens a window with
the pages and sends them through `POST /api/faxes` as one TIFF of fax pages, from a box the person
may send from (`GET /api/fax/boxes?sendable=true`). What each system needs, the window and the
tests are in [desktop-fax.md](desktop-fax.md).

## Fax detection

A voice number can listen for fax machines, so one number takes calls and faxes. Detection is set
on an entered number (a DID) or on a line.

- **A number** (`GET /api/fax/detection`, `PUT/DELETE /api/fax/detection/{did}`): its calls are
  listened to, and calls without a fax go to the number's own destination. `PUT` without `box_id`
  picks the box: the person's own box when the number leads straight to a person (its destination
  is an extension with a person), else the box of the number's department. The answer names the
  box. A picked box follows the number: when its extension changes hands, or it comes to lead to
  someone else or nobody, the server picks again in the same transaction (`fax.FollowNumbers`), so
  the faxes go to whom the number leads to now. A fax being received keeps the box it started in.
  A box an admin chose stays. Choosing a box needs one the request reaches (above); the switch
  without a box may pick the person's own box without the request reading it, since it only sends
  the person's faxes to the person.
- **A line** (`GET /api/fax/detection/lines`, `PUT/DELETE /api/fax/detection/lines/{trunk}`): the
  line's calls for a number that matches no entered number are listened to, and calls without a
  fax go to the line's default destination. This is for a line with no numbers entered, a number
  block whose numbers are not all entered, or a provider whose called number never matches one. A
  number of the line keeps its own detection or none: the line's detection applies only where no
  entered number does.

### Listening next to the call

The listening never holds a call up. A call for a number or line that listens is answered when it
arrives and goes to its destination at once, through the same routing as a call without detection
(office hours, inbound rules and every destination kind: a person, a ring group, a queue, a voice
menu, voicemail, a call flow). The listening runs next to whatever the call does
(`Call.ListenForFax`, `engine/faxlisten.go`):

1. The engine answers the caller's channel and sets `FAXOPT(faxdetect)=cng,<seconds>`. This is the
   engine's first step after it found the destination, before any phone rings.
2. The destination starts as it would without detection: phones ring, the queue takes the caller, a
   menu plays its greeting.
3. When Asterisk hears the calling tone (CNG, 1100 Hz), it sets `FAXEXTEN` on the channel and jumps
   it out of Stasis to the extension `fax` of the trunk context, which hands it back to the engine
   with the argument `fax-detected`. The engine takes the call from its application at the first of
   these events, whatever the call is doing: every other leg stops (phones that ring get a CANCEL
   with `Reason: SIP;cause=200`, so they show no missed call, and their legs end as
   `answered_elsewhere`; a phone that answered in that moment is hung up), the application leaves
   (a queue gives up the caller's place, a menu or an announcement stops), and once the channel is
   back the fax is received into the box.
4. The listening ends when a person answers, when the listening time is over, or when the call
   ends. A person's answer ends it at once, so speech, keys and tones in a conversation never take
   the call. A tone Asterisk heard in the moment before (the command that turns detection off was
   on its way) still takes it.

**The call is answered when it arrives.** Fax detection listens to what the caller sends, and a
caller sends audio only once the call is answered: with detection on, a call that was only in
progress (183 with early media) for ten seconds was never detected, and the same call answered was
detected 0.44 seconds later (against Asterisk 24 and the carrier simulator's fax peer). So the
caller pays from the first second, also for a voice call that nobody answers, and the call log of
the caller's provider shows it as answered.

**What the caller hears** is the destination's own sound, played into the answered call: the
ringing tone while phones ring (the same as after a voice menu), the queue's music and
announcements, the menu's greeting, the voicemail greeting. Since the call is answered, the
caller's network plays nothing of its own when the call fails, so NeoPBX says why before it ends
the call, with the same cause and outcome as without detection:

| The routing ends with | The caller hears |
|---|---|
| Busy, a call to oneself | the busy tone for four seconds |
| Nobody answered and nothing took the call (no voicemail, no forwarding, the ring time is over), or nobody could be reached (no device online) | "The person you are calling is not available. Please try again later." for a person, "Nobody is available to take your call at the moment. Please try again later." for a ring group, queue or any other destination, in the caller's language; the congestion tone when the prompts are missing |
| No route, an unknown number, a failure | the congestion tone for four seconds |

A caller who rings for the voice destination on a number that does not listen gets the network's
own announcement for cause 19 (no answer); the prompt is what NeoPBX has closest to it. The call
log keeps the outcome (`no_answer`, `unavailable`, `busy`, ...), never `answered`. Phones or legs
the destination left in the call (a phone that answered just as the bridge failed) hang up before
the caller hears anything. A destination that already told the caller why the call ends (the
goodbye of a meeting's dial-in) ends it without anything after it. The listening goes on during the tone or the announcement, and the call
ends no earlier than the listening, so a fax machine that calls while the voice destination is busy
or offline still reaches the box. On a line without a default destination the caller hears ringing
while the call listens, then the congestion tone, and the call is refused with the line's cause.

**How long it listens:** from the answer for the setting `detect_seconds` (2 to 15, default 5), and
no longer once a person answers. A calling fax machine sends the tone at once and repeats it every
3.5 seconds (0.5 seconds on, 3 off), and the tests heard it 0.44 to 0.46 seconds after the answer,
so five seconds hear it twice. The time limits how long a call that nobody answers (a queue, a menu)
is listened to, so a tone in hold music or a menu's later minutes cannot take it.

What listening costs a voice call, measured on the same Asterisk with phones of the farm
(`TestAListeningNumberRingsAsFastAsAPlainOne`): the phone got the call 23.6 ms after the caller
dialled a number that listens and 18.0 ms after the caller dialled one that does not (medians of
three calls each). Before, the listening came first and every voice call rang five seconds late.

The listening is a step of the call in the call log (segment `fax_detect`, its target the box),
which runs next to the call's other steps: it starts at the answer, and its result says what ended
it: `fax` for a calling tone, `answered` when a person answered first, `none` when the time ran out
and `hung_up` when the caller hung up first. The console says "Listened for a fax machine" with
"5 s, no fax machine heard" or "2 s, a person answered first". A call that became a fax goes on
with the segment `fax`.

### A detected fax that brings no page is a missed call

When the calling tone takes a call from phones that ring for it, the phones stop as answered
elsewhere and show no missed call, because a fax is no call for a person. When that call then ends
without a received page (the detection was wrong, the fax failed, the caller hung up), the people
whose phones rang would never learn that someone called. So such a call is a missed call for them
after all:

- the listening segment's `detail` is `missed`, and the call log answers `missed_as_fax: true`
  (`GET /api/calls`, `GET /api/calls/{id}`, the webhook `call.record`); the lists can say "Missed
  call, sounded like a fax machine";
- it counts in `GET /api/me/missed-calls` and `GET /api/calls?missed=true` where an unanswered call
  would count: for the extension the call was for (`to_extension_id`);
- the browsers and phone apps that got the ringing call's push get the push of a missed call; the
  fax's own answer does not end that push, its end decides (`FaxDiverted`, `MissedAsFax` on the
  live call).

A fax that arrived with at least one page is no missed call, also when later pages failed, and a
call the detection took before any phone rang (a menu's greeting, a queue with no agent offered, a
line without a default destination) is nobody's missed call. A queue counts such a caller as one of
its calls, as neither answered nor abandoned, and the agents' offers it stopped as no missed offer,
whatever the fax brings: the queue's figures are about callers and agents, and the queue hands the
caller on before the fax's result is known. The call log's `missed_as_fax` is where a wrongly
detected caller shows.

The detection lists answer, for each number and line, what the line's last 20 inbound calls were
for (`last_calls`, `last_calls_matched`, `last_calls_unmatched`). The switch on a number's page
says in one line when none of them reached the number while some were for no entered number, and
the switch on a line's page when they all matched an entered number, so the line never listened. Both mean the called number arrives
somewhere the line does not read, or a number of a block is not entered
([lines.md](lines.md#where-the-called-number-arrives)).

### New numbers

The setting `detect_new_numbers` says which numbers listen from the moment they are entered (through
the API, the console or a range, `fax.NewNumber` in the transaction of the number): `all` (every
one), `direct` (one that leads straight to a person) or `off`. The box is the one the switch without
`box_id` picks, and the audit log names the server (`fax_detection.set` with `new_number`). The
switch of the number turns it off, and it stays off. Numbers entered before are never changed by
the setting. A new server has `all` (decision P104, `fax.DefaultDetectNewNumbers`); a server updated
from before has `off` after migration 0063, so its numbers entered after the update behave as before
until an admin changes the setting.

The answers of a number (`GET/POST /api/dids`, `GET/PATCH /api/dids/{id}`, `POST /api/dids/range`)
carry `fax_detection`: the box it listens into (`box_id`, `box_name`), or null, so a page can say
where the number is that it takes faxes too.

### A person's numbers

`GET/PUT/DELETE /api/users/{id}/fax` (#1300) work on every entered number that leads straight to a
person's extension at once: `PUT` lets all of them listen into the person's own box, `DELETE` stops
them and keeps the box and its faxes, `GET` says for each whether it listens. The numbers need
`number.edit` in their departments, all of them or the request is refused
(`fax_numbers_not_covered`, 403), and the box is one the request may see. A person whose extension is
in no department `number.view` reaches answers 404; one without an extension
`fax_person_no_extension`, one without such a number `fax_no_direct_number` (409). The CLI has them as
`neopbx users fax`, `fax-on` and `fax-off`.

Who may change it:

| Detection on | Seen with | Changed with |
|---|---|---|
| A number | `number.view` in the number's department | `number.edit` in the number's department |
| A line | `number.view` in every department that may use the line | `number.edit` in every department that may use the line |

A line carries the calls of every department it is assigned to, so a department admin of a shared
line cannot send the other departments' faxes into a box of their own: the server refuses with
`fax_line_not_covered` (403). A line assigned to no department (open to every department in
single-company mode, to none in multi-company mode) needs the permission for all departments. The
box is one the person reaches (the table under [Fax boxes](#fax-boxes)); in multi-company mode it must
be of the number's department, or of a department the line is assigned to. The engine checks the
line's departments again on every call, so a box whose department was taken off the line stops
taking its faxes.

## Take as fax

A person who answers a call and hears a fax machine takes it as a fax: `POST /api/calls/{id}/fax`
(`neopbx calls fax <id> --yes`). The other party's fax is received into the person's own fax box,
their box of the kind `user` (the automatic one first), which the server makes when it is missing,
and the person's side of the call ends (`Engine.TakeAsFax`). The fax shows in the box like any
received fax.

- Only a party of the call does it, for their own call: the route takes no extension, and someone
  who is not on the call gets 404 (`call_not_found`), or `call_party_not_found` when they see the
  call but take no part in it.
- The call must be answered and of two (`call_not_answered`, `call_has_three_parties`), and the
  other party must come from outside: another extension's device is no fax machine
  (`call_not_faxable`).
- Every person with an extension has a box of their own. `fax_own_box_missing` (409) is left for an
  extension without a person, which cannot take part in this route.
- The call log keeps the person as the one who answered; their talk segment ends with
  `taken_as_fax` and the `fax` segment follows. The audit log names `call.taken_as_fax` with the
  extension and the box.

A calling fax machine waits only so long for the answering one. The carrier simulator's fax peer
(spandsp) waits 60 seconds from the answer: taken 10, 25, 30, 32, 36, 40 and 50 seconds after the
answer the fax arrived whole, taken 60 seconds after it the fax machine had already given up ("the
call dropped prematurely"; measured twice, on 11 and 12 December 2026). Fax machines that follow
T.30's timer T1 give up after 35 ± 5 seconds, so take a fax within about 30 seconds of the answer.
The test `TestAFaxTakenHalfAMinuteAfterTheAnswerStillArrives` repeats the measurement by hand
([call-tests.md](call-tests.md#slow-call-tests)).

## Fax calls are not recorded

A call becomes a fax when its fax machine is detected, when a person takes it as a fax, and when it
reaches a fax box another way (a number, an inbound rule or a menu key that sends it there). From
that moment (decision P106):

- A recording that runs stops, before the engine hands the call to the fax helper, and what was
  recorded before stays: it is kept and shown like any recording of the same rule, with its
  retention, and transcribed only when that rule transcribes the call. Its segment in the call log
  ends with `fax`. Nothing of the fax itself is in it: the recording stopped before the fax
  started, and its file ends at that moment (with a second to spare for the clocks) also when
  Asterisk stopped the tracks late. A conversation that a person takes as a fax keeps the conversation up to the take.
- A call the detection takes before anyone answered has no recording: call recording starts only
  once two parties talk in the call's bridge, whatever the rule. Voicemail and a call flow's record
  step record the caller's own message, not the call: when the tone takes the call during one, the
  message ends there and follows its own rule (voicemail keeps it like a message whose caller hung
  up; a call flow keeps a message only when the caller hung up).
- No recording starts again, by rule or on demand, and nobody listens in, whispers or barges: the
  sessions that listened in end.
- Hold, resume, transfer, join, merge, recording control and listening in are refused with
  `call_is_fax` (409, "This call is a fax. You can only end it."). Ending it stays possible.

## Sending

`POST /api/faxes` takes a multipart form: `box_id`, `number`, `recipient_name`, `subject`, `cover`,
`note` and `file`. Without `box_id` the fax goes out from the sender's own box. Several `file` parts
(at most 20) become one fax, their pages in the order of the form; the size and page limits count
them together. The server:

1. Checks the box, the sender's extension and the number, and refuses before any dialling, each
   with a reason the sender can act on:

   | Code (422) | The number is |
   |---|---|
   | `fax_recipient_invalid` | no number |
   | `fax_recipient_emergency` | an emergency number |
   | `fax_recipient_help_line` | a help line (decision P86: its number is kept nowhere) |
   | `fax_recipient_own_box` | the box's own internal number |
   | `fax_recipient_internal` | an internal number that is no fax box (an extension, a group, a queue) |
   | `fax_number_not_allowed` | one the sender's outbound rules, call barring, blocked or refused ranges keep them from dialling |
   | `fax_number_unreachable` | one no outbound rule covers, or one that does not exist |

   The last two come from the routing of the sender's extension, run without dialling
   (`Engine.CheckFax`, as for mail to fax); without the phone system running the fax waits in the
   queue as before. The internal number of another box delivers the fax straight into that box
   without a call (`fax.sent_internal`).
2. Converts the upload (`document.FromUpload`): PNG, JPEG, GIF, WebP, BMP and TIFF are decoded in Go,
   scaled to the fax width at fine or normal resolution and dithered to black and white. PDFs are
   drawn by poppler's `pdftoppm` in a child process under limits (below). The file is refused when
   it is larger than the setting (`fax_upload_too_large`, 413), has more pages than the setting or a
   page too large (`fax_upload_too_many_pages`, 413), is no format the server reads
   (`fax_upload_unsupported`, 415) or cannot be read (`fax_upload_corrupt`, 422).
3. Draws the cover page from the template when asked, with the sender's name, company, fax number,
   the recipient, the date, the page count, the subject and the note.
4. Writes `fax.tif` (MH, the coding every fax machine reads) and `fax.pdf` into the media folder and
   queues the row with status `queued` (`fax.queued`).

Two uploads are turned into pages at a time; another waits up to 30 seconds for its turn and is then
refused with `fax_busy` (503, `Retry-After`); the preview waits for the same turn. A person sends at
most `max_faxes_per_10_minutes` faxes (30 by default) in 10 minutes from the console or the API
(`fax_rate_limited`, 429, `Retry-After`); mail to fax has its own limit. Both are counted in the
server's memory, so a restart starts them afresh.

The queue runs two faxes at a time. Before each try it checks that the sender may still send from
the box: their account is active, and they read the box or, for a department or shared box, hold
`fax.send` with `fax.view` or `fax.edit` in its department. A fax whose sender was disabled or lost the box since fails with
`sender_left` and no call is made. Otherwise the engine places the call over the sender's outbound
rules (`Engine.SendFax`), exactly as a call from the sender's extension would go: the rules, the
trunks' failover, the barring and blocked numbers apply.

What the fax goes out as is the box's where it has a value, else worked out at each try, so a
changed number or company name is followed:

| | From |
|---|---|
| Caller ID | The box's `fax_number`; else the entered number whose faxes arrive in the box (one that points at it, else one whose detection sends to it); else the sender's number: the entered number that leads straight to their extension, else their extension's outbound caller ID; else what the extension's calls send |
| Station ID | The box's `station_id`, else the caller ID |
| Page header | The box's `header`, else the company's name: in multi-company mode the box's department, else the default department, in plain ASCII (marks dropped, ß as ss) and at most 50 characters |

The cover page takes the same caller ID and company name. The
channel is originated straight into the helper context `neopbx-fax-send` (ARI's one-step originate
with a dialplan target), which runs `SendFAX` and returns the result like the receive helper.

A fax that finds the line busy, no answer or an unreachable number is tried again after the retry
minutes, up to the attempts of the settings (`fax.retry_scheduled`). A fax that went out is `sent`
and its TIFF is removed; the PDF stays. One that ran out of attempts or failed in the fax protocol is
`failed` (`fax.send_failed`) and keeps its TIFF, so `POST /api/faxes/{id}/retry` can send it again.
`POST /api/faxes/{id}/cancel` stops a fax in the queue; cancelling, sending again and deleting a fax in the queue need the right to send from its box. The sender gets a delivery report by mail
with the sent pages, and the console shows the state, the tries and the next try.

### The preview

`POST /api/faxes/preview` takes the form of sending plus `width` and answers the pages as the
recipient gets them, cover page included, as PNG pictures in data URLs (`pages`, `width`,
`images`). It asks what sending asks of the box (a token needs `fax.send`), runs the same checks and
refusals (`prepare` in `fax/send.go` is shared) and stores and queues nothing. Only two previews are
made at once on the server; one that waits longer than 20 seconds answers 503 `fax_pages_busy` with
`Retry-After`. The web caller asks for one after every change in its sender, so a refusal shows
before the person presses Send.

### Drawing PDFs

PDF is too large a format to parse safely in the server, so uploads are drawn by poppler-utils
(`pdfinfo`, `pdftoppm`), which the Docker image and the native installer install. The server runs
them through itself (`neopbx-server fax-limited-exec`, `document.Poppler`), which sets resource
limits before it starts the tool: address space, CPU time, file size and no core files, with an
empty environment, a private temporary folder and a timeout. A PDF that breaks a limit is refused as
corrupt. Without poppler-utils, `GET /api/fax/limits` says `pdf: false`, the console offers only
images and a PDF upload is refused with `fax_pdf_unsupported`.

## Reading faxes in the web caller

The web caller's Fax tab reads faxes through the routes of the console and three of its own:

- `GET /api/faxes/{id}/pages/{page}?width=` answers one page as a PNG. Who may read the fax may see
  its pages. The stored PDF is drawn by the same limited child process as an upload
  (`document.Poppler.RasterizePage`: `pdfinfo` for the page count and that page's size, then
  `pdftoppm` for the one page), bounded to the fax's page count and page 200, pages of at most 40
  inches on a side, and widths of 120 to 1728 pixels drawn at the next of the steps 160, 320, 640,
  1200 and 1728. At most two pages are drawn at once on the server, a page waits up to 20 seconds
  for its turn (then 503 `fax_pages_busy` with `Retry-After`), and drawn pages stay in a cache of
  48 MiB in memory, which forgets a fax's pages when the fax is deleted. So a reader that opens a
  fax of 50 pages starts two drawings at a time and none for a page it saw before.
- Looking at a page does not mark a fax read, since the list shows first pages; opening the PDF
  (`/document`) does, and the web caller marks a fax read with `POST /api/faxes/{id}/read` when the
  person opens it. `POST /api/faxes/{id}/unread` makes a received fax unread again for everyone who
  reads its box.
- `POST /api/faxes/{id}/forward` with `{"to": [...]}` mails the fax as PDF. Any address may get it,
  since an office forwards faxes to customers and colleagues outside, but few at a time and few in
  an hour so the fax server cannot spread mail: 1 to 5 plain addresses (each once,
  `fax_forward_invalid`), at most 20 forwards per person an hour (`fax_forward_limited`, 429 with
  `Retry-After`), and only a fax up to the 10 MiB a fax mail attaches (`fax_forward_too_large`,
  413). The mail names the person who forwarded it, in their language, and the audit log has
  `fax.forwarded` with the addresses. A session forwards what it may read; an API token needs
  `fax.send` as well, since the document leaves the system. An admin signed in as the person
  forwards nothing in their name (403 `not_while_impersonating`). Without mail settings the answer is
  409 `mail_not_configured`.

## In the console

Fax has one entry, Supervisor > Calls > Faxes (`/supervisor/calls/faxes`), for whoever holds
`fax.view` or `fax.edit`: the faxes of the boxes in reach and, with `fax.edit`, the boxes. A person's
own faxes are in the web caller's Fax tab (`/phone/fax`). The old addresses `/fax` and
`/admin/incoming-calls/fax` lead to the entry.

Receiving is switched where the number is, at once and without a dialog:

| Where | Switch | Route |
|---|---|---|
| A number's page | This number also takes faxes; the line under it names the box the server picked, and Change picks another | `PUT/DELETE /api/fax/detection/{did}` |
| The number list | The fax mark on a number that takes faxes; its row menu turns it on or off | the same |
| A line's page | Calls for numbers not entered here also take faxes, into the own box of the line's first department (else the default department's) | `PUT/DELETE /api/fax/detection/lines/{trunk}` |
| A person's page | Takes faxes on their number, shown when the person has a number that leads straight to them, with the numbers it covers | `PUT/DELETE /api/users/{id}/fax` |

The Boxes tab lists each box with who reads it (a person's or a department's own box says so) and
the numbers and lines whose faxes arrive in it. The box form asks for a name and who reads it;
the fax number, the mail addresses, the internal number, the station ID and the page header are
under More, each showing as placeholder what it uses when left empty. An automatic box cannot be
deleted or given away, and its form says so in place of Delete. Sending offers the boxes of
`sendable=true`, so a person's own box is never offered to a colleague.

Settings > Mail and fax shows on top what admins change: which new numbers take faxes
(`detect_new_numbers`, with what that costs a caller), how long faxes are kept and the cover page
text. Mail to fax and Advanced are closed; the head of Advanced names the settings in it that are
not at their default (`notDefault` in `fax-values.ts`), so a changed one shows without opening it.

## Files

```
<media>/fax/<token>/fax.pdf    every fax with pages, as the console shows and mails it
<media>/fax/<token>/fax.tif    a fax to send, until it is sent
<spool>/fax/<token>.tif        a fax Asterisk is receiving, until the server read it
```

Asterisk writes into `<spool>/fax`, which has Asterisk's group and the mode 2770 (the Docker
entrypoint and the native installer make it), so the server reads and removes the files through the
group. The media folder is the server's; Asterisk reads `fax.tif` through its group. The backup
registry has the item `faxes` (group `fax`, optional), so a backup holds the files next to the rows,
and an admin can leave them out to keep backups small.

Faxes older than the retention days (default 365, 0 keeps them) are deleted with their files by the
job `fax` once an hour.

## Mail

A received fax goes to the box's `mail_to` addresses and, with `mail_members`, to the people who read
it, each in their own language (the server's default language for plain addresses). The PDF is
attached up to 10 MiB; a larger fax says to open it in the console. Mails need the mail settings
([mail.md](mail.md)); without them faxes are only in the console.

## Mail to fax

A person sends a fax by writing a mail with the document attached. The server reads a mailbox over
IMAP (`fax/mailfax.go`, the client in `console/mail/imap`, the reader of the mail in
`console/mail/inbound`) and sends each mail of a person it knows as a fax from their box, through the
same `Submit` and queue as a fax from the console. It is off until an admin turns it on under Settings,
Mail and fax (`/admin/settings/mail#fax-mail-more`).

### The address

The mailbox has one address, such as `fax@example.com`. The setting `number_in` says where the fax
number is:

| `number_in` | People write to | Example |
|---|---|---|
| `address` (default) | `fax+<number>@example.com`, or `<number>@example.com` when every address of the domain reaches the mailbox | `fax+03023125417@example.com` |
| `subject` | `fax@example.com` with the number as the whole subject, written as in the console | subject `030 23125-417` |

The number in the address takes digits only: national numbers start with 0, international ones with
00 (`fax+004930...`), as the dialling plan reads them. The server looks for the mailbox's domain in
`Delivered-To` and `X-Original-To` (which the receiving server writes) first, then in `To` and `Cc`.
A person's secret, when secrets are on, comes after the number (`fax+03023125417+k7m2q9xwab3d@...`)
or after the name (`fax+k7m2q9xwab3d@...` with the number in the subject).

### Who may send

A mail becomes a fax only when all of this holds, in this order:

1. It has one sender in `From`, and the mail is proven to come from that address's domain:
   - the receiving mail server's checks: the top `Authentication-Results` header written by the
     trusted server (`authserv_id`) says `dmarc=pass` for the From domain, or `dkim=pass` with
     `header.d` equal to it, or `spf=pass` with `smtp.mailfrom` in it. Headers of other servers
     and every header below the trusted server's top one are ignored, since the receiving server
     writes its header above the ones a mail arrives with. The mail server must write that header
     on every mail and remove ones with its own name that a mail arrives with (RFC 8601);
   - or the person's secret in the address (`secrets`), compared in constant time.

   A From line alone proves nothing. Turning the mailbox on needs at least one of the two.

   What each proof is worth:
   - The server's checks prove the domain, not the person. Whoever may send mail for the domain can
     send a fax in the name of any person of it: every mailbox of the domain, and for SPF every
     server the domain's SPF record allows, shared mail services included. A DKIM signature can be
     replayed: whoever has a signed mail of a person with an attachment can send it again to the
     fax address, and with the number in the address the signature does not cover the number. Trust
     the checks only for domains whose mail you run or trust.
   - The secret proves the mail on its own, whatever the server's checks say. It is in the To line
     of every mail to the fax address, so the person's sent mail, every mail server on the way and
     anyone in copy see it, and whoever knows it can send faxes in the person's name. A new secret
     (`POST /api/fax/mail-to-fax/me/secret`) ends the old one.
   - The mailbox's server is trusted with both: whoever controls it can put any mail with any
     header into the mailbox.
2. It is no automatic mail: `Auto-Submitted` other than `no`, `Precedence` bulk, list or junk,
   `List-Id`, `List-Unsubscribe`, an auto-reply header or an empty `Return-Path` (a bounce).
3. The address belongs to exactly one active account (compared without case).
4. The account reads a fax box and has an extension, as for sending from the console; a person with
   an extension has their own box (the reading makes boxes that are missing first). The fax goes out
   from their own box, else from the first box by id they read. `fax.send` alone, without a box
   one reads, does not send by mail.
5. The person sent fewer faxes by mail in the last hour than `max_per_hour`.

Mails that fail 1 or 2 are only logged by the server: anyone can send them, and an answer would mail
strangers or start a loop. Every later refusal is answered by mail, in the person's language (the
server's default for an unknown address), at most once an hour per sender, with the reason in a
sentence and how to send a fax. An answer goes only to an address that passed the proof.

### What is sent

Every attachment, in order, the way the console reads an upload: PDF (drawn by poppler under the
limits of [Drawing PDFs](#drawing-pdfs)) and PNG, JPEG, GIF, WebP, BMP and TIFF. The upload limits
of the settings (`max_upload_bytes`, `max_pages`) apply to all attachments together. A mail with an
attachment of any other kind is refused whole, so nobody gets half a fax. Parts marked inline inside
`multipart/related` (the pictures of an HTML body, such as a logo in a signature) are not
attachments.

With `cover` on, the first `text/plain` part becomes the note of the cover page (up to 2000 bytes)
and the subject its subject; an HTML-only mail has no note. With it off the text is left out. A mail
without attachments and without text has nothing to send and is refused.

Before the fax is queued, the number goes through the call engine's routing for the sender's
extension without dialling (`Engine.CheckFax`): emergency numbers, the outbound rules, barring and
blocked numbers refuse it with an answer at once. The queue checks again when it dials, as for every
fax. The caller ID is the box's fax number.

### What the person hears

The fax shows in their list of sent faxes with them as sender, like one from the console, and the
delivery report goes to their address when it was sent (pages, time, number) or failed (the reason).
The audit log names `fax.queued` with `mail: true` and the person as actor.

### Reading the mailbox

The job `fax mail` reads the mailbox every `poll_seconds` while mail to fax is on: it signs in,
takes up to 50 unread mails (the rest wait for the next reading) and marks each read, and with
`delete` deletes it. A mail larger than the upload limit in base64 plus 2 MiB is not fetched whole:
its header is enough to refuse it. Every mail taken is remembered for 30 days in `fax_mail_messages`: by a hash of
the mail itself while its sender is unproven, and once proven by its Message-ID with the sender and
the number (the mail itself without a Message-ID). A mail fetched twice, because another program
marked it unread or it arrived twice, is sent once; a mail to two fax addresses that arrives once
for each is two faxes; and a stranger's mail with the same Message-ID does not stop a person's fax.
The row is written in the same transaction as the fax.

The password is sealed with the server secret like the SMTP password ([mail.md](mail.md)), never
answered, never logged. A save that changes the host, the port, the security or the user name needs
the password again. TLS from the first byte (993) or STARTTLS (143); the certificate is always
checked, and link-local addresses are refused.

Taking mail over SMTP directly, without a mailbox, is #775.

| Field | Default | What it does |
|---|---|---|
| `enabled` | off | Read the mailbox |
| `host`, `port`, `security`, `username`, `password`, `folder` | `993`, `tls`, `INBOX` | The mailbox |
| `address` | | The mailbox's address, without a `+` part |
| `number_in` | `address` | Where the number is: `address` or `subject` |
| `authserv_id` | empty | The trusted server's name in `Authentication-Results`; empty trusts no header |
| `secrets` | on | A person's secret in the address proves their mails |
| `cover` | on | The text of the mail becomes the cover page |
| `max_per_hour` | 20 | Faxes per person and hour by mail (1 to 500) |
| `poll_seconds` | 60 | Seconds between readings (15 to 3600) |
| `delete` | on | Delete handled mails; off only marks them read |

`GET/PATCH /api/fax/mail-to-fax` (`server.config`, step-up for sessions) also answers the last
reading (`last_poll_at`, `last_error`). `POST /api/fax/mail-to-fax/check` signs in and opens the
folder. `GET /api/fax/mail-to-fax/me` gives the signed-in person their address with their secret
(made on first use), which the console shows in the form to send a fax;
`POST /api/fax/mail-to-fax/me/secret` makes a new one and ends the old. The CLI has them as
`neopbx fax mail`, `mail-set`, `mail-check`, `mail-address` and `mail-new-secret`.

## Settings

`GET/PATCH /api/fax/settings` (`server.config`, step-up for sessions), stored as `fax.settings`:

| Field | Default | What it does |
|---|---|---|
| `ecm` | on | Error correction mode |
| `t38` | on | Offer T.38 where the trunk offers it; off sends every fax as audio |
| `adapter_t38` | on | T.38 on the endpoints of analogue adapters (devices of the kind `adapter`), so fax machines behind them relay over T.38 |
| `min_rate_bps`, `max_rate_bps` | 2400, 14400 | The rates the modems may use (2400, 4800, 7200, 9600, 12000, 14400) |
| `resolution` | `fine` | `fine` (204 × 196 dpi) or `normal` (204 × 98 dpi) for sent faxes |
| `attempts`, `retry_minutes` | 3, 5 | Tries of a fax that found the line busy or unanswered, and the minutes between them |
| `max_upload_bytes`, `max_pages` | 20 MB, 50 | The largest file and the most pages a file may have (1 to 50 MB, 1 to 200 pages) |
| `cover_template` | empty | The cover page text with `{to_name}`, `{to_number}`, `{from_name}`, `{company}`, `{from_fax}`, `{date}`, `{pages}`, `{subject}`, `{note}`; empty uses the built-in text in the sender's language. A line whose placeholders are all empty is left out |
| `detect_seconds` | 5 | How long a number or line with fax detection listens from the answer, at most; a person's answer ends it earlier. It never delays the call |
| `max_faxes_per_10_minutes` | 30 | How many faxes a person sends from the console or the API in 10 minutes |
| `detect_new_numbers` | `all`; `off` after the update of an install from before | Which newly entered numbers listen: `all`, `direct` (those that lead straight to a person) or `off` |
| `retention_days` | 365 | How long faxes are kept |

## The API

| Route | What it does |
|---|---|
| `GET/POST /api/fax/boxes`, `GET/PATCH/DELETE /api/fax/boxes/{id}` | Boxes (`sendable=true` lists the ones one may send from: those one reads, unless the request is an API token without `fax.send`, one's own only while one has an extension, and the department and shared boxes where `fax.send` reaches together with `fax.view` or `fax.edit`); deleting one deletes its faxes and clears the destinations that pointed at it, and waits while one of its faxes is being sent or received (`fax_box_in_use`); an automatic box is not deleted (`fax_box_automatic`) |
| `GET /api/faxes` | Faxes of the boxes one sees, by `direction`, `box_id`, `status` and `unread`, a page at a time; `mine=true` (also on `GET /api/fax/boxes`) leaves out what `fax.view` and `fax.edit` reach, as the web caller's Fax tab lists only the boxes one reads oneself |
| `POST /api/faxes` | Send a fax (multipart, one or more files) |
| `POST /api/faxes/preview` | The pages of a fax before it is sent, with the refusals of sending; without `box_id` from one's own box, like sending |
| `GET /api/faxes/{id}/pages/{page}` | One page as a PNG |
| `POST /api/faxes/{id}/unread`, `/forward` | Mark a received fax unread; mail it as PDF |
| `GET/DELETE /api/faxes/{id}`, `POST /api/faxes/delete` | One fax; deleting several (1 to 500) |
| `GET /api/faxes/{id}/document` | The PDF; `?download=1` as attachment. Opening a received fax marks it read |
| `POST /api/faxes/{id}/read`, `/retry`, `/cancel` | Mark read, send again, stop sending |
| `GET /api/fax/limits` | What uploads may be: size, pages, types, whether PDFs are read, the cover placeholders |
| `GET /api/fax/detection`, `PUT/DELETE /api/fax/detection/{did}` | Fax detection of DIDs; `PUT` without a box picks it |
| `GET/PUT/DELETE /api/users/{id}/fax` | Fax detection on all of a person's own numbers at once |
| `GET /api/fax/detection/lines`, `PUT/DELETE /api/fax/detection/lines/{trunk}` | Fax detection of lines, for their calls that match no DID |
| `POST /api/calls/{id}/fax` | Take one's own answered call as a fax into one's own box ([Take as fax](#take-as-fax)) |
| `GET/PATCH /api/fax/settings` | The settings |
| `GET/PATCH /api/fax/mail-to-fax`, `POST /api/fax/mail-to-fax/check` | Mail to fax: the mailbox and a check of it |
| `GET /api/fax/mail-to-fax/me`, `POST /api/fax/mail-to-fax/me/secret` | The signed-in person's address for faxes by mail, and a new secret |

The CLI has the same as `neopbx fax ...` (detection on lines as `detection-lines`, `detection-line-set` and `detection-line-remove`; `fax send` and `fax detection-set` without `--box`, the setting as `fax settings-set --detect-new-numbers`) and a person's numbers as `neopbx users fax`, `fax-on` and `fax-off`; the MCP server (`neopbx mcp`) offers these commands as tools, except `fax send`, since no tool reads local files ([neopbx fax](https://docs.neopbx.org/command-line/reference/fax)). The audit
log names `fax_box.created`, `fax_box.updated`, `fax_box.deleted`, `fax.queued`, `fax.sent_internal`,
`fax.retried`, `fax.cancelled`, `fax.deleted`, `fax.forwarded`, `fax_detection.set`, `fax_detection.removed` (with
the target type `did` or `trunk`) and
`fax_settings.updated`, `fax_settings.mail_updated`, `fax.mail_secret_renewed` and `call.taken_as_fax` for people,
`fax.queued` and `fax.mail_refused` for faxes by mail with the person as actor, and `fax.received`,
`fax.receive_failed`, `fax.sent`, `fax.retry_scheduled` and `fax.send_failed` for the server, which
also writes `fax_detection.set` for a number that listens from its start (`new_number: true`) or
whose picked box follows whom it leads to (`follows: true`), and `fax_box.deleted` for the box of a
deleted account. `fax_detection.set` and `fax_detection.removed` from a person's page
carry `person: true`, from the switch without a box `picked: true`; `fax.queued` without a box
`own_box: true`.

## Tests

| Where | What |
|---|---|
| `fax/ccitt`, `fax/document` | The codings against the Go x/image test files, round trips, TIFF and PDF output, hostile files (truncated, looping offsets, huge sizes), uploads and the limits of the rasterizer |
| `fax` | The store, the queue with retries, cancel and retry, internal delivery, mails, retention, the resolver; the automatic boxes, their names and moves, what goes with a person or department, new numbers under each setting, what a fax goes out as, the sender checked again at each try, the limits on conversions and sends |
| `console/store` | Migration 0063 on an install from before and on a new one |
| `fax/mailfax_test.go` | Mail to fax against the fake IMAP server `console/mail/imaptest`: a proven mail becomes a fax, each refusal (unknown sender, no box or extension, failed proof, forged headers, outbound rules, emergency numbers, too many pages, too large, an attachment of another kind, no number, nothing to send, automatic mails), a mail bomb, a mail fetched twice, the secret, STARTTLS |
| `console/mail/imap`, `console/mail/inbound` | The IMAP client against the fake server (limits, certificates, link-local addresses); reading mails, `Authentication-Results` and automatic mails |
| `engine` | Receiving, detection on a number and on a line and sending against the fake Asterisk: the destination rings at once, a tone stops the ringing phones as answered elsewhere, a person's answer ends the listening, a tone while two talk still takes the call, the busy and congestion tones of an answered caller, taking a call as a fax and its refusals, hold, transfer and listening in refused on a fax, the hangup during a fax and while a call listens |
| `ringgroups`, `queues`, `ivr` | A ring group, a queue and a voice menu behind a number that listens, against the fake Asterisk: they start at once, and a tone stops the members' phones, gives up the queue place or stops the menu |
| `recording` | A recorded call taken as a fax keeps the conversation up to the take and nothing of the fax after it, and recording cannot start on it |
| `asterisk/astconf` | The helpers and T.38 on adapters in the generated configuration |
| `console` | The routes, permissions and audit entries; detection on a line in two departments and in two companies; a new person faxing without setup, the switch without a box, a person's numbers in two departments, deleting with a token, the CLI commands without a box; page pictures, the preview with each refusal, marking unread and forwarding in two departments, with tokens and the limits (`fax_reader_routes_test.go`) |
| `console/contract` | The answers of every role and the cases of `cases_fax_test.go` |
| `calls/fax_test.go` | Real Asterisk against the carrier simulator's fax peer: a fax in and out over T.38 and as audio, page by page compared with what was sent, a fax detected on a voice number, and a fax and a voice call to a line by digits only |
| `calls/faxlisten_test.go` | Real Asterisk, the fax peer and phones of the farm: a number that listens rings as fast as one that does not (within a second; it was five seconds late before), a fax stops a ringing phone and a ring group as answered elsewhere and lands page by page, an answered voice call stays a call with audio and keys both ways and a ringback tone and a steady 1100 Hz tone in it, a person takes a call as a fax and someone not on the call cannot |
| `web-ui/tests/unit/fax`, `web-ui/e2e/fax` | The page logic; the pages in a browser against a seeded server: the switches on a number, in the number list, on a line and on a person, the box form, the settings and the menu entry by role (`listen.spec.ts`, `fax.spec.ts`) |

The carrier simulator's fax peer receives on +49 30 555 81xx (over T.38 when NeoPBX offers it, else
as audio) and +49 30 555 82xx (audio only), and sends a TIFF to NeoPBX on request
(`carriersim.SendFax`, files in `/var/lib/carriersim-fax`); the call tests compare every page pixel
by pixel, apart from the header line the sender prints.

## Limits

- The calling tone is the only sign fax detection uses; a fax machine that calls without CNG (some
  older machines do) is not detected and reaches the voice destination, where the person who
  answers can take it as a fax.
- Sending supports one recipient per fax; a list of recipients is one fax each.
- T.38 gateway mode for analogue adapters (the adapter converts audio to T.38) works through the
  endpoint options, but the call tests only cover fax peers that speak T.38 or audio themselves.
