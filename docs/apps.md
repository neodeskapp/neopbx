# The desktop app and the browser extension

Two apps that bring the phone system to the desktop:

- **The desktop app** (`apps/desktop`) shows the server's web caller (`/phone`, [web-caller.md](web-caller.md))
  in its own window, on Windows, macOS and Linux, and adds what a browser tab cannot: a tray icon,
  phone links, a shortcut, starting at sign-in and an incoming call window on top.
- **The browser extension** (`apps/browser-extension`) turns phone numbers on web pages into links
  and calls them through the API from the person's own extension, in Chromium browsers (Chrome,
  Edge, Brave, Opera) and Firefox.

Both take their texts from the server's language files (keys `desktop.*`, `extension.*` and
`apps.*`, all 26 languages) at build time and show the system's language. Neither loads code
from anywhere at run time.

## The desktop app

Electron 45, because WebRTC must behave the same on every system. The app is the web caller in a
window; calls, the microphone, contacts and history are the web caller's.

### What it does

| | |
|---|---|
| First start | A page asks for the server's address and checks it: an address without a scheme gets `https://`; plain `http` only for this computer (`localhost`, `127.x`); `GET /api/health` must answer `product` `neopbx`. Then the server's `/phone` opens, and the person signs in there (password, passkey or single sign-on). |
| Window | The web caller. Closing it keeps the app in the tray, so calls still ring; Quit in the tray ends it. One instance: starting it again shows the window. |
| Tray | The phone's state (Ready to call, Connecting, Not connected, In a call, A call is ringing), Show NeoPBX, Settings…, Quit. |
| Phone links | The app is the system's handler of `tel:` and `callto:` links (a setting, on by default). A link puts its number on the dial pad, ready to call with Enter. |
| Shortcut | `CommandOrControl+Shift+D` by default (a setting, empty for none) calls the selected number at once: on Linux the selection itself, on Windows and macOS the clipboard (copy the number first). Without a number in it, a notification says so. Some Wayland desktops do not let apps take global shortcuts. |
| Incoming calls | While a call rings and the window is not in front, a small window on top of everything says who calls with Answer and Decline (Escape declines). Answer brings the window to the front. |
| Mini window | The web caller's mini window (Mini window on the call screen) is a 320 by 120 window that stays on top of other windows: the name, the time, Mute, Hold and Hang up, or Answer and Decline while a call rings. It opens at the bottom corner of the main screen, or where it was last moved to while that place is still on a screen, and closes when the last call is over. The app lets only the main window's blank window named `neopbx-mini` through (`src/mini.ts`); the page draws into it ([caller-design.md](caller-design.md)). |
| Page for incoming calls | A setting: a web address with `{number}` (a search in a customer system) opens in the default browser once for each call that starts ringing. |
| Start at sign-in | A setting: Windows and macOS through the login item, Linux with an XDG autostart entry (`~/.config/autostart/neopbx.desktop`). The app then starts in the tray. |
| Notifications | The web caller's notifications are the system's own. |
| Server unreachable | A page says so, with Try again and Change server…. |

Command line, for deployment and tests:

| Argument | Effect |
|---|---|
| `--server=https://pbx.example.com` | On the first start, checks and uses this server without asking (an installer, Intune or a group policy can set it). |
| `--hidden` | Starts in the tray, as the autostart entry does. |
| `--profile=DIR` | Keeps the app's data in `DIR` instead of the system's app data folder. |
| a `tel:` or `callto:` link | Puts its number into the dial field. |

### Security

