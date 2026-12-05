# NeoPBX's Asterisk build

NeoPBX runs its own build of Asterisk, never a distribution's package. One recipe in
`docker/asterisk/` builds it once per architecture (amd64 and arm64). The result is a tarball with
everything under `/opt/neopbx/asterisk`. The native install unpacks that tarball, and the container
image is built from the same tarball.

## What is pinned

| Input | Pin | Checked by |
|---|---|---|
| Asterisk 24.0.0 | `versions.env`: URL and SHA-256 of the release tarball | SHA-256, and the release signature against the Asterisk Development Team key in `keys/asterisk-release-key.asc` (fingerprint `F2FC93DB7587BD1FB49E045A5D984BE337191CE7`) |
| pjproject 2.17 | the version the release names in `third-party/versions.mak`; URL and SHA-256 in `versions.env` | SHA-256 (Asterisk's own check is MD5 only) |
| libsrtp 2.8.1 | URL and SHA-256 in `versions.env` | SHA-256 |
| libtiff | Ubuntu 22.04 source version and SHA-256 of each file in `versions.env` | SHA-256 |
| Opus codec module | commit of traud/asterisk-opus and the SHA-256 of both files | SHA-256 |
| Build system | `ubuntu:22.04` by digest in the `Dockerfile` | Docker |
| Build packages | Ubuntu archive snapshot `20261201T000000Z` in `packages.sh` | apt's signature check |
| Image base | `debian:13-slim` by digest in the `Dockerfile` | Docker |

`fetch.sh` downloads and checks all sources before anything is built. A wrong checksum, a bad
signature or a signature by another key stops the build.

The build writes fixed values into Asterisk's build information (host `neopbx-build`, user
`neopbx`, date of the 24.0.0 release) and packs the tarball with sorted names, fixed times and
owners. `share/neopbx/buildinfo.txt` in the tarball records every pin and the recipe ref.

## Building

```sh
docker/asterisk/ref.sh          # the tag of this recipe, e.g. 24.0.0-69a13acf4564
docker/asterisk/get.sh          # pull that image, or build it here; tags neopbx-asterisk:dev
docker/asterisk/get.sh --build  # always build here

# the tarball for the host's architecture into dist/
docker build docker/asterisk --target tarball --output type=local,dest=dist
# the source archives the build used into dist/src/
docker build docker/asterisk --target sources --output type=local,dest=dist/src
```

The recipe ref is the Asterisk version and the first 12 hex digits of a hash over every file in
`docker/asterisk/` except `test/` and `*.md`. Any change to the recipe gives a new ref, and only
such a change does. Other jobs call `get.sh` (after `docker login ghcr.io`) to get exactly the image
their checkout describes.

Build times of a cold build (no layer cache), tarball and image:

| Where | Time |
|---|---|
| A build machine with 12 cores | 6 min 40 s (apt 1.5 min, compile 4 min) |
| GitHub runner `ubuntu-24.04` (amd64) | 3 min 40 s |
| GitHub runner `ubuntu-24.04-arm` (arm64) | 3 min |

With the layer cache a change to the module list rebuilds only the compile step. A change to a
test or to the docs rebuilds nothing.

## Checking reproducibility

Run `docker/asterisk/test/repro.sh` to build the native-architecture tarball twice with the
layer cache disabled and compare the compressed files byte for byte. It takes about 14 minutes
on a 12-core amd64 build machine. On a difference the script reports both SHA-256 values,
changed files in the extracted trees and changes to the archive entries. This is a manual check.

The build uses fixed source paths, a fixed build time and sorted tar entries. Asterisk's XML
generator also sorts its C, C++ and XML inputs. The local and GitHub builds had different orders
in both copies of `core-en_US.xml` when the generator used the filesystem's directory order.

## The steps of the build

1. `packages.sh` installs the build packages from the archive snapshot.
2. `fetch.sh` downloads and checks the sources.
3. `build.sh` builds libsrtp against OpenSSL and rebuilds Ubuntu's patched libtiff with JBIG
   disabled. It configures Asterisk with bundled pjproject, turns every module off in menuselect and then turns on exactly the ones in `modules.txt`. It turns
   `BUILD_NATIVE` off so the code runs on every CPU of the architecture. It stops when menuselect
   cannot build a listed module (a missing dependency) and when the installed modules differ from
   the list in either direction.
