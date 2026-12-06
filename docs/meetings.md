# Video meetings

NeoPBX holds video meetings in the browser: personal rooms, scheduled and ad hoc meetings, guests
by link, a lobby, dial-in and dial-out by phone and recording. The media runs through a separate
SFU (selective forwarding unit) next to the server and Asterisk. The server decides who may join,
issues the SFU's tokens and writes the SFU's configuration.

## The spike: which SFU

The plan named LiveKit as the first candidate. Jitsi is the alternative that is serious for a
self-hosted product: mature, Apache-licensed, used for exactly this. mediasoup was left out
because it is a library (Node or Rust) without signalling, rooms or a recorder, so NeoPBX would
have to write the SFU server around it.

Checked on 2026-12-06 against the projects' repositories, release pages and sample configs.

| | LiveKit | Jitsi |
|---|---|---|
| Server | livekit-server v1.13.11 (2026-10-25), Go, one static binary, image 41 MB | jitsi-videobridge, stable 11509 (2026-11-16), Java; with Prosody (XMPP, Lua) and Jicofo (Java) |
| Licence | Apache-2.0 (server, SIP, Egress, JS client) | Apache-2.0 (videobridge, Jicofo, Jigasi, Jibri, lib-jitsi-meet) |
| Processes for one node | one; no Redis on a single node | three (Prosody, Jicofo, videobridge), plus the web app |
| Ports | 7880 TCP (API and signalling, here on 127.0.0.1 behind the server), a UDP range for media, 7881 TCP for ICE over TCP | 10000 UDP for media, 4443 TCP, Prosody's 5222/5280 on the host |
| TURN | built in (`turn:` with UDP 3478 and TLS 5349), or any TURN server with a shared secret | a separate coturn |
| Tokens | JWT (HS256) with the room and the rights (publish, subscribe, data, sources) in the claims; the server's own key | JWT through a Prosody token module, rights mostly host or not |
| Moderation from the server | RoomService over HTTP (Twirp, JSON): mute a track, remove a participant, update rights and attributes, send data; removed tokens can be revoked (`token_revocation`) | through XMPP as a moderator, no plain HTTP API |
| Recording | Egress v1.15.0 (2026-10-06): a separate service, needs Redis; room composite records the meeting through headless Chrome and GStreamer, an audio-only composite runs without Chrome; image 1.25 GB | Jibri: Chrome and ffmpeg, one Jibri per recording at a time, needs the kernel's ALSA loopback module per instance |
| Phone dial-in | LiveKit SIP v1.25.0 (2026-11-16): Go with libopus, needs Redis; takes SIP calls into rooms by dispatch rules, mixes the room for the caller; image 65 MB | Jigasi (Java): SIP into a conference through XMPP |
| JavaScript client | livekit-client 2.24.1 (2026-11-14), Apache-2.0, TypeScript; the minified build is 620 kB, 158 kB with gzip; loaded only by the meeting page | lib-jitsi-meet, Apache-2.0, larger and tied to Jitsi's XMPP signalling |
| Release pace | server and client every one to three weeks | monthly stable tags |

### Choice

LiveKit, pinned to:

| Part | Pin | Why it is there |
|---|---|---|
| livekit-server | v1.13.11 | The SFU |
| livekit/sip | v1.25.0 | The room's side of a phone caller (below) |
| livekit/egress | v1.15.0 | Recording |
| Valkey | 9.1.4 | The bus LiveKit SIP and Egress need (`redis:` in their configs) |
| livekit-client | 2.24.1 | The meeting page |

Each pin is older than two weeks on the day it was chosen. Valkey replaces Redis because Redis 7.4
and later are not under an open-source licence compatible with shipping it next to AGPL code;
Valkey is BSD-3-Clause and speaks the same protocol.

Why LiveKit over Jitsi:

- It is one Go process that runs without anything else for video meetings, and it is configured
  by one YAML file the server writes. Jitsi needs three Java and Lua processes before a single
  meeting runs.
- The server keeps full control: rooms are created only by the server (`auto_create: false`),
  tokens carry exactly the rights the server decided, and the server mutes, removes and changes
  rights over plain HTTP. Jitsi's moderation goes through XMPP.
- Recording and dial-in are optional processes next to it, each turned on only when needed.

What LiveKit costs: Egress is a large image with Chrome, and Egress and SIP need a Redis-protocol
bus. Both are optional; a server with only video meetings runs livekit-server alone.

### Dial-in: LiveKit SIP behind Asterisk

The plan asks for Asterisk to bridge phone callers. Two ways were weighed:

1. The Go server joins the room as a WebRTC participant (pion) and passes audio between the room
   and an Asterisk external media channel. It would have to mix every participant's Opus track
   into one stream for the caller, which needs an Opus decoder; the server is built without cgo.
2. LiveKit SIP as the room's side: Asterisk keeps the phone side (the DID, the trunk, the IVR that
   asks for the meeting number and PIN, the outbound rules for dial-out) in NeoPBX's engine, and
   then bridges the caller with a second leg that it dials to LiveKit SIP on 127.0.0.1. LiveKit
   SIP mixes the room for the caller and publishes the caller's audio into the room.

NeoPBX takes the second way. Nobody outside the machine reaches LiveKit SIP: it listens on
127.0.0.1 only and accepts calls only from Asterisk's address. Its own outbound calling is not
used; dial-out is an outbound call of NeoPBX's engine with the organiser's rights, bridged the
same way.

### Recording: Egress

Egress records a meeting as one file: a room composite (video grid with audio) through headless
Chrome, or audio only without Chrome. The files go into the server's data folder. A headless path
of NeoPBX's own (a recorder that joins the room) was not chosen: it would need the same WebRTC and
codec stack in the Go server that dial-in avoided.
