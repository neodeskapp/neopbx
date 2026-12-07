# The web caller

The web caller is NeoPBX's phone in the browser. This page describes its core: the SIP library
it is built on, the socket that carries its SIP to Asterisk, the short-lived credentials of a web
device, the softphone library, the app people use (`/phone`) and the browser call tests. Push and
installing the app are in [web-push.md](web-push.md), the phonebooks in [phonebook.md](phonebook.md).

```
Chromium, Firefox, Safari                    neopbx-server                       Asterisk
  softphone (web-ui/src/lib/softphone)
    JsSIP  ── wss://<console>/ws/sip ──▶  console/sipws  ── ws://127.0.0.1:8088/ws ──▶ res_pjsip_transport_websocket
    RTCPeerConnection ◀──────────── ICE, DTLS-SRTP, Opus or G.711 ────────────────▶ res_rtp_asterisk (10000-10999)
```

SIP goes through the server, on the console's own origin and certificate. Audio does not: it runs
between the browser and Asterisk's RTP ports with ICE and DTLS-SRTP, and Asterisk transcodes Opus
to the phones' G.711 with its Opus module (`codec_opus_open_source`, decision P28).

## The SIP library: JsSIP

The plan asked for SIP.js or JsSIP, chosen by a spike. JsSIP is pinned at 3.14.0 in
`web-ui/package.json`.

| | JsSIP 3.14.0 | SIP.js 0.21.2 |
|---|---|---|
| Maintenance | Released 2026-12-01, the release before on 2026-10-20; commits in the week of this spike; 22 open issues | Last release 2022-10-27; since then only merged pull requests for docs and small fixes; 99 open issues |
| Licence | MIT | MIT |
| TypeScript | Written in JavaScript with hand-written type files that cover the API we use | Written in TypeScript |
| Size | 290 kB minified with sdp-transform, events and debug, 56 kB with Brotli; loaded only by pages that use the web caller | 1.25 MB unpacked package without dependencies; not built here |
| With Asterisk 24 over WebSocket | Registers, calls both ways, re-INVITEs and BYE over the proxied socket, checked by the browser call tests | Not run |
| Hold | `hold()` and `unhold()` send a re-INVITE with sendonly and sendrecv; the far end's hold is reported | Through session description handler modifiers in the application |
| REFER | `refer(target, { replaces })`, with the NOTIFY results as events; 3.14.0 fixed the Replaces tags of an attended transfer from a call the browser took | `refer()` on a session |
| DTMF | RFC 4733 through the RTP sender's `insertDTMF`, or SIP INFO | RFC 4733 through the session description handler, INFO through `info()` |
| ICE restart | `renegotiate({ rtcOfferConstraints: { iceRestart: true } })` | An invite with `iceRestart` in the offer options |
| Reconnect | Reconnects the socket by itself with a growing pause between a minimum and a maximum, keeps calls while the socket is down, and registers again once it is back | `reconnect()` by the application, with a fixed delay and a number of attempts |
| Testing | The adapter is one file (`jssip.ts`) behind the softphone's own port; unit tests replace JsSIP with a stand-in | Would be the same: the port hides the library |

JsSIP is chosen because it is maintained and released now, it already does what the softphone
needs on its own (reconnect, re-registration, keeping calls across a lost socket), and it was
shown to work against NeoPBX's Asterisk in the browser call tests. SIP.js was judged from its
source and its release history, not run against Asterisk. The softphone talks to the library only
through `sip.ts`, so a switch later means one new adapter file.

JsSIP and the packages it brings (sdp-transform, events, debug, ms) are MIT and listed in
[THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md); the build's licence check passes them.

## The socket: `/ws/sip`

`neopbx-server/console/sipws` registers the socket `GET /ws/sip?device=<device_id>` on the
console's port. It answers only an upgrade that:

- comes from the console's origin (or one of `NEOPBX_WS_ALLOWED_ORIGINS`), checked by the socket
  registry;
