# Installing NeoPBX

NeoPBX runs as two containers on Docker Compose: the server (console, API, call engine) and
Asterisk (SIP and audio). `install/install.sh` checks the system, installs Docker when it is
missing and hands over to `install/neopbx-docker.sh`, which installs NeoPBX into `/opt/neopbx` and
manages it from then on.

What is there today, plainly:

- **No release yet.** The installer refuses to install a release until there is one with a
  signature it can check (#121). It installs images you load from tarballs (`--images-from`), or
  the builds of main from the registry (`--pull`), whose packages are private until the first
  release.
- **Docker only.** The native install with systemd units is #120.
- **HTTPS by NeoPBX.** The server answers HTTPS on port 443 with its own certificate: a
  self-signed one until you set the host name and choose Let's Encrypt (see [HTTPS](#https)).
  Port 3376 stays plain HTTP for a reverse proxy.
- **Linux only.** Both containers use the host's network. Docker Desktop on Windows and macOS
  runs containers in a virtual machine, whose network is not the computer's, so phones cannot
  reach Asterisk there the way this compose file expects.

## Requirements

- Debian 12 or 13, or Ubuntu 22.04 or 24.04, on amd64 or arm64. Other Linux systems may work with
  `--any-os`; they are not tested.
- Docker Engine 25 or newer with the compose plugin 2.24 or newer. The installer offers to
  install both from Docker's own apt repository (download.docker.com), after checking the
  repository key's fingerprint. It does not use the distribution's `docker.io` package or
  get.docker.com.
- `curl`, which the installer uses to make the owner account (it offers to install it).
- The ports below free on the machine. The installer checks them with `ss` and stops when another
  program listens on one.

## Ports

Both containers use the host's network, so these are the host's ports. Nothing is published
through Docker's port mapping.

| Port | Protocol | Who listens | On | Setting | What for |
|---|---|---|---|---|---|
| 443 | TCP | server | all addresses (`NEOPBX_HOST`) | `NEOPBX_HTTPS_PORT` | Console, API, web caller, provisioning over HTTPS (`NEOPBX_HTTPS`) |
| 80 | TCP | server | all addresses | `NEOPBX_HTTP_PORT` | Let's Encrypt's HTTP-01 challenges; everything else is sent to HTTPS |
| 3376 | TCP | server | all addresses | `NEOPBX_PORT` | The same over plain HTTP, for a reverse proxy |
| 5060 | UDP and TCP | Asterisk | all addresses | `NEOPBX_SIP_PORT` | SIP for phones and trunks |
| 5061 | TCP | Asterisk | all addresses | `NEOPBX_SIP_TLS_PORT` | SIP over TLS with the server's certificate (`NEOPBX_SIP_TLS`) |
| 10000 to 10999 | UDP | Asterisk | all addresses | `NEOPBX_RTP_PORT_START`, `NEOPBX_RTP_PORT_END` | Audio and video (RTP) |
| 4000 to 4999 | UDP | Asterisk | all addresses, per fax call | (fixed) | T.38 fax |
| 8088 | TCP | Asterisk | 127.0.0.1 only | `NEOPBX_ASTERISK_ARI_URL` | ARI, for the server only |

Open 80, 443, 5060, 5061 and the RTP range in the firewall for phones, trunks and browsers. Keep
3376 closed to the internet. SIP and RTP values saved in the console win over the settings file.

## Install

Until there is a release, build the two images yourself, or pull them after `docker login
ghcr.io` with a token that may read the packages.

From a checkout of this repository, on the machine NeoPBX is to run on:

```sh
version=$(cat VERSION)
docker build -f docker/Dockerfile -t ghcr.io/neodeskapp/neopbx:$version .
asterisk=$(docker/asterisk/get.sh)          # pulls or builds the Asterisk image of this checkout
mkdir -p images
docker save -o images/server.tar ghcr.io/neodeskapp/neopbx:$version
docker save -o images/asterisk.tar "$asterisk"
sudo install/install.sh --images-from images
```

Or with access to the registry:

```sh
docker login ghcr.io
sudo install/install.sh --pull
```

The images can be built on another machine: copy the tarballs and the checkout's `install/`
folder over and run the last line there.

The installer:

1. Checks the system, `curl`, Docker and the compose plugin, and offers to install what is
   missing (`--yes` answers for you).
2. Refuses when NeoPBX is installed already (`/opt/neopbx/compose.yml` or a container named
   `neopbx-server` or `neopbx-asterisk`).
3. Writes `/opt/neopbx/.env` from its template. An existing `.env` is never overwritten; the
   settings it lacks are added at its end, commented out, so an update never changes how the server
   runs (an install from before HTTPS stays on plain HTTP). To start with your own values, write
   `.env` before the
   install.
4. Checks the ports, copies `compose.yml` and `neopbx-docker.sh` into `/opt/neopbx`, and makes the
   data folders with their owners (see [Folders and owners](#folders-and-owners)).
5. Loads or pulls the images, starts the stack, and waits until both containers are healthy and
   the server is connected to Asterisk.
6. Makes the owner account (see below) and says where the console is.

When a step after the port check fails, the installer says so and how to start again:
`neopbx-docker.sh uninstall --yes`, which keeps `.env` and the data, then the install once more.
`update`, `start` and `status` warn while the server still has no owner account.

Options: `--dir DIR` (another install folder), `--owner NAME` (the owner's user name, default
`owner`), `--no-setup` (leave the owner account to the console), `--timeout SECONDS` (the health
wait, default 240), `--yes`, `--any-os`. `install.sh --help` lists them.

## The owner account

The server makes no account by itself; its first-run setup (`POST /api/setup` and the setup page)
makes the owner while no account exists. On a server that listens on every address, whoever
reaches the page first would become the owner. So the installer runs the setup itself, on the
host's loopback address, right after the first start:

- The user name is `owner` (or `--owner NAME`), the password 24 random hex characters.
- The password goes into `/opt/neopbx/data/neopbx/first-owner-password`, mode 0600, owned by the
  server's user. It is not printed on the terminal and does not go into any log; the end-to-end
  test checks both containers' logs and the installer's output for it.
- `sudo bash /opt/neopbx/neopbx-docker.sh owner-password` prints the file.
- Sign in, change the password, then delete the file. `neopbx-docker.sh status` warns while it
  exists. The server does not delete it by itself yet (#124).

This is NeoDesk's rule for its first admin password: a random password in a file in the data
folder, never in the log. With `--no-setup` the installer makes no account, and the console shows
its first-run page; do that at once.

A lost password: `docker exec -it -u neopbx neopbx-server neopbx-server reset-password owner`.

## HTTPS

People sign in over HTTPS, and the web caller needs it: browsers allow the microphone only on
secure pages. Phones use the same certificate for SIP over TLS. The Docker install turns HTTPS on
(`NEOPBX_HTTPS=on` in `.env`) and starts with a self-signed certificate, so the first visit shows
a browser warning.

For a certificate browsers and phones trust:

1. Point a DNS name at the machine, such as `pbx.example.com`, and open ports 80 and 443.
2. In the console, Settings, Certificates: set the public host name, choose Let's Encrypt, enter a
   mail address for its notices, save. Or on the command line:

   ```sh
   neopbx certificates settings --public-host pbx.example.com --acme-email admin@example.com
   neopbx certificates use --source acme
   ```

3. The order takes a few seconds. The server renews the certificate by itself 30 days before its
   end and hands it to Asterisk.

You can also upload a certificate and key, or name files another tool renews.
[certificates.md](certificates.md) describes the sources, the checks and the renewal.

The server container keeps one capability, `NET_BIND_SERVICE`, so it can open 80 and 443 as its
own user (`compose.yml` adds it, the entrypoint passes it on as an ambient capability).

### Behind your own reverse proxy

Set `NEOPBX_HTTPS=off`, let the server listen on the loopback address only and trust the proxy, in
`/opt/neopbx/.env`:

```sh
NEOPBX_HTTPS=off
NEOPBX_HOST=127.0.0.1
NEOPBX_TRUST_PROXY=loopback
```

Then `sudo bash /opt/neopbx/neopbx-docker.sh update` applies them. The server still makes a
certificate for SIP over TLS; upload the proxy's certificate or name its files there (source
`uploaded` or `files`) so phones see the same one. A Caddy configuration for a name that points
at the machine:

```
pbx.example.net {
	reverse_proxy 127.0.0.1:3376
}
```

The proxy must pass WebSocket upgrades; Caddy does that by itself.

## Settings

`/opt/neopbx/.env` holds the settings of both containers. Compose reads it for the image names
and the data folder, and hands every line to the server, which reads the `NEOPBX_` variables
(docs/server.md lists them all). After a change, `neopbx-docker.sh update` recreates what the
change touches.

| Key | Default | What it does |
|---|---|---|
| `SERVER_IMAGE`, `SERVER_TAG` | `ghcr.io/neodeskapp/neopbx`, the version of `compose.yml` | The server image. `SERVER_TAG=dev` follows main; set `ASTERISK_TAG` to the ref main's `compose.yml` names along with it. |
| `ASTERISK_IMAGE`, `ASTERISK_TAG` | `ghcr.io/neodeskapp/neopbx-asterisk`, the recipe of `compose.yml` | The Asterisk image. |
| `DATA_ROOT` | `./data` | The data folders, relative to `/opt/neopbx` or absolute. |
| `NEOPBX_PORT` | `3376` | The server's plain HTTP port. |
| `NEOPBX_HTTPS` | `on` | HTTPS with the server's certificate; `off` behind your own proxy. |
| `NEOPBX_HTTPS_PORT`, `NEOPBX_HTTP_PORT` | `443`, `80` | The HTTPS port and the port for Let's Encrypt and the redirect (`0`: none). |
| `NEOPBX_PUBLIC_HOST` | none | The host name of the certificate. The console can save it too. |
| `NEOPBX_HOST` | `0.0.0.0` (the image's) | The server's address; `127.0.0.1` behind a local proxy. |
| `NEOPBX_SIP_PORT`, `NEOPBX_SIP_TLS_PORT` | `5060`, `5061` | SIP ports. |
| `NEOPBX_RTP_PORT_START`, `NEOPBX_RTP_PORT_END` | `10000`, `10999` | The RTP range. |
| `NEOPBX_EXTERNAL_ADDRESS`, `NEOPBX_LOCAL_NETWORKS` | none | NAT: the public address and the local networks. |
| `NEOPBX_TRUST_PROXY` | `off` | Which proxies may name the client. |
| `NEOPBX_TIMEZONE` | `UTC` | The server's time zone. Asterisk always runs in UTC. |

Don't set `NEOPBX_ASTERISK=off` in a Docker install: Asterisk would then never get its
configuration.

## Folders and owners

Everything lives in `/opt/neopbx`:

```
/opt/neopbx/
  compose.yml, neopbx-docker.sh, .env
  data/                    root 0700
    neopbx/                the server's data: database, secret, ARI password,
                           certs/ with the certificates and their keys (0600)
    neopbx/media/          sound packs, uploaded prompts, music on hold
    asterisk/etc/          Asterisk's configuration, written by the server, and
                           keys/neopbx-tls.pem, the certificate for SIP over TLS (0640)
    asterisk/spool/        recordings and faxes
    asterisk/lib/          Asterisk's own database
```

The control socket's folder `/run/asterisk` is a Docker volume in memory (`asterisk-run`),
emptied at each boot.

Asterisk runs as `asterisk` (uid and gid 5060) and the server as `neopbx` (uid 5061), a member of
group 5060. docs/pbx-link.md says why: the configuration files have mode 0640 and the control
socket 0660, so Asterisk reads the server's files and the server reaches Asterisk's socket through
the group.

| Folder | Mounted at | Owner:group | Mode | Who writes | Who reads |
|---|---|---|---|---|---|
| `data/neopbx` | `/var/lib/neopbx` (server) | 5061:5061 | 0700 | server | server |
| `data/neopbx/media` | `/var/lib/neopbx/media` (server; Asterisk read-only) | 5061:5060 | 2750 | server | Asterisk, through the group |
| `data/asterisk/etc` | `/etc/asterisk` (server; Asterisk read-only) | 5061:5060 | 2750 | server | Asterisk, through the group |
| `data/asterisk/spool` | `/var/spool/asterisk` (both) | 5060:5060 | 0750 | Asterisk | the server, through the group |
| `data/asterisk/lib` | `/var/lib/asterisk` (both) | 5060:5060 | 0750 | Asterisk | the server, through the group |
| `asterisk-run` volume | `/run/asterisk` (both) | 5060:5060 | 0750 | Asterisk (socket 0660) | the server, through the group |

The setgid bit on `etc` and `media` makes every file and folder the server writes there belong to
group 5060, whatever the server's own group is. Asterisk plays prompts and music on hold from
`media` by the same path the server names, so both containers mount it at `/var/lib/neopbx/media`
([prompts.md](prompts.md)).

Who makes them: the manager script makes the folders with these owners before the first start.
The server container's entrypoint starts as root, checks the same owners and modes at every
start, fixes a folder whose top has another owner (a restored backup, a new bind mount) with
everything below it, and then runs the server as `neopbx`. It keeps only the capabilities this
needs (CHOWN, FOWNER, FSETID, SETUID, SETGID, and NET_BIND_SERVICE, which the server process
keeps for ports 80 and 443) and a read-only root file system. The Asterisk container keeps no
capabilities. The tmpfs volume is made with uid, gid and mode 5060:5060 0750.
The end-to-end test checks every row of the table, the processes' users and groups, and the
socket's mode.

## Start order and restarts

On the first start the configuration folder is empty, and Asterisk stops with status 78 without
`asterisk.conf`. So Asterisk starts only after the server is healthy, and the server's health
check passes only once `GET /api/health` answers and `asterisk.conf` exists. A first start runs
each container once, without a restart; the test checks the restart counts.

Both containers have `restart: unless-stopped`. The dependency orders only the first start:
Docker does not stop or recreate Asterisk when the server stops, restarts or is recreated. While
the server is down, Asterisk keeps the calls that are up, and new calls take the failsafe
dialplan (emergency calls go out, inbound calls ring the fallback). After a reboot Docker starts
both; the configuration is there by then.

Both logs go to Docker's json-file driver with at most five files of 10 MB each.

## Manage

`sudo bash /opt/neopbx/neopbx-docker.sh COMMAND`:

| Command | What it does |
|---|---|
| `status` | Both containers, their health, `GET /api/health`, the calls Asterisk has up, where the console is |
| `logs [server\|asterisk] [--follow] [--tail N]` | The logs |
| `stop [server\|asterisk]` | Stops both, or one. With calls up it asks before Asterisk stops. |
| `start [server\|asterisk]` | Starts both, or one, and waits for health |
| `update` | See below |
| `uninstall [--purge]` | See below |
| `owner-password` | Prints the first owner password file |

## Update

```sh
sudo bash /opt/neopbx/neopbx-docker.sh update                     # pull the images again
sudo bash /opt/neopbx/neopbx-docker.sh update --images-from DIR   # load new tarballs
sudo bash install/neopbx-docker.sh update --images-from DIR       # from a newer checkout
```

Run from a newer checkout, the script first copies that checkout's `compose.yml` (the old one stays
as `compose.yml.prev`) and itself into `/opt/neopbx`. Then it adds the settings `.env` lacks,
checks the folders, loads or pulls the images, and:

1. Recreates the server when its image or configuration changed, and waits until it is healthy.
   Calls that are up go on; new calls take the failsafe for those seconds.
2. Recreates Asterisk only when its image changed and no call is up. Asterisk counts the calls
   itself (`core show calls`), so the script needs no sign-in. With calls up, or when Asterisk
   does not answer the question, it keeps the old Asterisk and says so; `update --force`
   recreates it anyway and ends those calls.

### From a checkout to another machine

`install/remote-update.sh` does the whole update of a machine you reach over ssh in one command,
so a test instance can follow main. It runs on the machine with the checkout and Docker:

1. Builds the server's image from the checkout and gets Asterisk's image with
   `docker/asterisk/get.sh` (local copy, registry, or a build).
2. Saves them with `docker save` and copies them with `scp`, together with the checkout's
   `compose.yml`, `neopbx-docker.sh` and `install.sh`. Asterisk's image goes only when the host
   does not have the same build already.
3. Runs `neopbx-docker.sh update --images-from` from the copied files on the host (or
   `install.sh --images-from --yes` with `--install`), which first copies the new `compose.yml`
   and manager script into the install folder.
4. Asks `GET /api/health` on the host's loopback address until the server answers with the
   checkout's version and `"asterisk":"connected"`, then removes the copied files.

```sh
git pull
install/remote-update.sh --dry-run pbx1     # print every command, run none
install/remote-update.sh pbx1               # update the install on pbx1
install/remote-update.sh --install pbx1     # the first install
```

The host is anything ssh takes: a name from `~/.ssh/config` or `user@host`. ssh runs with
`BatchMode`, so the key must work without a password, and the user there must be root or may use
sudo without a password. The host needs the same architecture as the machine that builds. Write
the host's `.env` before the first install to start with your own settings (external address,
local networks, a trusted proxy); the update never overwrites it.

Options: `--checkout DIR` (default: the checkout the script is in), `--dir DIR` (the install
folder on the host, default `/opt/neopbx`), `--remote-dir DIR` (where the files go on the host,
default `/var/tmp/neopbx-update`), `--port PORT` (the server's port for the health check, default
3376), `--force` (hand `--force` to the update), `--timeout SECONDS` (default 240),
`--keep-images` (leave the tarballs on the host), `--dry-run`. `--help` lists them. After a
failure the copied files stay on the host for a second try. The scripts in the upload folder run
as root, so the script makes that folder for the ssh user alone (mode 0700) and refuses one that is
a link or belongs to another user.

## Backup

There are no backup commands yet (#123). By hand:

```sh
cd /opt/neopbx
sudo bash neopbx-docker.sh stop
sudo tar -czf /root/neopbx-$(date +%F).tar.gz .env compose.yml data
sudo bash neopbx-docker.sh start
```

Stopping both containers gives a consistent copy of the database. The tarball holds the server's
secret, the ARI password and every account's password hash: keep it like a password. To restore,
unpack it into `/opt/neopbx` on a machine that has the images (`docker load`) and run
`sudo bash /opt/neopbx/neopbx-docker.sh start`; the entrypoint fixes the owners. The copy of
`neopbx-docker.sh` is not in the tarball: take it from the checkout's `install/` folder.

## Uninstall

```sh
sudo bash /opt/neopbx/neopbx-docker.sh uninstall           # asks first
sudo bash /opt/neopbx/neopbx-docker.sh uninstall --purge   # also deletes data, settings, images
```

Without `--purge` the containers go, and `.env` and `data/` stay; an install into the same folder
uses them again, with the same owner account. `--purge` deletes `/opt/neopbx` and both images;
with `DATA_ROOT` elsewhere it deletes the `neopbx` and `asterisk` folders in it and leaves the
rest of that folder.

## Images and tags

- `ghcr.io/neodeskapp/neopbx`: the server, built from `docker/Dockerfile` for amd64 and arm64.
  `.github/workflows/docker-publish.yml` publishes it after each version bump on main with the
  tags `dev`, the version (such as `0.0.13`) and `sha-<commit>`. There is no `latest` before the
  first release. Only main writes to the registry; a run by hand on another branch only builds.
- `ghcr.io/neodeskapp/neopbx-asterisk`: Asterisk, tagged with its recipe's ref
  ([asterisk-build.md](asterisk-build.md)).

`install/compose.yml` names the version of its own commit and the Asterisk ref of its own recipe,
so a checkout installs the images that belong to it. `repotool bump-version` moves the server tag
with every version; CI fails when the Asterisk tag is not what `docker/asterisk/ref.sh` prints,
so a recipe change updates `compose.yml` in the same pull request.

The server image: Alpine with `ca-certificates`, `tzdata`, `su-exec` and `setpriv`, the static binary at
`/usr/local/bin/neopbx-server` and as `neopbx` (the command line), data under `/var/lib/neopbx`,
a health check on `/api/health`, no secrets inside (the server makes its secret and the ARI
password in the data folder at the first start). The web app and the Go binary are built on the
build machine's platform and cross-compiled, so a multi-arch build emulates only the last
stage. `.node-version` and the Dockerfile's `ARG NODE_VERSION` must agree; CI checks it.

## Tests

| What | Where it runs | What it proves |
|---|---|---|
| `install/test/unit.sh` | CI (install-checks), anywhere | The settings file (written once, missing keys added once, values kept), versions, the supported systems, the update's plan for Asterisk (start, keep, recreate, wait for calls), the arguments, the refusal to install a release |
| `install/test/remote-update.sh` | CI (install-checks), anywhere | `remote-update.sh`: the arguments (hosts, folders and numbers it refuses), the quoting of commands for the remote shell, the upload folder (made for the ssh user alone, links refused), the host check (sudo, architecture), when Asterisk's image is copied, the health check, and a dry run that prints the whole update and calls no ssh, scp or Docker |
| ShellCheck | CI (install-checks) | Every script |
| `install/test/e2e.sh IMAGES` | CI (install), or a container with its own network | Install, owners and modes, first start without restarts, the owner's password in no log, sign-in, `GET /api/pbx/status` connected and matching the disk, the failsafe loaded, an update of the server that leaves Asterisk running, an update of Asterisk, the server stopped alone with Asterisk running on with the failsafe, start, uninstall keeping data, a second install over it, purge, and no `ERROR` in either log outside `install/test/log-allow.txt` |

`e2e.sh` takes the host's ports; run it only on a machine where nothing else uses them. On a
shared machine run it inside docker-in-docker:

```sh
docker run -d --privileged --name neopbx-e2e docker:29.1.3-dind dockerd --host=unix:///var/run/docker.sock
docker exec neopbx-e2e apk add --no-cache bash curl iproute2 coreutils
docker cp install neopbx-e2e:/src/install                      # and the image tarballs to /images
docker exec neopbx-e2e bash /src/install/test/e2e.sh /images --any-os
docker rm -f neopbx-e2e
```

## Not there yet

- The native install with systemd units from the tarballs (#120).
- Installing a release, with SHA256SUMS and its signature checked against the release key (#121).
  The registry packages are private until then.
- The installer's terminal logo, which the owner draws (#122). The header is one plain line.
- Backup and restore commands (#123).
- The server deleting the first owner password file after the password changed (#124).
