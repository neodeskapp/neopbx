## media

Media settings: codecs, SRTP, TLS, DTMF and NAT per device kind, for trunks and per device or trunk; STUN, TURN and the tone zone.

### neopbx media device-reset

Give a device the default media settings again.

```sh
neopbx media device-reset <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the device's id, from neopbx devices list |

Needs the permission server.config; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/media/devices/{id}`.

```sh
neopbx media device-reset 9 --yes
```

### neopbx media device-set

Give a device media settings of its own.

```sh
neopbx media device-set <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the device's id, from neopbx devices list |

| Flag | What it is |
|---|---|
| `--codecs A,B` | codecs in order: opus, g722, alaw, ulaw, gsm, g729 |
| `--srtp \|off\|optional\|required` | off, optional or required; empty takes the default |
| `--tls \|off\|optional\|required` | off, optional or required; empty takes the default |
| `--dtmf DTMF` | rfc4733, inband, info, auto or auto_info; empty takes the default |
| `--nat \|auto\|off\|ice` | auto, off or ice; empty takes the default |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PUT /api/media/devices/{id}`.

```sh
neopbx media device-set 9 --codecs alaw,ulaw --dtmf info
```

### neopbx media ice-servers

Show the STUN and TURN servers, with TURN credentials of your account and when they end, as a web caller or an app gets them.

```sh
neopbx media ice-servers [flags]
```

Needs a signed-in account; only reads; the answer holds secrets. Calls `GET /api/media/ice-servers`.

```sh
neopbx media ice-servers
```

### neopbx media overrides

List the devices and trunks with media settings of their own.

```sh
neopbx media overrides [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission server.config; only reads. Calls `GET /api/media/overrides`.

```sh
neopbx media overrides
```

### neopbx media set

Change the media settings. Give only what changes.

--kinds takes profiles by target as JSON: desk_phone, web, app, adapter, sip, trunk, each with codecs, srtp, tls, dtmf and nat.

```sh
neopbx media set [flags]
```

| Flag | What it is |
|---|---|
| `--kinds JSON` | profiles by target as JSON: {"desk_phone":{"codecs":["g722","alaw"],"srtp":"off","tls":"optional","dtmf":"rfc4733","nat":"auto"}} |
| `--stun-server STUN_SERVER` | host or host:port; empty for none |
| `--turn-server TURN_SERVER` | host or host:port; empty for none |
| `--turn-username TURN_USERNAME` | Asterisk's own TURN account |
| `--turn-password-stdin` | read the turn password from standard input (its first line), so it stays out of the command line |
| `--turn-password-fd N` | read the turn password from the open file descriptor N, 3 or higher (its first line) |
| `--turn-password TURN_PASSWORD` | its password; empty removes it |
| `--turn-secret-stdin` | read the turn secret from standard input (its first line), so it stays out of the command line |
| `--turn-secret-fd N` | read the turn secret from the open file descriptor N, 3 or higher (its first line) |
| `--turn-secret TURN_SECRET` | the TURN server's shared secret for web callers and apps; empty removes it |
| `--turn-transports A,B` | how web callers and apps reach the TURN server: udp, tcp, tls (comma-separated) |
| `--turn-tls-server TURN_TLS_SERVER` | host:port of the TURN server's TLS listener; empty for its host on port 5349 |
| `--ice-host-candidates JSON` | local and public addresses as JSON: [{"local":"192.168.1.10","public":"203.0.113.10","keep_local":true}] |
| `--tone-zone TONE_ZONE` | a tone zone (de, at, uk); empty follows the server's country |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PATCH /api/media/settings`.

```sh
neopbx media set --tone-zone at
neopbx media set --turn-server turn.example.net:3478 --turn-secret "$TURN_SECRET" --turn-transports udp,tcp,tls
neopbx media set --kinds '{"desk_phone":{"codecs":["g722","alaw","ulaw"],"srtp":"optional","tls":"optional","dtmf":"rfc4733","nat":"auto"}}'
```

### neopbx media settings

Show the media settings: profiles per device kind and for trunks, STUN, TURN, tone zone, warnings.

```sh
neopbx media settings [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/media/settings`.

```sh
neopbx media settings
```

### neopbx media trunk-reset

Give a trunk the default media settings again.

```sh
neopbx media trunk-reset <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the trunk's id, from neopbx trunks list |

Needs the permission server.config; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/media/trunks/{id}`.

```sh
neopbx media trunk-reset 9 --yes
```

### neopbx media trunk-set

Give a trunk media settings of its own.

```sh
neopbx media trunk-set <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the trunk's id, from neopbx trunks list |

| Flag | What it is |
|---|---|
| `--codecs A,B` | codecs in order: opus, g722, alaw, ulaw, gsm, g729 |
| `--srtp \|off\|optional\|required` | off, optional or required; empty takes the default |
| `--tls \|off\|optional\|required` | off, optional or required; empty takes the default |
| `--dtmf DTMF` | rfc4733, inband, info, auto or auto_info; empty takes the default |
| `--nat \|auto\|off\|ice` | auto, off or ice; empty takes the default |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PUT /api/media/trunks/{id}`.

```sh
neopbx media trunk-set 9 --codecs alaw,ulaw --dtmf info
```