The app follows every point of [Electron's security checklist](https://www.electronjs.org/docs/latest/tutorial/security):

- Every window is sandboxed (`app.enableSandbox()`, `sandbox: true`), with context isolation and
  without Node.js; no `webviewTag`, no experimental features, `webSecurity` on, no insecure content.
- The app's own pages (first start, settings, incoming call) come from its own scheme
  `neopbx-app://pages/` with a strict Content Security Policy (`default-src 'none'; script-src 'self'; ...`),
  not from `file://`. The scheme serves only the files of the build's `pages` folder.
- The main window loads only the configured server's origin. A navigation or a redirect anywhere
  else opens in the default browser (`https`, `http` and `mailto` only; any other scheme is
  refused), and new windows are never made. A sign-in through an identity provider may leave the
  server: from the server's `/api/auth/oidc/` path, other `https` pages may load for ten minutes
  until the provider sends the person back. Webviews are refused.
- Permissions only for the server's origin: the microphone for audio (never the camera, never the
  screen), notifications, the choice of speaker and writing to the clipboard. Everything else and
  every other origin is refused; devices (USB, HID, serial) are refused.
- The bridge (below) exists only on the server's own pages, and the main process checks every
  message again, including which window sent it.
- The server's address is sealed with the system's key store through Electron's `safeStorage`
  (Keychain, the Windows data protection API, the Secret Service or KWallet). Without a key store
  the settings file says the address is plain; it is no secret. The app keeps no password and no
  token: the session is the web caller's own cookie, in the app's own partition, encrypted by
  Chromium's cookie encryption.
- Packaged builds set Electron's fuses: no running as plain Node.js, no `NODE_OPTIONS`, no
  inspector arguments, the app only from its asar with the integrity check, cookies encrypted.

`apps/desktop/src/policy.ts` holds the navigation and permission rules as plain functions; the
unit tests check them, and the browser tests check them in the running app.

### The bridge

The preload puts `window.neopbxDesktop` into the server's pages. The web caller connects to it in
`web-ui/src/lib/desktop/bridge.ts`; in a browser there is no bridge.

| Member | Direction | What it does | Checked |
|---|---|---|---|
| `version` | | `1` | |
| `onDial(listener)` | app to page | A number to call (`call: true`, the shortcut) or to put into the dial field (`call: false`, a phone link). Returns the function that stops listening. A number that arrives before the web caller listens waits (the last three). | `number` is `+`, digits, `*` and `#`, at most 32; `call` is a boolean |
| `onCallAction(listener)` | app to page | Answer or Decline in the incoming call window: `{ action, call_id }`. | `action` is `answer` or `decline`; `call_id` 1 to 128 of `A-Za-z0-9._:-`; the call must be one the page reported as ringing |
| `reportState(state)` | page to app | The phone's state: `{ registration, in_call, ringing: [{ call_id, number, name }] }`. It drives the tray, the incoming call window and the page for incoming calls. The web caller reports only changes. | `registration` is one of the softphone's states; at most ten ringing calls; numbers at most 64 and names at most 80 characters without control characters |

### Building and testing

```sh
cd apps/desktop
npx -y npm@11.6.2 ci
npx tsc --noEmit
npx vitest run                     # the main process logic
node build.ts                      # dist/: main process, preloads, pages, texts
npx electron .                     # runs it
NEOPBX_URL=... E2E_SECRETS_DIR=... xvfb-run -a npx playwright test
npx electron-builder --publish never -c.extraMetadata.version="$(cat ../../VERSION)"
```

The browser tests (`e2e/desktop.spec.ts`) drive the app with Playwright's Electron support against
the `main` instance of the test stack ([test-stack.md](test-stack.md)): the first start refuses a
plain-http address and a server that is no NeoPBX server, the web caller opens and signs Ben
Schulz in, a `tel:` link reaches the dial pad through the bridge, the mini window stays on top at
the screen's corner and opens where it was moved to, other sites go to the browser,
the microphone is granted and the camera is not, the incoming call window answers through the
bridge, and the page for incoming calls opens. A real call through Asterisk in the app is not part
of them: the web caller's calls are tested in the browser call tests.

CI (job "desktop app and browser extension") runs the checks and the browser tests on Linux and
builds the installers on Linux (AppImage and deb), Windows (NSIS) and macOS (dmg) as the artifacts
`desktop-Linux`, `desktop-Windows` and `desktop-macOS`.

### Signing, notarising and updates

The installers are unsigned: Windows SmartScreen and macOS Gatekeeper warn about them. Signing
needs the owner's keys, which plug into electron-builder through its environment variables:

| System | Variables |
|---|---|
| Windows | `WIN_CSC_LINK` (the code signing certificate as a base64 `.pfx` or a path) and `WIN_CSC_KEY_PASSWORD` |
| macOS | `CSC_LINK` and `CSC_KEY_PASSWORD` (the Developer ID Application certificate), then for notarising `APPLE_ID`, `APPLE_APP_SPECIFIC_PASSWORD` and `APPLE_TEAM_ID` with `mac.notarize: true` in `electron-builder.yml` |
| Linux | none for the AppImage and the deb; their checksums can be signed with the release key once it exists |

Once the keys are GitHub secrets, the CI job drops `CSC_IDENTITY_AUTO_DISCOVERY: 'false'` for the
release build. Updates need signed releases too: `src/updater.ts` is the seam (an `Updater` with
`check` and `install`), and the app ships with `NoUpdater`, so it never downloads code.

## The browser extension

A Manifest V3 WebExtension from one source: `node build.ts` writes `dist/chromium` (a service
worker) and `dist/firefox` (an event page, Firefox 128 or newer).

### Permissions

| Permission | Why |
|---|---|
| `activeTab` | "Find numbers on this page once" and the context menu work on the page the person is on, without a host permission |
| `contextMenus` | "Call the selected number" |
| `scripting` | Registers the content script for the sites the person switched on, and shows the result line on a page |
| `storage` | The server, the token and the settings, in this browser profile only |
| Optional host permissions | Asked for one site at a time: the server at the pairing, and each site the person switches on in the popup. "Every site" only when the person chooses it in the settings, with the browser's own question |

The extension never asks for every site by default and has no remote code.

### Pairing

The device flow of RFC 8628, with a code the person types:

1. Settings: the person types the server's address. The browser asks for access to that server.
   `GET /api/health` must answer `product` `neopbx`.
2. The extension makes a random poll secret (32 bytes, base64url) and starts a pairing with it
   (`POST /api/clicktocall/pairings`, the secret as `Authorization: Bearer`). It shows the code
   (`WDJB-MJHT`) and opens the server's page Click to call (`/click-to-call`).
3. The person signs in there, types the code, sees which browser asks and from which address,
   and approves or denies. Only someone who sees the extension's screen knows the code, so a
   link alone cannot pair anyone.
4. The extension polls (`POST /api/clicktocall/pairings/{id}/token`, every three seconds) and
   gets the token once. A pairing lasts ten minutes: after that it gives no token, approved or
   not.

The token is an API token with the purpose `click_to_call`: it holds no permission and reaches only
`GET /api/clicktocall/me`, `GET /api/clicktocall/calls`, `POST /api/clicktocall/call`,
`GET /api/tokens/current` and revoking itself; every other route answers 403 `token_purpose`. It
works 365 days. The page Click to call lists the paired browsers with End access…; they also show
under API tokens. Unpair in the extension's settings revokes the token and drops the server's host
permission.

### Numbers on pages

`src/detect.ts`, with the server's number plans (`neopbx-server/numbering/countries`) built in. The
national form is the one of the browser's region (`de-AT` is Austria), else Germany. Conservative,
because a link on a price is worse than a number left as text:

- international with a plus, 8 to 15 digits: `+49 30 23125000`, `+49 (0)30 23125-000`;
- international with the plan's prefix and a separator: `0049 30 23125000`;
- national with the national prefix, a separator other than a dot, and the plan's length:
  `030 23125000`, `(030) 2312-5000`, `030/23125000`.

Refused: dates, versions and addresses with dots, a currency or unit next to it, a decimal number,
a range (` - `), a run glued to a word, digits without any separator, and a run after a word that
names an id (order, invoice, IBAN, customer, ticket, ...) unless a phone word (Tel, phone, Fon,
mobile, ...) stands there too. Links, form fields, code, editable text and hidden text keep their
numbers; a page gets at most 500 links. The links are `tel:` links with a dotted line in the page's
own colour; a click calls through the extension, and so does a click on a `tel:` link the page has
itself. Only a click the person makes calls: a click a page's script makes calls nothing, and
neither does a link of the page that copies the extension's marking. The server's own pages never
get links.

