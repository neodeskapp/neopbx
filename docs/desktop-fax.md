# Print to fax from the desktop

The desktop app ([apps.md](apps.md)) brings a printer named **NeoPBX Fax**. A person prints from any
program to it; the app shows the pages, asks for the number and sends them as a fax through the
phone system they are signed in to, over the send route of [fax.md](fax.md). No driver is
installed: on Linux and macOS the printer is an IPP Everywhere printer on the loopback address
that the system's own driverless printing drives; on Windows it is Windows' own Microsoft Print To
PDF driver writing into the account's folder, and Windows' own PDF renderer draws the pages.

The printer is a program of its own, `neopbx-fax-printer` (`neopbx-server/cmd/neopbx-fax-printer`,
package `neopbx-server/faxprinter`), written in Go without Electron or Node, so a native desktop
app can take the window over and keep the printer. The app ships it next to itself and starts it;
the program ends when the app goes.

| Part | What it is |
|---|---|
| `faxprinter/ipp.go`, `printer.go`, `server.go` | The printer: IPP's encoding, the operations and attributes of an IPP Everywhere printer, the HTTP side on 127.0.0.1 and the app's channel |
| `faxprinter/raster.go`, `jobs.go` | Printed pages to fax pages: PWG raster, Apple raster (URF) and JPEG read and placed on the fax page with the server's own page code (`fax/document`), the printouts in memory with their limits |
| `faxprinter/setup.go`, `cups.go`, `windows.go`, `state.go` | The printer put into the system and taken out (CUPS on Linux and macOS, Microsoft Print To PDF on Windows), the account's secret and port |
| `faxprinter/spool.go` | Windows: the printouts taken from the account's spool file and drawn with `Windows.Data.Pdf` |
| `apps/desktop/src/fax/fax-printer-link.ts` | The app's side of the channel: starts the program, follows its events |
| `apps/desktop/src/fax/fax-service.ts`, `fax-client.ts`, `fax-numbers.ts`, `../pages/fax.*` | The window, sending through the person's session, following the fax, the notifications |

### The channel between the program and the app

The app starts `neopbx-fax-printer run --dir <the app's data>/fax-printer`, writes it one line on
its standard input, `{"secret": <secret>}` (the secret of the printer's address, which the app keeps
sealed with the system's key store, or "" when it has none), and reads its first line of output:
`{"port": <port>, "token": <token>, "registered": <bool>}`, with `"waiting": {"count", "since"}`
when printouts wait in CUPS for the printer (printed while the person was signed out or the app was
closed). The token is new on every start and goes only through that pipe. The program ends when its standard input closes. The channel is HTTP on the same
loopback port, under `/app/`, with `Authorization: Bearer <token>`:

| Route | What it does |
|---|---|
| `GET /app/events` | Server-sent events: `printouts` (the list changed) and `refused` with `reason` `unreadable`, `too_many_pages` or `full` |
| `GET /app/printouts` | The printouts in the order they came: `id`, `name`, `pages`, `bytes` (of the TIFF) |
| `GET /app/printouts/{id}/pages/{n}.png` | A page as the receiver gets it (1728 pixels wide, the fax's own resolution), drawn when asked for |
| `GET /app/printouts/{id}/fax.tif` | The pages as the TIFF `POST /api/faxes` takes |
| `POST /app/printouts/{id}/join?max_pages=N` | Adds the next printout's pages to this one (409 `too_many_pages` past N) |
| `DELETE /app/printouts/{id}` | The printout was sent or cancelled |
| `GET /app/printer`, `POST /app/printer {"want", "admin"}` | The printer's state in the system; put it in or take it out, `admin` with the system's admin prompt |

What a native app has to provide to take the window over:

- start the program with `run --dir`, `--media=letter` where people print on Letter and `--icons`,
  hand it the secret on its first line of input, read its first line, and close its standard input
  to stop it;
- keep the secret sealed in the system's key store (else a file of the account's only), replace it
  when the answer of `POST /app/printer` has `secret_changed` (with `secret`, "" to delete it), and
  never write it into a log;
- say how many printouts waited and since when (`waiting`), and offer them: never send one by
  itself;
- follow the events: open the window for `printouts`, and tell the person why on `refused`;
- show the window: the pages from the channel, the number with the recent numbers and contacts of
  the phone system, the system and box to send from, the cover note, Send and Cancel, and
  **Add its pages to this fax** for a waiting printout (`POST /app/printouts/{id}/join`);
- decide whether the printer should be there (the setting, the administrator's policy file, a phone
  system with the person signed in and a box to send from) and say so with `POST /app/printer`
  (`keep` at a sign-out: a printer an administrator added for the account stays);
- show the printer's state in its settings (`GET /app/printer`), with **Set up the printer**
  (`POST /app/printer` with `admin`) where the account needs an administrator once;
- check the system's limits (`GET /api/fax/limits`), send the TIFF through the person's session
  with `POST /api/faxes` and then delete the printout;
- follow the fax with `GET /api/faxes/{id}` and say how it went;
- run `neopbx-fax-printer remove` when it is uninstalled (not on an update).

Everything else stays in the program.

`run --debug` writes every request the printer gets into the app's log, without the secret; the
app passes it when it runs with `NEOPBX_FAX_PRINTER_DEBUG=1`.

`neopbx-fax-printer add --dir <folder>` puts the account's printer into the system (on Linux and
macOS with the secret on standard input) and `neopbx-fax-printer remove --dir <folder>` takes it out
and deletes its spool (the Windows uninstaller runs it); both print the printer's state as JSON, and
with `--admin` ask for the system's admin prompt. `neopbx-fax-printer cups-setup add|remove --dir
<folder>` is the admin step on Linux and macOS, run as root by that prompt. On Windows an administrator can set the printer up for another account with
`add --dir <that account's folder> --account <name>`, which is what the admin prompt does.
`neopbx-fax-printer serve --port N --secret S` runs only the printer, for the conformance tests.