- carries the session cookie of an active session of an active account, not one that signs in as
  someone else and not one that must set up a second factor first, from an address the console's
  allow list takes;
- asks for the subprotocol `sip` (RFC 7118);
- names a web device of that account that is switched on and whose credentials have not run out.

It then opens a WebSocket with the subprotocol `sip` to Asterisk's WebSocket transport on the
address of `NEOPBX_ASTERISK_ARI_URL` (path `/ws`, loopback only) and passes each message on in
both directions. Refusals before the handshake: 401 signed out or credentials expired, 403
disabled or not allowed, 404 not the person's device, 400 without the subprotocol, 503 Asterisk
off or not answering.

What the socket holds a browser to:

| Rule | Limit | When broken |
|---|---|---|
| Message size from the browser | 64 KiB | close 1009 |
| Messages from the browser | 20 per second on average, 60 at once | close 1008 |
| What the browser sends | a CRLF keep-alive, a SIP response, or a request of a method a web caller uses (REGISTER, INVITE, ACK, BYE, CANCEL, OPTIONS, INFO, UPDATE, REFER, NOTIFY, SUBSCRIBE, MESSAGE, PRACK); its header lines end in CRLF and carry From and To once; a request outside a dialog names the device's own user in From, and credentials name the device's user | close 1008 |
| Sockets per device | one; a newer one closes the older | close 4000 |
| The session | checked again every 5 seconds; a sign-out, a disabled account or the start of signing in as someone else closes the socket | close 4401 |
| The device | checked again every 5 seconds; disabled or gone closes the socket | close 4403 |
| Asterisk | its side closing or failing closes the browser's | close 1013 |

Credentials that run out do not close an open socket: calls go on, and the next REGISTER needs
the new password. An open socket counts as activity for the session's idle time, so a long call
does not sign anyone out; the session's absolute end still applies.

Asterisk sees every web caller from the server's loopback address, each on its own connection.
Validate in astconf refuses a trunk whose addresses include Asterisk's HTTP server, so no request
of a web caller can be taken for a trunk's.

Metrics (with `NEOPBX_METRICS_ASTERISK`): `neopbx_asterisk_ws_sockets` (open now),
`neopbx_asterisk_ws_messages_total` and `neopbx_asterisk_ws_bytes_total` by direction,
`neopbx_asterisk_ws_refused_total` and `neopbx_asterisk_ws_closed_total` by reason. The log
names a socket's device when it opens and closes, and why; it never logs a message.

## Credentials of a web device

`POST /api/webcaller/credentials` (browser sessions only, no permission: a person calls from
their own extension) answers the device's SIP user `dev-<device_id>`, its password, the
extension, the display name, the host for SIP URIs and when the password stops working. While
more than half of the password's time (12 hours) is left the same password comes back; otherwise
the server makes a new one, writes the audit entry `webcaller.credentials_issued` and the old one
stops working. The softphone asks again when 40 % of the time is left.

The route and the socket get web devices from the interface `sipws.Devices`. The server gives
them core calling's store (`calling.Store.IssueWebCredential` and `WebDevice`, wired in
`console.New`); `MemoryDevices` stands in for the browser call tests, which write Asterisk's
configuration themselves. What the store does (#214):

- `Issue(ctx, accountID)`: find the account's extension and its web device (kind `web`,
  transport `ws`), and make one named "Web caller" when there is none. With more than
  `sipws.ReuseAbove` left on the current password, return it with `Issued` false. Otherwise store
  a new random password, sealed, with `credential_expires_at` = now + `sipws.CredentialTTL`, in
  one transaction, and return it with `Issued` true. `ErrNoExtension` without an extension,
  `ErrDisabled` when the device or the extension is switched off.
- Return only once Asterisk has the new password: apply the configuration through
  `pbx.Service` and wait for the reload, so the browser's REGISTER right after the answer works.
- `Device(ctx, accountID, deviceID)`: `ErrNotYours` unless it is a web device of the account's
  own extension, `ErrDisabled`, `ErrExpired` after `credential_expires_at`.
