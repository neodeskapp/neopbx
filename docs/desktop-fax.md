# Print to fax from the desktop

The desktop app ([apps.md](apps.md)) brings a printer named **NeoPBX Fax**. A person prints from any
program to it; the app shows the pages, asks for the number and sends them as a fax through the
phone system they are signed in to, over the send route of [fax.md](fax.md). No driver is
installed: the printer is an IPP Everywhere printer that the app serves on the loopback address,
and each system's own driverless printing drives it.

The code is in `apps/desktop/src/fax`:

| File | What it is |
|---|---|
| `ipp-codec.ts`, `ipp-printer.ts`, `ipp-server.ts` | The printer: IPP's encoding, the operations and attributes of an IPP Everywhere printer, and the HTTP side on 127.0.0.1 |
| `raster.ts`, `fax-page.ts`, `ccitt.ts`, `fax-convert.ts` | Printed pages to fax pages: PWG raster, Apple raster (URF) and JPEG read, scaled to the fax line, coded as MH and written as the TIFF the send route takes, in a worker thread |
| `printer-setup.ts`, `cups.ts` | The printer put into the system and taken out: CUPS on Linux and macOS, Windows' IPP class driver |
| `fax-queue.ts`, `fax-service.ts`, `fax-client.ts`, `fax-numbers.ts`, `fax-store.ts` | Printouts waiting, the window, sending, following the fax to its end, the printer's own settings |
| `../pages/fax.html`, `../pages/fax.ts` | The window |

## How to print to fax

1. Sign in to a phone system in the app where you may send faxes: a fax box you read, or the
   permission `fax.send` for a department's boxes, and an extension of your own.
2. Print from any program and pick the printer **NeoPBX Fax**. Pick the paper as for a letter, A4
   or Letter, portrait or landscape.
3. The window **Send as fax** shows the pages. Type or paste the number, or pick one of your recent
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

## What each system needs

| System | How the printer gets there | Rights | What the installers do |
|---|---|---|---|
| Linux | A CUPS queue `NeoPBX_Fax_<account>`, shown as "NeoPBX Fax", whose driver CUPS builds from the printer itself (`ppd-name everywhere`). The app adds it over cupsd's local socket. | An account in CUPS's admin group (`lpadmin` on Debian and Ubuntu, where the first account is a member) adds it without a password. Any other account sees "Your account may not add printers. An administrator can allow it once." and **Set up the printer**, which asks for an administrator's password (pkexec) once and adds the account to the group. Without CUPS the app says to install it. | Removing the deb or rpm takes every account's fax queue out of CUPS; an upgrade keeps them. The AppImage has no uninstall step: turn the printer off in the settings before deleting it. |
| macOS | The same CUPS queue; macOS builds the driver from the printer as for any AirPrint printer. | Administrators add it without a password. A standard account gets **Set up the printer**, which shows macOS's password dialog once and adds the account to `_lpadmin`. | None: a macOS app is removed by moving it to the Bin, which runs nothing. Turn the printer off in the settings first, or remove it in System Settings, Printers. |
| Windows 10 and 11 | A printer on Windows' own IPP class driver (`Add-Printer -IppURL`), with no driver to download. Its security descriptor lets only this account print to it. | Windows adds local printers only for administrators: the app tries with the account's rights, and when Windows refuses, **Set up the printer** asks for elevation (UAC) once. | Uninstalling runs the app with `--fax-printer-remove`, which removes this account's printer (with UAC when Windows asks). An update keeps it. |

The builds are unsigned (P60). Nothing of the printer needs a signature: Windows' IPP class driver
and CUPS's driverless printing are the systems' own. Unsigned builds still bring the warnings of
[apps.md](apps.md#signing-notarising-and-updates) when they are installed.

## Only this person's printouts

- The printer listens on 127.0.0.1 only, on a port of its own (20000 to 32000, kept in the app's
  data), and refuses requests whose Host is not the loopback address, so nothing from the network
  and no web page reaches it.
- Every print job needs the account's secret (32 random bytes): in CUPS as the password of the
  printer's address, which CUPS shows to no other account (`lpstat -v` shows
  `ipp://127.0.0.1:<port>/ipp/print`); on Windows in the address's path. Without it the printer
  answers what it is and takes nothing.
- On a computer with several signed-in accounts each has a printer of its own. Another account
  cannot print through it: CUPS takes jobs for the queue only from its account
  (`requesting-user-name-allowed`), and the Windows printer's security descriptor grants printing
  to its account only. The second one to set up gets the name "NeoPBX Fax (<account>)".