## How to print to fax

1. Sign in to a phone system in the app where you may send faxes: a fax box you read, or the
   permission `fax.send` for a department's boxes, and an extension of your own.
2. Print from any program and pick the printer **NeoPBX Fax**. Pick the paper as for a letter, A4
   or Letter, portrait or landscape.
3. The window **Send as fax** shows the pages. Click a page (or Enter on it) to read it at the
   window's width; the arrow keys turn the pages, **Whole page** shows all of it, Escape goes back.
   Type or paste the number, or pick one of your recent
   fax numbers or a contact with a fax number (typing a name searches the phonebooks). Add a note
   for a cover page if you want one. With several phone systems or fax boxes, pick where it goes
   out from; the window starts with the one you used last.
4. **Send fax**. A notification says when the fax waits, went out, or failed and why, with what to
   do about it (busy and no answer: send it again later from the list of sent faxes; not a fax
   machine; no right to call the number: ask the administrator). A click opens the sent faxes of
   the box in the app.

A second printout while the window is open waits behind the first: two printouts are usually two
faxes. The window says that one is waiting and offers **Add its pages to this fax** for a document
printed in parts. Closing the window cancels the printout on screen; a waiting one comes up next.

Printing to a phone system you are signed out of keeps the pages in the window and offers **Sign
in**, which opens that system's window at its sign-in. Printing while NeoPBX is closed leaves the
printout in the computer's print queue, where it waits until the app runs (CUPS's queue keeps
trying, `printer-error-policy retry-job`); the app does not start by itself for it (#1081).
Windows writes every printout into the same file, so the program lets the spooler print the
account's jobs one at a time: it pauses each job as it comes (an account may pause and resume its
own jobs) and resumes the next once it has taken the last one's file. The spool folder exists only
while that one job is written, so any other job, also one printed while the app is closed or after
it crashed, cannot be written: the spooler keeps it with an error until the program releases and
restarts it.

## What each system needs