- A job gives every web device whose credentials ran out a new random password nobody receives,
  and applies the configuration.

## Asterisk's side

A web device is an endpoint with `webrtc = yes`, which in Asterisk 24 turns on `rtcp_mux`,
`use_avpf`, `ice_support` and `use_received_transport`, and sets `media_encryption = dtls`,
`dtls_auto_generate_cert = yes`, `dtls_verify = fingerprint` and `dtls_setup = actpass`. Its
codecs are Opus first, then G.711. Its endpoint names no `transport`: the connection is the
WebSocket it registered over, and Asterisk finds it from the contact, which it rewrites to the
socket's address itself. With `transport = transport-ws` forced, every request Asterisk starts
(a call to the browser, a qualify OPTIONS) fails and the device shows as unavailable. It sets
`from_domain = neopbx.invalid`: otherwise Asterisk puts its host name into the From of what it
sends the browser, and a host name that starts with a digit, as a container's does, is not a valid
SIP host; JsSIP drops such a request without an answer, so the qualify fails and calls to the
browser never ring. The aor keeps one contact and replaces it on a new registration, and Asterisk
removes the contact when its WebSocket closes. Asterisk pings each WebSocket with a double CRLF
(RFC 5626) and the browser answers with one; the socket lets both through. See
[asterisk-config.md](asterisk-config.md).

## The softphone library

`web-ui/src/lib/softphone` is framework-free TypeScript; one Svelte state module sits on top.

| File | What it is |
|---|---|
| `types.ts` | The states, errors, end reasons and the snapshot pages read |
| `sip.ts` | The port to a SIP library, and `dialTarget` |
| `jssip.ts` | The port on JsSIP |
| `media.ts` | The port to the browser's media: microphone, devices, speaker, tones |
| `owner.ts` | One owner across tabs |
| `quality.ts` | Call quality from `getStats()` |
| `softphone.ts` | The state machines of registration and calls |
| `softphone.svelte.ts` | `SoftphoneState`: the snapshot as `$state` |
| `browser.ts` | The real dependencies: the credentials route, JsSIP, media, the tab lock |
| `labels.ts` | The language key and status tone of every state |

```ts
const phone = new SoftphoneState(browserSoftphoneDeps());
phone.start();                       // waits for the tab lock, then registers
const id = await phone.phone.call('202');
phone.phone.hold(id);
phone.snapshot.calls;                // what the page shows
```

Every state has a name a page turns into text with `labels.ts`:

| | States |
|---|---|
| Registration | off, other_tab, fetching_credentials, connecting, registering, registered, reconnecting, failed |
| Call | dialing, ringing_out, ringing_in, connecting, active, held, remote_held, recovering, ended |
| Microphone | unknown, asking, granted, denied, unavailable |
| Error (`SoftphoneError.code`) | no_extension, device_disabled, signed_out, replaced, registration_refused, unsupported_browser, microphone_denied, microphone_unavailable, network, server |
| End of a call | local, remote, busy, declined, not_found, unavailable, no_answer, answered_elsewhere, transferred, network, microphone, failed |

What it does:

- Registration: fetches the credentials, opens the socket and registers. A refused credentials
  request stops with its error; a server that cannot be reached is tried again with a growing
  pause. Close codes 4401, 4403, 4000 and 1008 stop it with their error; any other loss
  reconnects (JsSIP's pause grows from 1 to 30 seconds), and after two failed connects in a row it
  asks for the credentials again, which tells a sign-out from a network problem. A refused
  REGISTER takes a new password once.
- Calls: several at once. Placing or answering a call holds the current one; `switchTo` resumes
  one and holds the others. Hold and resume are re-INVITEs; the far end's hold shows as
  remote_held when it sends one.
- Mute disables the microphone track, so every call sends silence; a microphone opened while muted
  stays muted.
- Keys go out as RFC 4733 events. A browser does not hand received RFC 4733 events to the page.
- Blind transfer (REFER) and attended transfer (REFER with Replaces of the consultation call);
  both calls end as transferred when the far end reports success.
- Audio devices: the microphone can change during a call (the track is replaced, no re-INVITE);
  the speaker and the ring tone's device change with `setSinkId` where the browser has it
  (`can_choose_speaker`).
- Tones: ringback (the German one, 425 Hz, 1 s on, 4 s off) while a call rings without early
  media, and a ring tone on the chosen device. Both are generated with Web Audio; no sound files.
- The microphone is opened only for a call and closed with the last one, so the browser's
  recording mark goes away. `requestMicrophone()` asks ahead and closes it again.
- Quality: round trip, jitter, loss and codec every two seconds during a call.
- Recovery: when the socket drops during a call the call becomes recovering; the audio keeps
  flowing over its own path. Once the softphone is registered again it sends a re-INVITE with an
  ICE restart over the new socket, so Asterisk knows where the call's signalling now goes. A call
  that does not recover within 30 seconds, or whose re-INVITE fails, ends as network. A changed
  network (the browser came online again, or its connection type changed) starts a new socket at
  once while a call is up.
- One owner across tabs: the tab that holds the Web Lock `neopbx-web-caller` registers, rings and
  plays calls; the others show other_tab and take over when it closes. A tab can ask for it with
  `takeOver()` over a BroadcastChannel; the owner lets go only when it has no call. A shared
  worker cannot own the phone, because WebRTC and the microphone exist only in a page.

Unit tests are in `web-ui/tests/unit/softphone`, with fakes of the SIP port, the media and the tab
lock (`fakes.ts`).

## The app

The web caller is its own part of the web app: `web-ui/src/routes/(caller)`, at `/phone` and below,
for every signed-in person with an extension. Its look is the caller's own design, Quiet
([caller-design.md](caller-design.md)): a dial pad first, phone screens first. On a phone it is one
column with the tab bar Dial pad, Recent, Team, Chat and Voicemail; from 720 px the dial pad has
its own column; from 1100 px a third column holds the live call, the chosen item or the team's
favourites, and the top bar has the search (Ctrl+K). The gear opens the settings, which also lead
to the console. A person without an extension gets the softphone's sentence
(`softphone.error.no_extension`).

`lib/webcaller/caller.svelte.ts` holds one softphone for the tab, the person's profile
(`GET /api/webcaller/me`), the names of the numbers calls show (`GET /api/phonebook/lookup`), the
colleagues with their presence (`GET /api/presence`, again every 15 seconds and after each
`extension.presence` or `presence_changed` event of the console's socket) and the favourites.
`lib/caller/ui.svelte.ts` holds what the screens share: the typed number, the open sheet, the short
notice, what the side column shows, a transfer that asks first, recordings and since when a call
is on hold or reconnecting.

| Page | What it does |
|---|---|
| Dial pad (`/phone`) | The typed number, large, written as people read it. Up to three matches from the colleagues (with their presence), both phonebooks (searched on the server) and the recent calls, the best first: digits match numbers, extensions and names spelled on the keys, letters typed on a desktop keyboard match names; Enter calls the best match. With nothing typed the last number dialled waits as a redial row. The status and one's extension at the top on a phone. A pasted "+49 (0)30 231 25-000" becomes `+493023125000`. On a desktop `/phone` shows the recent calls next to the dial pad. |
| The call | Who, how the call came ("Called you from 030 23125 417"), the time since the answer with the quality bars; Mute, Hold, Keypad, Audio, Transfer, Add person, Record and Mini window as round controls; Hang up at the bottom. On hold the time says "On hold 00:42" and Resume is the action. A second call: the one on hold at the top with Swap, and Join where the engine can join; a call that rings during another shows a card with Decline and Hold and answer. While the socket recovers the controls are dimmed and Hang up still works. |
| Recent (`/phone/recent`) | The journal of one's own extension (`GET /api/calls?extension_id=`) by day, filtered All, Missed, Incoming or Outgoing; a call's detail with Call back, what kind of call, when, how long, and its recording when there is one (`GET /api/recordings?call_id=`). `/phone/history` leads here. |
| Team (`/phone/team`) | Colleagues with their presence, favourites first, search and favourites only; a person with Call (Pick up while a call rings there) and the favourite switch. The phonebook (`/phone/contacts`) is one row under the search. |
| Chat (`/phone/chat`) | The console's chat, one column at a time, in the caller's colours. |
| Voicemail (`/phone/voicemail`) | The messages of one's own box (`GET /api/voicemail/my-boxes`, then its messages), all, new or heard; a message with its play bar (playing marks it heard), the transcript the speech part made (docs/speech.md), Call back and Delete. |
| Settings (`/phone/settings`) | Speaker, microphone with its level and a test, the ringing device and ring tone, the phone system, the status and the forwarding rules (`/status`), notifications, push for this browser and the list of browsers, installing, the console, and the server's push settings for server.config. |

The first time a browser opens the caller it offers an audio test (speaker, microphone with its
level, a test sound, Skip or Start). When the browser blocks the microphone, a call shows what to
do and one button that asks again.

What the call screen offers follows the server (`features` of `GET /api/webcaller/me`); a control the
server cannot carry out is not shown:

- Transfer: Send now is a blind transfer (REFER). Ask first places a call to the target while the
  first waits on hold; Transfer between the two calls connects them. With the call engine
  (`features.transfer`) the app completes it through `POST /api/calls/{id}/transfer` with the
  other call's `call_id`, finding the engine's ids in `GET /api/calls/live` (`callmatch.ts`); without
  it the softphone sends a REFER with Replaces (#403).
- Join: while two calls are up and the call engine runs (`features.merge`,
  `POST /api/calls/{id}/merge`); the first call goes on with all three.
- Record: only when the server has `POST /api/calls/{id}/recording` and a link to Asterisk
  (`features.record`); the control is pressed and shows the recording's own time while it records.
  What the recording rules allow the server decides, and the page says why it refused.
- Status: when the statuses part's `GET /api/me/status` exists (`features.status`), the status shows
  on the dial pad (phone) or in the top bar (desktop) and opens the status sheet.
- Mini window: where the browser has Document Picture-in-Picture, or in the desktop app.

Favourites are the BLF keys of the person's web device (`PUT /api/devices/{id}/keys`, kind `blf`),
the model desk phones use, so they live on the server and follow the person to every browser.

Incoming calls: the softphone rings with the chosen ring tone on the chosen device; the call is
looked up, announced to screen readers at once (`webcaller.incoming.announce`, assertive), and while
the tab is hidden shown as a notification when the person allowed them. Answer takes the focus, so
Enter answers; Escape declines. Not built yet on the incoming call: Send to voicemail and Reply with
a message (#668).

One owner across tabs stays the core's: a second tab says that the phone is open in another tab
and offers "Use the phone here" (`takeOver()`).

`/phone?dial=<number>` puts a number on the dial pad, ready to call with Enter. In the desktop
app the web caller connects to the app's bridge (`lib/desktop/bridge.ts`): phone links and the
shortcut dial through it, the incoming call window answers through it, and the web caller reports
its state to the tray ([apps.md](apps.md)).

Accessibility: every control is a button with a name, toggles carry `aria-pressed`, the call timer
is a `timer`, touch targets are at least 44 px (the keys 72 px), presence marks have their word
next to them, the keyboard map is in [caller-design.md](caller-design.md), and the layout uses
logical properties for right-to-left (the dial pad keeps its order).

## The test page

`/dev/web-caller` shows the softphone's whole state and lets a person place, take, hold, switch
and transfer calls and send keys. Like the component kit it exists in the dev server and in builds
made with `NEOPBX_KIT=1`; any other build answers 404. The browser call tests drive it and read the
softphone through `window.neopbxWebCaller`.

## Browser call tests

The web caller in Chromium calls phones of the phone farm through NeoPBX's real Asterisk and call
engine, and the audio is checked by frequency on both ends.

```
sandbox network (internal: no route out)
  test process (Go, package calls/browsercalls)          Asterisk (neopbx-asterisk image)
    call engine, phone farm phones b1 and c1,              PJSIP, ws transport, RTP, Opus
    console server on HTTPS with its own certificate
    and the SIP socket, control API for the specs
  Chromium (Playwright image of the pinned version)
    web-ui/e2e/calls specs, fake microphone playing 2700 Hz
```

- Everything runs on the sandbox's internal Docker network ([call-tests.md](call-tests.md)),
  Chromium included: the Go test starts a container from `mcr.microsoft.com/playwright` of the
  version `web-ui` pins, with `web-ui` mounted read-only. Nothing in the test has a route out, so
  ICE can only pair Chromium's host candidate with Asterisk's, and RTP flows between the two
  containers. The test checks Chromium's container for a default route too.
- The console runs in the test process on HTTPS with a certificate the test makes, because the
  microphone needs a secure context; Chromium is told to accept it.
- Chromium's microphone is a WAV file with a 2700 Hz tone (`--use-file-for-fake-audio-capture`),
  a tone of the phone farm's table that no phone of the test plays. In the page a ScriptProcessor
  taps the received audio and measures the table's tones with Goertzel filters in 20 ms blocks,
  with the phone farm's thresholds; DTMF keys in the audio are detected the same way.
- The specs drive the phones through a small control API of the Go test (dial, answer, hold,
  keys, audio checks, breaking the browser's socket, Asterisk's endpoint state).

| Spec | What it shows |
|---|---|
| the browser calls a phone and both hear each other | Opus to G.711 both ways, each side hears only the other's tone |
| a phone calls the browser and both hear each other | ringing in the browser, answer, hang up from the browser |
| the browser holds and resumes, and so does the phone | music on hold on the other side, the tones again after resume |
| keys go both ways | RFC 4733 from the browser reaches the phone; the phone's keys reach the browser in the audio |
| mute sends silence | the phone hears silence, then the tone again |
| two tabs | only the first tab registers and rings; the second takes over when the first closes |
| a call goes on when the socket drops and comes back | the audio keeps flowing, the call recovers over the new socket, and the phone's hang-up reaches the browser |
| signing out ends the registration | the socket closes, Asterisk drops the contact, a call to the browser fails |
| a blind transfer hands the phone to another one | marked fixme until the engine carries out transfers (#233) |
| (the first spec) | axe finds no violation on the test page during a call |

`e2e/calls/app.spec.ts` runs the app (`/phone`, at 1280 px) the same way, through its buttons: a
call from the dial pad with Mute, Hold and Hang up; an incoming call answered with Enter on the
focused Answer button and keys from the left column; Decline; a second call during the first,
taken with Hold and answer and swapped; Send now; Ask first and Transfer (fixme until #403 in this
harness, which runs without the engine's link). Builds with the component kit expose the app's
softphone as `window.neopbxWebCaller`, so the specs use the same audio checks.

Run them (Linux, Docker, the Asterisk image, about 3.6 GB for the Playwright image):

```sh
docker/asterisk/get.sh
(cd web-ui && npx -y npm@11.6.2 ci && NEOPBX_KIT=1 npm run build)
docker pull mcr.microsoft.com/playwright:v1.64.1-noble     # the version of @playwright/test
cd neopbx-server
go test -tags browsercalls -v ./calls/browsercalls/
go test -tags browsercalls -v ./calls/browsercalls/ -calls.grep 'holds' -calls.repeat 5
```

CI runs them in the job "browser calls through Asterisk". Before this part was handed back the
set ran 20 times in a row on one stack, twice: 160 of 160 calls passed in one run and 159 of 160 in
the other, where one answered call stayed silent in the browser (#266).

## Not built yet

- STUN and TURN for browsers behind networks that block UDP to the server.
- Video calls between users (#396) and QR sign-in for the phone apps (#397).
- Choosing the calling device or outbound number, banners and branding (#402). The mini window
  covers the pop-out dialer.
- Push per status for the statuses part (#400).