Where links appear:

- **Only on sites I switch on** (the default): the popup's switch "Find numbers on <site>" asks the
  browser for that one site. The settings list the sites with Remove.
- **On every site except blocked ones**: the browser asks once for every site; the settings keep a
  block list.
- **Find numbers on this page once** in the popup works on any page through `activeTab`.

### Calling

A click on a link, "Call the selected number" in the context menu, the popup's number field and Call
back in its list all place the call with `POST /api/clicktocall/call`: the person's phones ring (or
the one chosen under Ring in the settings), and once one answers the number is dialled from there
with every rule of a dialled call. A line on the page says "Your phone rings. Answer it to call
…", or the server's reason why not. A token the server refused (401) marks the pairing as ended.

### Building and testing

```sh
cd apps/browser-extension
npx -y npm@11.6.2 ci
npx tsc --noEmit
npx vitest run
node build.ts --zip                # dist/chromium, dist/firefox and a zip per browser
node build.ts --test               # the test build: it may reach 127.0.0.1 without asking
E2E_LIVE_URL=... E2E_LIVE_SECRETS_DIR=... npx playwright test
```

The browser tests (`e2e/extension.spec.ts`) load the unpacked test build into Chromium against the
`live` instance of the test stack (with the simulated Asterisk): pairing with the code approved on
the console page, links on a test page (and none on a price, a date or an order number), a call
from a link and one from the page's own `tel:` link, the popup's account, number field and last
calls, and unpairing, after which the server refuses the token. CI keeps the zips as the artifact
`browser-extension`. Publishing in the Chrome Web Store, Microsoft Edge Add-ons and Firefox Add-ons
needs the owner's developer accounts.

## The server's side

| Route | Who | |
|---|---|---|
| `POST /api/clicktocall/pairings` | the extension, with its poll secret | Starts a pairing. As many per address in 15 minutes as `NEOPBX_RATE_LIMIT_LOGIN` allows sign-in attempts. |
| `POST /api/clicktocall/pairings/{id}/token` | the extension, with its poll secret | The pairing's state, and the token once. |
| `POST /api/clicktocall/pairings/check` | a browser session | The pairing that waits for a code. |
| `POST /api/clicktocall/pairings/approve` | a browser session with an extension | Approves it. |
| `POST /api/clicktocall/pairings/deny` | a browser session | Denies it. |
| `GET /api/clicktocall/me` | any sign-in | The account, its extension and the extension's devices with their registration. |
| `GET /api/clicktocall/calls` | any sign-in | The last calls of one's own extension. |
| `POST /api/clicktocall/call` | any sign-in | Calls a number from one's own extension. |

The code is checked like a sign-in: a person may send twice `NEOPBX_RATE_LIMIT_LOGIN` codes in 15
minutes. The store keeps only the SHA-256 of the poll secret and of the code
(`click_to_call_pairings`, deleted a day after they ran out). Audit entries:
`clicktocall.pairing_approved`, `clicktocall.pairing_denied`, `clicktocall.token_issued` and
`call.started` (with `via` `click_to_call`). The code is in `neopbx-server/clicktocall` and
`console/routes/clicktocall`; the page is `web-ui/src/routes/(console)/click-to-call`.
`GET /api/health` answers `product` `neopbx` for both apps.

The web caller takes `/phone?dial=<number>` too: the number goes into the dial field, ready to
call.

## Not built yet

- Signed and notarised installers, and updates (the seam is there): #525.
- Publishing the extension in the stores: #526.
- A real call through Asterisk inside the desktop app in its browser tests: #527.
- An MSI and policies for mass deployment: #529.
- Setting up the phone apps by QR code from the desktop app, which waits for the web caller's QR
  sign-in (#397): #530.
- Themes of its own: the app follows the system's light or dark mode and the web caller's theme.
- The page for incoming calls opens when a call rings; opening it once a call is answered: #528.