4. `bundle.sh` copies every shared library the tree needs, except glibc's own, into `lib/deps`,
   sets an `$ORIGIN`-relative RPATH on every binary, strips debug information and checks that every
   library resolves inside the tree or to glibc. It checks that the rebuilt libtiff is present and
   defines the `LIBTIFF_4.0` symbol versions Ubuntu's libspandsp asks for, and that no libjbig is
   bundled. It collects each library's licence file.
5. `pack.sh` writes `buildinfo.txt` and packs the tarball.

## The tarball

```
/opt/neopbx/asterisk/
  sbin/asterisk                     launcher used on the host and in the image
  sbin/asterisk.bin, rasterisk, astgenkey
  lib/libasteriskssl.so.1, libasteriskpj.so.2
  lib/asterisk/modules/*.so          exactly the modules in modules.txt
  lib/deps/*.so*                     the libraries Asterisk needs, except glibc
  share/asterisk/                    documentation, static-http, rest-api (read-only)
  share/neopbx/openssl.cnf            OpenSSL configuration for Asterisk
  share/neopbx/modules.txt           the module list
  share/neopbx/buildinfo.txt         pins, recipe ref, architecture
  share/neopbx/libraries.txt         each bundled library with its package and version
  share/licenses/                    licences of Asterisk, pjproject and each library
```

It is built on Ubuntu 22.04, which has the oldest glibc (2.35) of the supported systems, and needs
nothing from the system but glibc. `docker/asterisk/test/distro-check.sh <tarball>` unpacks it in
plain Debian 12, Debian 13, Ubuntu 22.04 and Ubuntu 24.04 containers, starts Asterisk and runs
`test/check.sh` in each.

The RPATHs are relative, so the tree can move. The compiled-in paths below are only defaults;
NeoPBX sets each of them in `asterisk.conf` under `[directories]`:

| Setting | Default |
|---|---|
| `astetcdir` | `/etc/asterisk` |
| `astmoddir` | `/opt/neopbx/asterisk/lib/asterisk/modules` |
| `astdatadir` | `/opt/neopbx/asterisk/share/asterisk` |
| `astvarlibdir`, `astdbdir`, `astkeydir` | `/var/lib/asterisk` |
| `astspooldir` | `/var/spool/asterisk` |
| `astlogdir` | `/var/log/asterisk` |
| `astrundir` | `/run/asterisk` |
| `astcachedir` | `/var/cache/asterisk` |

The tarball holds no sounds and no music on hold. NeoPBX renders its own prompts and keeps them in
its data folder; ARI plays a file by absolute path, so `astdatadir` can stay at its default.