| System | How the printer gets there | Rights | What the installers do |
|---|---|---|---|
| Linux | A CUPS queue `NeoPBX_Fax` (Linux's print dialogs show the queue's name; a second account of the computer gets `NeoPBX_Fax_<account>`), described as "NeoPBX Fax", whose driver CUPS builds from the printer itself (`ppd-name everywhere`). The program adds it over cupsd's local socket. | An account that administers the computer (in `sudo`, `wheel` or `admin`) adds it itself, without a password. Any other account sees "An administrator adds the fax printer for your account once." and **Set up the printer**: pkexec asks for an administrator's password (on a deb or rpm with the sentence "NeoPBX wants to add its fax printer for your account, or take it out again."), and `neopbx-fax-printer cups-setup` adds the queue of the account at the prompt as root, under a fax queue's name only; from pkexec the program runs that step and nothing else, since polkit cannot limit its arguments. The account never joins CUPS's admin group, which would let it change every queue of the computer, another account's fax queue among them. Such a queue stays while the person is signed out: what they print waits in CUPS, and at the next sign-in the window says how many waited and since when, and offers them. Turning the printer off asks an administrator once. | Removing the deb or rpm takes every account's fax queue out of CUPS; an upgrade keeps them. The AppImage has no uninstall step: turn the printer off in the settings before deleting it. |
| macOS | The same CUPS queue, shown as "NeoPBX Fax". macOS's cupsd does not build the driver itself: `lpadmin -m everywhere` builds it from the printer's address without the secret, and the address with the secret goes in over the socket. | Administrators add it themselves. A standard account gets **Set up the printer**, which shows macOS's password dialog once ("NeoPBX wants to add its fax printer for your account to this Mac."); the admin step adds the account's queue as root. The queue stays while the person is signed out, as on Linux. | None: a macOS app is removed by moving it to the Bin, which runs nothing. Turn the printer off in the settings first, or remove it in System Settings, Printers. |
| Windows 10 and 11 | A printer "NeoPBX Fax" on Windows' own Microsoft Print To PDF driver, whose port is a file in the account's folder (`fax-printer\spool\printout.pdf` in the app's data). The program takes each printout from there and draws its pages with Windows' own PDF renderer (`Windows.Data.Pdf`). Its security descriptor lets only this account print to it. Windows' IPP class driver against the IPP printer was the first choice: Windows adds that printer and renders a printout, but on the GitHub runners its IPP port never sent the job (#1112). | Windows adds local printers only for administrators: the app tries with the account's rights, and when Windows refuses, **Set up the printer** asks for elevation (UAC) once. The printer's security descriptor lets the account delete it, so turning the printer off, signing out and uninstalling need no administrator; its port stays behind (only administrators delete ports) and the next set-up takes it again. If a printer cannot be removed, Settings says so and **Remove the printer** asks for elevation once. The elevated step takes the account's spool file from the account's profile in the machine's registry (by the SID of the app's token), refuses a junction anywhere on the way and a folder other than the one the app writes to, makes no folder itself (the app makes it first, as the account), and removes only a printer whose port is that file and whose security descriptor is the account's. When another account's printer has the name "NeoPBX Fax", it names the account's "NeoPBX Fax (<account>)". | Uninstalling runs `neopbx-fax-printer remove`, which removes this account's printer. An update keeps it. |

The builds are unsigned (P60). Nothing of the printer needs a signature: Microsoft Print To PDF
and CUPS's driverless printing are the systems' own. Unsigned builds still bring the warnings of
[apps.md](apps.md#signing-notarising-and-updates) when they are installed.

## Only this person's printouts

- The printer listens on 127.0.0.1 only, on a port of its own (20000 to 32000, kept in the app's
  data), and refuses requests whose Host is not the loopback address, so nothing from the network
  and no web page reaches it.
- Every print job over IPP needs the account's secret (32 random bytes, written as lowercase
  letters and digits): in CUPS as the password of the printer's address, which CUPS shows to no
  other account (`lpstat -v` shows `ipp://127.0.0.1:<port>/ipp/print`). Without it the printer
  answers what it is and takes nothing. The secret is new each time the queue goes into CUPS (at
  every admin set-up too), and taking the queue out deletes it.
- On a computer with several signed-in accounts each has a printer of its own. Another account
  cannot print through it: CUPS takes jobs for the queue only from its account
  (`requesting-user-name-allowed`) and checks who is on its socket instead of the name a program
  claims (`printer-op-policy` `authenticated`, so `lp -U` with another account's name is
  refused), and the Windows printer's security descriptor grants printing to its account only.
- On Windows the printouts go into the account's own folder, and the program moves each one away
  from the spooler at once. The spooler writes that file as the account, so a junction in the
  folder leads nowhere the account could not write itself, and other accounts cannot reach the
  folder. The account may delete its printer but not change it. The second one to set up gets the
  name "NeoPBX Fax (<account>)".
- The secret is never on a command line or in a log: the app keeps it sealed with the system's key
  store and hands it to the program on its standard input, CUPS gets it over its socket, and the
  admin step on its standard input (on macOS in a file of the account's that it reads once and
  deletes).
- The app's channel needs a token that is new on every start and goes only through the pipe
  between the app and the program.
- Printouts are held in the program's memory only, from the moment they arrive until they are
  sent or cancelled; nothing of them is written to disk. The printer's settings (port, UUID,
  name) are in `fax-printer/state.json` in the app's data, readable by the account only.

On Windows the printer writes into the account's own folder and has no address and no secret;
its security descriptor is what keeps other accounts out.

## Limits

The printer takes documents up to 512 MB after decompression and 200 pages; the app holds at most
1000 pages waiting. A fax goes out only within the phone system's limits (`GET /api/fax/limits`,
50 pages and 20 MB by default): the window says "This fax has 60 pages. Fernhill IT sends at most
50." before anything is sent. The number is checked as the server checks it first (digits, `*`,
`#`, a `+` only in front, the separators people type, 2 to 32 characters); emergency numbers and
the outbound rules are the server's to check, and its refusal shows as it comes.