- The secret is never on a command line another account could read: CUPS gets it over its socket,
  PowerShell reads its script from standard input, and only the elevated PowerShell of a UAC
  prompt has it in its arguments, which only administrators read.
- Printouts are held in memory only, from the moment they arrive until they are sent or
  cancelled; nothing of them is written to disk. The printer's settings (secret, port, UUID, the
  last phone system and box) are in `fax-printer.json` in the app's data, readable by the account
  only.

On Windows the address with the secret is readable to the computer's other accounts through the
list of printer ports. A program of another account that reads it can still not use the printer
(its security descriptor), but could send a document straight to the loopback port; #1082 follows
that up.

## Limits

The printer takes documents up to 512 MB after decompression and 200 pages; the app holds at most
1000 pages waiting. A fax goes out only within the phone system's limits (`GET /api/fax/limits`,
50 pages and 20 MB by default): the window says "This fax has 60 pages. Fernhill IT sends at most
50." before anything is sent. The number is checked as the server checks it first (digits, `*`,
`#`, a `+` only in front, the separators people type, 2 to 32 characters); emergency numbers and
the outbound rules are the server's to check, and its refusal shows as it comes.

## The pages

The printer offers PWG raster (sgray_8, srgb_8 and black_1) and Apple raster at 300 dpi, and JPEG,
with gzip and deflate. It offers A4 and Letter, portrait and landscape (A4 first, Letter first where
people print on Letter), with margins of 1/6 inch, so programs keep their content where a fax
machine prints it. Every page becomes a fax page 1728 pixels wide at 204 dpi and 196 lines an inch
(fine): A4 keeps its size, centred on the fax line; Letter, a little wider than the line, is scaled
to fit whole; a page that lies on its side is turned to stand upright. Text is cut black or white
at the middle; a page that is mostly a picture is drawn in dots (Floyd and Steinberg). The pages go
to the server as one TIFF of MH-coded pages, which the server reads page by page
(`fax/document`, ReadTIFF). All of this is the app's own code under AGPL-3.0; no tool of the
computer is called.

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
`fax.send` reaches), `GET /api/fax/limits`, `GET /api/faxes?direction=out` (recent numbers),
`GET /api/phonebook?search=` (contacts with a fax number), `POST /api/faxes` and
`GET /api/faxes/{id}` to follow the fax.

## Tests

| Where | What |
|---|---|
| `tests/unit/fax-ipp.test.ts` | The IPP encoding with hostile messages, the printer's operations and refusals (no secret, too large, a gzip bomb, another format, bad requests), the loopback server with the secret in the path and as the password, the Host check and the size limit |
| `tests/unit/fax-pages.test.ts` | PWG raster in three colour kinds and Apple raster read back pixel for pixel, hostile raster, A4 and Letter on the fax line with the frame at the margins intact, landscape turned upright, MH and TIFF round trips, golden pages (`tests/unit/golden/fax-pages.json`) |
| `tests/unit/fax-parts.test.ts` | Number checks as the server's, pasting, waiting and joining printouts, the settings file and its rights, the policy, CUPS's address and admin group, the Windows security descriptor, the client of the server's routes |
| CI, repo checks | `ipptool` with `ipp-1.1.test`, `ipp-2.0.test` and `ipp-everywhere.test` against the printer (`tools/fax-printer.ts`), with sample documents from `tools/ipp-samples.sh` |
| `e2e/fax-printer.spec.ts`, CI job `apps` on Linux | The app with the seeded server and a fake second system, the printer in a real CUPS, documents printed with `lp`, the window driven like a person, the fax checked page by page in the server's PDF of it; landscape and Letter; a system one is signed out of; signing out takes the printer away; removing the deb takes the queues out |
| `e2e/fax-installed.spec.ts`, CI job `desktop-fax` on Windows and macOS | The installed app with the fake phone system of `e2e/fake-pbx.ts`: the printer in the system, a print from Notepad or `lp` into the window and to the system, a second account of the computer refused, signing out and back in, uninstalling on Windows |
| `neopbx-server/console/fax_routes_test.go` | `sendable=true` in two departments |

The trip of a printed fax on from the server through Asterisk to the carrier simulator is not
part of these tests; `calls/fax_test.go` covers it from the server's TIFF on (#1083).