The tarball carries its own OpenSSL (Ubuntu 22.04's 3.0.2 with Ubuntu's fixes up to the snapshot
date) and the other libraries listed in `libraries.txt`. `sbin/asterisk` is a launcher: it
resolves its own path, sets `OPENSSL_CONF` and `OPENSSL_MODULES` inside the unpacked tree, so the
settings follow the tarball if it moves, and starts `sbin/asterisk.bin`. The image's entrypoint
and health check use it, `rasterisk` links to it, and the native install's service unit must
start Asterisk through it too; `asterisk.bin` started directly reads the host's `openssl.cnf`.
The config enables the built-in default provider and sets TLS 1.2 as the lowest TLS version
(`MinProtocol`). The modules directory is empty. A PJSIP transport with `method = sslv23` takes
TLS 1.2 and 1.3 and refuses 1.0 and 1.1. A transport without `method` still speaks only TLS 1.0
(#58). For TLS to trunks NeoPBX still names the system CA file explicitly
(`ca_list_file=/etc/ssl/certs/ca-certificates.crt`).

## The image

`ghcr.io/neodeskapp/neopbx-asterisk:<ref>`, locally `neopbx-asterisk:dev`.

- Base `debian:13-slim` with `ca-certificates`, and the tarball unpacked to `/opt/neopbx/asterisk`.
- Runs as user `asterisk`, uid and gid 5060 (build arguments `UID` and `GID`).
- No configuration inside. Mount the folder NeoPBX writes at `/etc/asterisk`; read-only is fine.
  Without `/etc/asterisk/asterisk.conf` the container stops at once with status 78.
- Data folders, owned by uid 5060: `/var/lib/asterisk` (astdb, keys), `/var/spool/asterisk`
  (recordings, fax), `/var/log/asterisk`. Mount volumes there. A bind mount must be writable by uid
  5060. `/run/asterisk` holds the control socket.
- Asterisk runs in the foreground (`asterisk -f -n`) and logs to the container output without
  colours. What it logs there is the `console` line of `logger.conf` and the `verbose` level of
  `asterisk.conf`. Keep `verbose` below 3, or the health check's console connections show up every
  ten seconds.
- Health check: `core waitfullybooted` over the control socket.
- Exposed ports: 5060 UDP and TCP, 5061 TCP, 10000 to 10999 UDP. NeoPBX sets the real ones in the
  configuration. Asterisk's HTTP server (ARI) is not exposed: the config writer binds it to the
  loopback address, and the server reaches it from the same network namespace (P8, P20).

`docker/asterisk/test/smoke.sh [image]` checks the image: it refuses to start without
configuration, becomes healthy with the test configuration, runs as a user other than root, passes
`check.sh`, answers ARI on a published port, and logs to the container output without colours.

## What the checks prove

`test/check.sh` runs inside the container (only bash and coreutils needed) with the configuration
in `test/etc` and a `modules.conf` that loads exactly the listed modules (`autoload = no`):

- `core show version` names the pinned version.
- Every module of the list is running, and no other module is loaded.
- The module loader reported no declined or failed module, and Asterisk logged no error.
- SpanDSP registers T.38 and G.711 fax capabilities.
- ulaw, alaw, g722, gsm and opus translate to and from signed linear audio.
- ARI answers `GET /ari/asterisk/info` for its user with the pinned version, and refuses a wrong
  password.
- The PJSIP transports for UDP, TCP, TLS and WebSocket exist. UDP and TCP port 5060 and TCP
  port 5061 are bound.

The distro check installs a host `/usr/lib/ssl/openssl.cnf` with diagnostics enabled, a TLS option
the bundled OpenSSL does not recognise and only the null provider active. The distro and image
checks use the host's `openssl s_client` against the test transport (`method = sslv23`): TLS 1.2
and 1.3 handshakes complete and verify a freshly generated test certificate, and TLS 1.0 and 1.1
get the server's protocol version alert. Install the `openssl` command on the machine that runs
the checks.

The files in `test/etc` are also the list of configuration files NeoPBX has to write so that every
module loads without errors: `asterisk.conf`, `modules.conf`, `logger.conf`, `http.conf`,
`ari.conf`, `pjsip.conf`, `pjsip_notify.conf`, `rtp.conf`, `extensions.conf`, `manager.conf`,
`cdr.conf`, `cel.conf`, `musiconhold.conf`, `res_stun_monitor.conf`, `acl.conf`, `features.conf`,
`udptl.conf`, `pjproject.conf`, `stasis.conf`, `websocket_client.conf` and `chan_websocket.conf`.
`res_stun_monitor` and `res_pjsip_notify` refuse to load without their files. `indications.conf`
(the country's tones) and `ccss.conf` only cause warnings, but NeoPBX should write
`indications.conf` for German tones.

## Publishing

`.github/workflows/asterisk-build.yml` runs on pushes to main that change `docker/asterisk/**` and
by hand (`gh workflow run asterisk-build.yml --ref <branch>`). For amd64 (`ubuntu-24.04`) and arm64
(`ubuntu-24.04-arm`) it builds the tarball, runs the distribution check, builds and smoke-tests the
image. Every run uploads the tarballs and source archives as workflow artifacts. Runs on main
also push the images by digest and tag the multi-arch image with the ref. They write the layer
cache in the same package under `buildcache-amd64` and `buildcache-arm64`. Runs on other refs
can read those caches. Nothing is tagged `latest`.

The `asterisk` job in `ci.yml` runs on pull requests that change the recipe, and on every nightly
and manual run: it builds amd64 with the registry layer cache, runs the distribution check and
the image smoke test. On other pull requests it ends after the path check.

A new GHCR package is private. Workflows of this repository can still pull it with their own
`GITHUB_TOKEN` (`packages: read`), because the package is created by this repository's workflow
and linked to it through the `org.opencontainers.image.source` label. To let anyone pull it, an
organisation owner opens the package settings
(github.com/orgs/neodeskapp/packages/container/neopbx-asterisk/settings) and changes the
visibility to public.

## The module list

`docker/asterisk/modules.txt` is the list. It holds 120 modules, checked against what the 24.0.0
source tree contains. NeoPBX drives every call through ARI and Stasis from Go, so Asterisk needs
SIP, media, ARI and a small dialplan, and nothing that NeoPBX builds itself.

### SIP

| Modules | Why |
|---|---|
| `res_pjproject`, `res_pjsip`, `res_pjsip_session`, `chan_pjsip`, `res_pjsip_sdp_rtp` | The SIP stack and calls. Session timers are part of `res_pjsip_session`. |
| `res_pjsip_authenticator_digest`, `res_pjsip_outbound_authenticator_digest` | Digest authentication of phones, and towards providers. |
| `res_pjsip_endpoint_identifier_user`, `res_pjsip_endpoint_identifier_ip` | Find the endpoint by user name (devices) or by source address (trunks). |
| `res_pjsip_registrar`, `res_pjsip_outbound_registration`, `res_pjsip_path` | Phones register with NeoPBX; NeoPBX registers with providers; Path for proxies and the SBC. |
| `res_pjsip_nat`, `res_pjsip_acl` | Phones and trunks behind NAT; address rules per endpoint. |
| `res_pjsip_transport_websocket` | SIP over WebSocket for the web caller and the apps. |
| `res_pjsip_caller_id`, `res_pjsip_diversion`, `res_pjsip_rfc3326` | Caller ID headers (P-Asserted-Identity, Remote-Party-ID), Diversion and History-Info for forwarded calls, Reason headers. |
| `res_pjsip_header_funcs` | `PJSIP_HEADER` for custom headers, from dialplan and through ARI channel variables. |
| `res_pjsip_refer` | Transfers phones start themselves (REFER). |
| `res_pjsip_notify` | NOTIFY to phones, for example check-sync to make them fetch provisioning again. |
| `res_pjsip_dtmf_info`, `res_pjsip_empty_info` | DTMF as SIP INFO; answering empty INFO keep-alives some phones send. |
| `res_pjsip_dlg_options` | Answering OPTIONS inside a call. |
| `res_pjsip_messaging` | SIP MESSAGE, for chat to phones and apps that speak it. |
| `res_pjsip_t38` | T.38 fax. |
| `res_pjsip_sips_contact` | Correct contacts for SIP over TLS. |
| `res_pjsip_rfc3329` | Security agreement headers (RFC 3329) on calls of endpoints with `security_negotiation = mediasec`, which Deutsche Telekom's SIP trunks ask for. |
| `res_pjsip_logger` | `pjsip set logger` for troubleshooting. |

### Subscriptions: BLF, presence, message waiting

| Modules | Why |
|---|---|
| `res_pjsip_pubsub`, `res_pjsip_exten_state` | SUBSCRIBE and NOTIFY for extension state. `res_pjsip_exten_state` requires `res_pjsip_outbound_publish`, so that is in the list too. |
| `res_pjsip_dialog_info_body_generator`, `res_pjsip_pidf_body_generator`, `res_pjsip_xpidf_body_generator`, `res_pjsip_pidf_digium_body_supplement`, `res_pjsip_pidf_eyebeam_body_supplement` | The BLF and presence formats desk phones ask for (dialog-info, PIDF, XPIDF). |
| `res_pjsip_mwi`, `res_pjsip_mwi_body_generator`, `res_mwi_external` | Message waiting lamps. NeoPBX's voicemail sets the counts through ARI mailboxes, which need `res_mwi_external`. |

### Media

| Modules | Why |
|---|---|
| `res_rtp_asterisk` | RTP with ICE and DTLS (pjproject's ICE, OpenSSL's DTLS) for WebRTC. |
| `res_srtp` | SRTP, built against libsrtp 2.8.1 with OpenSSL, AES-GCM included. |
| `res_rtp_multicast`, `chan_rtp` | Multicast paging to phones; `chan_rtp` also carries ARI external media over RTP. |
| `res_stun_monitor` | Follows the public address through STUN when NeoPBX sets a STUN server. |
| `res_timing_timerfd` | Timing for mixing and playback (Linux timerfd). |
| `res_crypto` | Keys for TLS helpers and signed data. |

### ARI and Stasis

| Modules | Why |
|---|---|
| `res_http_websocket`, `res_websocket_client` | Asterisk's WebSocket server (ARI events, SIP over WebSocket) and client (`chan_websocket` can connect out). |
| `res_stasis`, `app_stasis`, `res_stasis_answer`, `res_stasis_playback`, `res_stasis_recording`, `res_stasis_snoop`, `res_stasis_device_state`, `res_stasis_mailbox` | The Stasis core: answer, playback, recording, snoop (listen and whisper), device states for BLF, mailboxes for message waiting. |
| `res_ari`, `res_ari_model`, `res_ari_applications`, `res_ari_asterisk`, `res_ari_bridges`, `res_ari_channels`, `res_ari_device_states`, `res_ari_endpoints`, `res_ari_events`, `res_ari_mailboxes`, `res_ari_playbacks`, `res_ari_recordings`, `res_ari_sounds` | Every ARI resource, including asterisk/modules and reload. |
| `chan_bridge_media` | The announcer and recorder channels ARI uses to play into and record a bridge. |
| `chan_audiosocket`, `res_audiosocket`, `chan_websocket` | External media for speech: AudioSocket over TCP and media over WebSocket. |

### Bridging

`bridge_simple` (two parties), `bridge_softmix` (conferences, three-way calls, whisper),
`bridge_native_rtp` (media flows directly between endpoints when nothing needs to touch it),
`bridge_holding` (holding bridges for queues and parking with music on hold).

### Codecs and formats

| Modules | Why |
|---|---|
| `codec_ulaw`, `codec_alaw`, `codec_a_mu` | G.711, both laws and between them. |
| `codec_g722` | G.722 wideband, the common HD codec of desk phones. |
| `codec_gsm` | GSM, for old prompts and some trunks. |
| `codec_resample` | Changing sample rates (8, 16, 48 kHz). |
| `codec_opus_open_source` | Opus transcoding, see below. |
| `res_format_attr_opus`, `res_format_attr_g729`, `res_format_attr_h263`, `res_format_attr_h264`, `res_format_attr_vp8` | SDP attributes for Opus, for G.729 passed through, and for video passed through between users. |
| `format_wav`, `format_wav_gsm`, `format_sln`, `format_pcm`, `format_gsm`, `format_ogg_vorbis` | Sound files: WAV, raw signed linear, raw G.711 and G.722 (`format_pcm`), GSM, Ogg Vorbis. |

Opus: Asterisk ships only the Opus SDP attributes. Its `codec_opus` is a closed binary downloaded
from Sangoma, which NeoPBX does not ship. The build uses the open-source module from
traud/asterisk-opus (GPL-2.0, by Lorenzo Miniero, based on libopus) instead. It compiles unchanged
against Asterisk 24 and the check proves both translation directions. The project has had no commit
since 2021, so it is pinned by commit and checksum. If it breaks with a later Asterisk, Opus falls
back to pass-through only: NeoPBX must then not offer Opus on endpoints whose calls it records or
bridges to G.711 or G.722.

G.729 passes through only. The open-source bcg729 is GPL-3.0, which cannot be combined with
Asterisk's GPL-2.0.

### Music on hold, fax, storage, dialplan, logging

| Modules | Why |
|---|---|
| `res_musiconhold` | Music on hold from files NeoPBX manages. |
| `res_fax`, `res_fax_spandsp` | T.38 and G.711 fax with spandsp (LGPL-2.1). |
| `res_sorcery_config`, `res_sorcery_memory`, `res_sorcery_memory_cache`, `res_sorcery_astdb` | Where PJSIP keeps its objects: config files, memory, the contact cache and astdb for registrations. Realtime is not needed. |
| `pbx_config` | Reads the generated `extensions.conf`. |
| `app_dial`, `app_playback`, `app_stack`, `app_verbose` | The failsafe: dial the emergency trunk or the fallback, play a notice, Gosub for pre-dial handlers that set headers, log that the failsafe ran. Hangup, NoOp, Goto, GotoIf, Set, Answer, Busy and Congestion are built into the core. |
| `func_callerid`, `func_channel`, `func_strings`, `func_logic` | CALLERID, CHANNEL, string functions, IF. |
| `func_pjsip_aor`, `func_pjsip_contact`, `func_pjsip_endpoint` | PJSIP_AOR, PJSIP_CONTACT, PJSIP_ENDPOINT. `PJSIP_DIAL_CONTACTS` comes with `chan_pjsip`, `PJSIP_HEADER` with `res_pjsip_header_funcs`. |
| `func_devstate`, `func_presencestate` | Custom device and presence states as hint sources for BLF and presence. |
| `func_talkdetect`, `func_volume` | Talk detection events through ARI; volume for listen and whisper. |
| `res_security_log` | Security events (failed authentication and the like) in the log, for NeoPBX's attack protection. |

The logger, the manager (AMI), CDR and CEL are part of the core and cannot be left out. NeoPBX
turns AMI off (`manager.conf`: `enabled = no`) because nothing needs it, and turns CDR and CEL off
(`cdr.conf`, `cel.conf`) because it writes its own call journal.

### Left out

| What | Why |
|---|---|
| `app_voicemail`, `app_queue`, `app_confbridge`, `app_meetme`, `res_parking`, `app_page`, `app_directed_pickup`, `app_followme`, `app_mixmonitor`, `app_chanspy` | NeoPBX builds voicemail, queues, conferences, parking, paging, pickup, forwarding, recording and listening in Go on ARI. |
| CDR and CEL backends (`cdr_*`, `cel_*`, `res_cdrel_custom`) | NeoPBX writes its own call journal. |
| `chan_iax2`, `chan_dahdi`, `chan_unistim`, `chan_motif`, `chan_console`, the addons `chan_mobile` and `chan_ooh323` | Old or hardware channel drivers. |
| `res_odbc`, `res_config_*`, `res_realtime`, `res_sorcery_realtime`, `pbx_realtime` | No realtime; NeoPBX writes configuration files. |
| `res_snmp`, `res_xmpp`, `res_calendar*`, `res_corosync`, `res_hep*`, `res_statsd`, `res_prometheus` | Not used. NeoPBX has its own metrics. |
| `res_phoneprov`, `res_pjsip_phoneprov_provider`, `res_pjsip_config_wizard` | NeoPBX provisions phones and writes full PJSIP objects itself. |
| `res_stir_shaken`, `res_pjsip_stir_shaken` | US caller authentication; needs libjwt. |
| `res_pjsip_geolocation`, `res_pjsip_aoc`, `res_pjsip_one_touch_record_info`, `res_pjsip_send_to_voicemail`, `res_pjsip_publish_asterisk`, `res_pjsip_history` | Not used by NeoPBX. |
| `res_pjsip_endpoint_identifier_anonymous` | Would let unauthenticated calls in. |
| `res_pjsip_maintenance` | Controlled only through AMI and the CLI. |
| `res_agi`, `res_manager_*`, `res_mwi_external_ami`, `res_clioriginate` | AGI and AMI helpers; NeoPBX uses ARI. |
| `res_http_media_cache`, `res_curl`, `func_curl` | Playback from URLs; NeoPBX serves its files locally. Would add libcurl. |
| `res_speech*`, `res_aeap*`, `app_speech_utils` | Speech goes through external media. |
| `app_stasis_broadcast`, `res_stasis_broadcast`, `res_stasis_test` | One ARI application; test-only module. |
| `pbx_ael`, `pbx_lua`, `pbx_dundi`, `pbx_spool`, `pbx_loopback` | Other dialplan sources; call files. |
| `res_timing_pthread` and the DAHDI timing module | `res_timing_timerfd` is the better timer on Linux. |
| `codec_speex`, `codec_ilbc`, `codec_g726`, `codec_adpcm`, `codec_lpc10`, `codec_codec2` | Not used by phones or providers NeoPBX supports. |
| `format_mp3` | An addon with a licence problem. |
| The Asterisk sound and music packages | NeoPBX renders its own prompts; the packages would be downloaded at install time. |

## Licences of the bundled libraries

The tarball and image carry the notices for Asterisk and its bundled components under
`share/licenses/`. The full shared library inventory is in `share/neopbx/libraries.txt`. The
Asterisk build workflow keeps the Asterisk, pjproject, libsrtp, libtiff and Opus module source
files as a workflow artifact, which GitHub deletes after 90 days. Ubuntu supplies the other
library sources in the pinned snapshot. Nothing that ships with the binaries offers that source
yet, and the image's Debian packages have no source note; #28 tracks both. NeoPBX runs Asterisk
as a separate program and uses its network interfaces.

The bundled libraries under the GPL or LGPL are spandsp and libxcrypt (LGPL-2.1), and libgcc_s
and libstdc++ (GPL-3.0-or-later with the GCC Runtime Library Exception, which allows linking
them into programs under other licences). Each of them still requires its own source to be
available to whoever receives the binary. The licence notes in `share/licenses/` are Debian's
copyright files for the whole source package, so some name other licences for parts the tarball
does not contain.

Asterisk is GPL-2.0-only. Its `LICENSE` says: "Specific permission is also granted to link
Asterisk with OpenSSL, OpenH323 UniMRCP, and/or the UW IMAP Toolkit and distribute the resulting
binary files." Sangoma grants it for Asterisk's own code. OpenSSL 3.0.2 is Apache-2.0. The FSF
lists Apache-2.0 as compatible with GPLv3 and incompatible with GPLv2 without an additional
permission. GPLv2 section 3 excludes certain system components from corresponding source unless
the component accompanies the executable. The tarball supplies its own OpenSSL, so this build
looks to the explicit linking grants. Sources: [Asterisk licence](https://github.com/asterisk/asterisk/blob/24.0.0/LICENSE),
[OpenSSL licence](https://github.com/openssl/openssl/blob/openssl-3.0.2/LICENSE.txt),
[FSF licence list](https://www.gnu.org/licenses/license-list.html#apache2),
[GPLv2 section 3](https://www.gnu.org/licenses/old-licenses/gpl-2.0.html#section3).

Teluu offers pjproject under GPL-2.0-or-later or a separately negotiated licence. The 2.17 source
has GPLv2 in `COPYING` and GPL-2.0-or-later in the OpenSSL backend's source header. Teluu's
licence page adds: "As a special exception to GPL, the author of the SOFTWARE gives permission to
link the SOFTWARE with Open Source Third Party Software in the following section, and distribute
the linked combinations." Its third-party list names OpenSSL and says the OpenSSL licence is
"deemed to be incompatible with GPL (hence we give explicit permission to link with it)". The
exception is published only on docs.pjsip.org: the 2.17 source tarball does not contain it, and
its `README.md` links to the licence page. The tarball therefore carries the exception's text and
both addresses in `share/licenses/pjproject/README`. Choosing GPLv3 for pjproject alone would
still leave Asterisk's GPL-2.0-only terms to satisfy. Whether the published grant covers this
repackaged combination is a judgement for the owner or counsel before public distribution.
Sources: [pjproject 2.17 source header](https://github.com/pjsip/pjproject/blob/2.17/pjlib/src/pj/ssl_sock_ossl.c),
[Teluu's special exception](https://docs.pjsip.org/en/latest/overview/license_pjsip.html#special-exception),
[Teluu's OpenSSL entry](https://docs.pjsip.org/en/latest/overview/license_3rd_party.html#openssl),
[Teluu's dual licence](https://www.pjsip.org/licensing.htm).

Asterisk 24's bundled build passes `--with-ssl` to pjproject when Asterisk finds OpenSSL and
links the pjproject objects into `libasteriskpj.so.2`. Sangoma's FreePBX 17
`asterisk22-core` binary package (22.12.0-1.sng12, amd64) also includes `libasteriskpj.so.2`
with `DT_NEEDED` entries for `libssl.so.3` and `libcrypto.so.3`. That package uses the system
copies. It shows how Sangoma builds its package. The licences and grants above govern this
bundle. Sources: [Asterisk configure logic](https://github.com/asterisk/asterisk/blob/24.0.0/third-party/pjproject/configure.m4),
[Asterisk link rule](https://github.com/asterisk/asterisk/blob/24.0.0/main/Makefile),
[Sangoma package inspected](https://deb.freepbx.org/freepbx17-prod/pool/main/a/asterisk22-core/asterisk22-core_22.12.0-1.sng12_amd64.deb).

### A GnuTLS build trial

The trial installed Ubuntu's `libgnutls28-dev` and passed
`PJPROJECT_CONFIGURE_OPTS=--with-gnutls=/usr` to Asterisk's configure. The stock link rule
failed with undefined GnuTLS symbols. Replacing `$(OPENSSL_LIB)` with `-lgnutls` in the Linux
`libasteriskpj` link rule produced a working build. The resulting `libasteriskpj.so.2`
required GnuTLS. Asterisk's HTTP, DTLS and SRTP code still used OpenSSL. The tarball gained
nine shared libraries. Sources: [pjproject 2.17 configure](https://github.com/pjsip/pjproject/blob/2.17/aconfigure.ac),
[Asterisk DTLS code](https://github.com/asterisk/asterisk/blob/24.0.0/res/res_rtp_asterisk.c).

The trial booted with all 120 modules and bound the SIP TLS port, but the TLS 1.2 client
received an unexpected EOF. A SIP INVITE over WebSocket returned 200 OK. The call's DTLS 1.2
handshake negotiated `SRTP_AES128_CM_SHA1_80`. Asterisk also rejected SHA-256 and SHA-512/256
SIP digest configuration. The same TLS, WebSocket, DTLS and digest checks passed with the
OpenSSL backend. pjproject 2.17 enables those two digest algorithms only with its OpenSSL
backend. [pjproject 2.17 digest implementation](https://github.com/pjsip/pjproject/blob/2.17/pjsip/src/pjsip/sip_auth_client.c)

The recipe keeps pjproject on OpenSSL. Switching to GnuTLS would need fixes for SIP TLS and
both SHA digest algorithms, plus the extra runtime libraries. Linking against the host's
OpenSSL would give up control of the library version and require checks against each supported
system version. Teluu also offers a negotiated licence if the owner needs terms beyond the
published grant. [Teluu alternative licence](https://docs.pjsip.org/en/latest/overview/license_pjsip.html#alternative-license)

### Fax and Opus

SpanDSP (LGPL-2.1-only) uses G3/G4 TIFF fax pages. The build recompiles Ubuntu's patched libtiff
with JBIG support disabled and Ubuntu's symbol version script, using the compiler's defaults
instead of Ubuntu's package build flags. This removes GPL-2.0-or-later libjbig from the tarball.
The build checks the library dependencies and the runtime check verifies that both fax modules
load and SpanDSP reports T.38 and G.711. libtiff uses the libtiff licence. libsrtp uses BSD-3-Clause.

The two files used from traud/asterisk-opus carry GPL notices. The codec (Copyright 2014 Lorenzo
Miniero) says it is "distributed under the terms of the GNU General Public License Version 2. See
the LICENSE file at the top of the source tree." That is Asterisk's standard module header. In
the traud/asterisk-opus tree, the file at the top is the plain GPLv2 text without an OpenSSL
grant. In Asterisk's own tree it would be Asterisk's `LICENSE` with the grant. Which tree the
author meant is a judgement call that the files do not settle. The module links libopus
(BSD-3-Clause) and runs inside the Asterisk process, which links OpenSSL. The owner or counsel
should confirm the distribution terms for that combination. Sources: [Codec source](https://github.com/traud/asterisk-opus/blob/a959f072d3f364be983dd27e6e250b038aaef747/codecs/codec_opus_open_source.c),
[Sample header](https://github.com/traud/asterisk-opus/blob/a959f072d3f364be983dd27e6e250b038aaef747/codecs/ex_opus.h),
[Opus module licence](https://github.com/traud/asterisk-opus/blob/a959f072d3f364be983dd27e6e250b038aaef747/LICENSE).

## Changing the recipe

- Another Asterisk release: change the three `ASTERISK_*` lines, the pjproject lines if the release
  names a new pjproject in `third-party/versions.mak`, and `SOURCE_DATE_EPOCH`.
- Another module: add it to `modules.txt` with its reason in the tables above. The build fails if
  menuselect cannot build it; the tests fail if it does not load with the test configuration.
- Library security fixes: move `SNAPSHOT` in `packages.sh` forward. To update libtiff, also update
  its version and source checksums in `versions.env`.

Each of these changes the recipe ref, so the build workflow publishes a new image on the next push
to main.
