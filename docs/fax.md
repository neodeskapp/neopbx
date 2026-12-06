# Fax

NeoPBX receives and sends faxes itself, over T.38 and as audio (G.711). A fax arrives in a fax box,
is kept as PDF, shows in the console and goes out by mail. People send faxes from the console or the
CLI by uploading a PDF or an image; the server turns it into a fax, queues it, retries it and reports
how it went.

The code:

| Package | What it is |
|---|---|
| `neopbx-server/fax` | The model, the store, the settings, the queue, mails, retention and the engine resolver |
| `neopbx-server/fax/document` | TIFF, PDF and upload conversion, cover pages, the PDF rasterizer under limits |
| `neopbx-server/fax/ccitt` | The CCITT T.4 (MH, MR) and T.6 (MMR) codings in pure Go |
| `neopbx-server/engine/fax.go` | Receiving, fax detection and sending in the call engine |
| `neopbx-server/asterisk/astconf/fax.go` | The dialplan helpers and T.38 on device endpoints |
| `neopbx-server/console/routes/fax` | The API |
| `web-ui/src/routes/(console)/fax`, `web-ui/src/lib/settings/tabs/FaxTab.svelte` | The console pages |
| `neopbx-server/carriersim` | The carrier simulator's fax peer for the call tests |

## Fax boxes

A fax box has faxes received and sent. It belongs to one of:

| `kind` | Who reads it |
|---|---|
| `user` | The person whose extension it names (`extension_id`, an extension of the box's department) |
| `department` | Every member of the department |
| `shared` | The accounts in `members` (at most 200; in multi-company mode only accounts of the box's department) |

| Member | What it holds |
|---|---|
| `name`, `department_id` | The name (at most 80 characters) |
| `number` | The internal number, reserved in the number space (`calling.Reserve`, kind `fax`); empty for none. Devices and other boxes reach the box on it |
| `fax_number` | The outside number in E.164. Faxes sent from the box carry it as caller ID |
| `station_id` | What the box sends as its own number in the fax protocol (at most 20 digits, `+` and spaces); empty sends `fax_number` |
| `header` | Printed at the top of every sent page (at most 50 plain characters) |
| `mail_to`, `mail_members` | Addresses received faxes go to (at most 10), and whether the people who read the box get them too |

DIDs, inbound rules and IVR keys send calls to a box as the destination kind `fax`. Who reads a box
sees its faxes; `fax.view` sees the faxes of every box of the departments in reach. `fax.edit`
changes boxes. Sending needs a box one reads, or `fax.send` for the boxes in reach, and an extension
of one's own: its outbound rules decide whether the number may be dialled.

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

## Fax detection

A DID that takes voice calls can listen for fax machines first (`GET/PUT/DELETE
/api/fax/detection/{did}`). Such a DID answers, turns on `FAXOPT(faxdetect)` for the configured
seconds (1 to 30, default 5) and plays silence. When it hears the calling tone (CNG), Asterisk jumps
to the extension `fax` of the trunk context, which hands the call back to the engine with the
argument `fax-detected`; the engine then receives into the chosen box. Calls without the tone go to
the DID's own destination after the listening time. The routing of detection wraps the DID
destination resolver, so office hours and the other destination kinds work as before.

## Sending

`POST /api/faxes` takes a multipart form: `box_id`, `number`, `recipient_name`, `subject`, `cover`,
`note` and `file`. The server:

1. Checks the box, the sender's extension and the number. Emergency numbers and the box's own
   number are refused before any dialling (`fax_recipient_invalid`); the internal number of another
   box delivers the fax straight into that box without a call (`fax.sent_internal`).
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

The queue runs two faxes at a time. For each, the engine places the call over the sender's outbound
rules with the box's fax number as caller ID (`Engine.SendFax`), exactly as a call from the sender's
extension would go: the rules, the trunks' failover, the barring and blocked numbers apply. The
channel is originated straight into the helper context `neopbx-fax-send` (ARI's one-step originate
with a dialplan target), which runs `SendFAX` and returns the result like the receive helper.

A fax that finds the line busy, no answer or an unreachable number is tried again after the retry
minutes, up to the attempts of the settings (`fax.retry_scheduled`). A fax that went out is `sent`
and its TIFF is removed; the PDF stays. One that ran out of attempts or failed in the fax protocol is
`failed` (`fax.send_failed`) and keeps its TIFF, so `POST /api/faxes/{id}/retry` can send it again.
`POST /api/faxes/{id}/cancel` stops a fax in the queue. The sender gets a delivery report by mail
with the sent pages, and the console shows the state, the tries and the next try.

### Drawing PDFs

PDF is too large a format to parse safely in the server, so uploads are drawn by poppler-utils
(`pdfinfo`, `pdftoppm`), which the Docker image and the native installer install. The server runs
them through itself (`neopbx-server fax-limited-exec`, `document.Poppler`), which sets resource
limits before it starts the tool: address space, CPU time, file size and no core files, with an
empty environment, a private temporary folder and a timeout. A PDF that breaks a limit is refused as
corrupt. Without poppler-utils, `GET /api/fax/limits` says `pdf: false`, the console offers only
images and a PDF upload is refused with `fax_pdf_unsupported`.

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
| `detect_seconds` | 5 | How long a DID with fax detection listens |
| `retention_days` | 365 | How long faxes are kept |

## The API

| Route | What it does |
|---|---|
| `GET/POST /api/fax/boxes`, `GET/PATCH/DELETE /api/fax/boxes/{id}` | Boxes; deleting one deletes its faxes and clears the destinations that pointed at it, and waits while one of its faxes is being sent or received (`fax_box_in_use`) |
| `GET /api/faxes` | Faxes of the boxes one reads, by `direction`, `box_id`, `status` and `unread`, a page at a time |
| `POST /api/faxes` | Send a fax (multipart) |
| `GET/DELETE /api/faxes/{id}`, `POST /api/faxes/delete` | One fax; deleting several (1 to 500) |
| `GET /api/faxes/{id}/document` | The PDF; `?download=1` as attachment. Opening a received fax marks it read |
| `POST /api/faxes/{id}/read`, `/retry`, `/cancel` | Mark read, send again, stop sending |
| `GET /api/fax/limits` | What uploads may be: size, pages, types, whether PDFs are read, the cover placeholders |
| `GET /api/fax/detection`, `PUT/DELETE /api/fax/detection/{did}` | Fax detection of DIDs |
| `GET/PATCH /api/fax/settings` | The settings |

The CLI has the same as `neopbx fax ...` ([cli-reference/fax.md](cli-reference/fax.md)). The audit
log names `fax_box.created`, `fax_box.updated`, `fax_box.deleted`, `fax.queued`, `fax.sent_internal`,
`fax.retried`, `fax.cancelled`, `fax.deleted`, `fax_detection.set`, `fax_detection.removed` and
`fax_settings.updated` for people, and `fax.received`, `fax.receive_failed`, `fax.sent`,
`fax.retry_scheduled` and `fax.send_failed` for the server.

## Tests

| Where | What |
|---|---|
| `fax/ccitt`, `fax/document` | The codings against the Go x/image test files, round trips, TIFF and PDF output, hostile files (truncated, looping offsets, huge sizes), uploads and the limits of the rasterizer |
| `fax` | The store, the queue with retries, cancel and retry, internal delivery, mails, retention, the resolver |
| `engine` | Receiving, detection and sending against the fake Asterisk, the hangup during a fax |
| `asterisk/astconf` | The helpers and T.38 on adapters in the generated configuration |
| `console` | The routes, permissions and audit entries |
| `console/contract` | The answers of every role and the cases of `cases_fax_test.go` |
| `calls/fax_test.go` | Real Asterisk against the carrier simulator's fax peer: a fax in and out over T.38 and as audio, page by page compared with what was sent, and a fax detected on a voice number |
| `web-ui/tests/unit/fax`, `web-ui/e2e/fax` | The page logic; the pages in a browser against a seeded server |

The carrier simulator's fax peer receives on +49 30 555 81xx (over T.38 when NeoPBX offers it, else
as audio) and +49 30 555 82xx (audio only), and sends a TIFF to NeoPBX on request
(`carriersim.SendFax`, files in `/var/lib/carriersim-fax`); the call tests compare every page pixel
by pixel, apart from the header line the sender prints.

## Limits

- The calling tone is the only sign fax detection uses; a fax machine that calls without CNG (some
  older machines do) is not detected and reaches the voice destination.
- Sending supports one recipient per fax; a list of recipients is one fax each.
- T.38 gateway mode for analogue adapters (the adapter converts audio to T.38) works through the
  endpoint options, but the call tests only cover fax peers that speak T.38 or audio themselves.