## The pages

The printer offers PWG raster (sgray_8, srgb_8 and black_1) and Apple raster at 300 dpi, and JPEG,
with gzip and deflate, the same way a printer does. It offers A4 and Letter, portrait and landscape (A4 first, Letter first where
people print on Letter), with margins of 1/6 inch, so programs keep their content where a fax
machine prints it. Every page becomes a fax page 1728 pixels wide at 204 dpi and 196 lines an inch
(fine): A4 keeps its size, centred on the fax line; Letter, a little wider than the line, is scaled
to fit whole, on a page of A4's height as the server sends every fax; a page that lies on its side
is turned to stand upright. Text is cut black or white at the middle; a page that is mostly a
picture is drawn in dots (Floyd and Steinberg). The pages go to the server as one TIFF of MH-coded
pages, written and read by the server's own page code (`fax/document`, WriteTIFF and ReadTIFF).
All of this is NeoPBX's own code under AGPL-3.0; no tool of the computer is called.

## Settings and policy

Settings, **Fax printer**: one switch, "Send faxes from any program with the printer NeoPBX Fax",
on by default. Under it one sentence says how the printer is (ready, not set up, needs an
administrator once, no print system, waits for a sign-in, turned off by the administrator) and,
where it helps, the one action **Set up the printer**.

The printer is in the system while the switch is on and at least one phone system has the person
signed in with a box to send from. When every phone system says the person is signed out or has no
fax box, or the switch goes off, the app takes it out. A phone system that cannot be reached
changes nothing.

An administrator turns the printer off for everyone with the policy file of [apps.md](apps.md#policy-for-administrators):

```json
{ "fax_printer": false }
```

The switch then shows as off and cannot be turned on, with the sentence "Your administrator turned
the fax printer off.", and the app takes the printer out.

## The server's side

The window asks the phone system through the person's own session: `GET /api/auth/state`,
`GET /api/fax/boxes?sendable=true` (the boxes one may send from: the ones one reads and those
where `fax.send` reaches together with `fax.view` or `fax.edit`), `GET /api/fax/limits`, `GET /api/faxes?direction=out` (recent numbers),
`GET /api/phonebook?search=` (contacts with a fax number), `POST /api/faxes` and
`GET /api/faxes/{id}` to follow the fax.

## Tests

| Where | What |
|---|---|
| `neopbx-server/faxprinter` | IPP's encoding with hostile messages; the printer's operations and refusals (no secret, too large, a gzip bomb, another format, bad requests); the loopback server with the secret in the path and as the password, the Host check; the app's channel (its token, pages, TIFF, join, delete); PWG raster in three colour kinds and Apple raster read back pixel for pixel, hostile raster; A4 and Letter on the fax line with the frame at the margins intact, landscape turned upright, the TIFF read by the server's own reader, golden pages (`testdata/golden-pages.json`); CUPS against a fake cupsd on a Unix socket (PeerCred, the queue's address, its account, a second account); the Windows security descriptor and scripts; the state file and its rights; the limits of waiting pages |
| `apps/desktop/tests/unit/fax-parts.test.ts` | Number checks as the server's, pasting, the policy, finding the program, the client of the server's routes |
| CI job `apps`, Linux | `ipptool` with `ipp-1.1.test`, `ipp-2.0.test` and `ipp-everywhere.test` against `neopbx-fax-printer serve`, with sample documents from `faxprinter/testdata/ipp-samples.sh`; `e2e/fax-printer.spec.ts`: the app with the seeded server and a fake second system, the printer in a real CUPS, documents printed with `lp`, the window driven like a person, the fax checked page by page in the server's PDF of it, landscape and Letter, a system one is signed out of, signing out takes the printer away; removing the deb takes the queues out |
| CI job `desktop-fax`, Windows and macOS | `e2e/fax-installed.spec.ts` with the installed app and the fake phone system of `e2e/fake-pbx.ts`: the printer in the system, a print from Notepad or `lp` into the window and to the system, a second account of the computer refused, signing out and back in, uninstalling on Windows |
| `neopbx-server/console/fax_routes_test.go` | `sendable=true` in two departments |
| `neopbx-server/calls/fax_printed_test.go`, CI job `calls` | A fax printed to the printer on to the carrier: an A4 letter and a Letter page on its side printed in a row and joined into one fax, the printer's TIFF sent through Asterisk to the carrier simulator's fax peer over T.38 and as audio, every page compared row by row with what the printer made ([call-tests.md](call-tests.md)) |
