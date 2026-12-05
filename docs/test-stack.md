# The test stack

The browser tests and the screenshots run against real NeoPBX servers on throwaway data: the
binary built from the checkout, a fresh database seeded with the sample company Fernhill IT, on a
free port of 127.0.0.1. `.github/test-stack/up.sh` starts and stops them, the same way on a
developer's machine and in CI. It builds nothing and needs no Asterisk: where the binary knows the
setting, it runs with `NEOPBX_ASTERISK=off`.

## Build

The server must carry the web app, and the stack needs `devseed` next to it:

```sh
(cd web-ui && npx -y npm@11.6.2 ci && NEOPBX_KIT=1 npm run build)
cd neopbx-server
go run ./cmd/embed-webui
go build -o /tmp/neopbx-bin/neopbx-server .
go build -o /tmp/neopbx-bin/devseed ./cmd/devseed
```

`NEOPBX_KIT=1` keeps the component kit (`/kit`) in the build, which the fixture-server spec needs;
CI builds once this way for both runs. Leave it out for screenshots of a production build.

## Start and stop

```sh
.github/test-stack/up.sh start main /tmp/neopbx-bin       # prints http://127.0.0.1:<port>
.github/test-stack/up.sh url main
.github/test-stack/up.sh secrets main                     # the secrets folder
.github/test-stack/up.sh mail main                        # the folder its mails go to
.github/test-stack/up.sh logs main                        # the end of the logs, without secrets
.github/test-stack/up.sh stop main                        # stops it and removes its data
```

Each instance has a name (lower-case letters, digits and dashes) and a folder
`${RUNNER_TEMP:-$TMPDIR}/neopbx-stack-<name>` with `data/`, `secrets/` (mode 0700), `mail/` (mode
0700), `logs/`, `env` (the server's settings) and `url`. Every instance runs with
`NEOPBX_MAIL_SINK_DIR` set to its `mail/` folder: each mail the server sends is a JSON file there,
and nothing goes to a mail server. `NEOPBX_PUBLIC_URL` is the instance's own address, so "Forgot
password" can build its links. Settings after the binary folder go to the server:

```sh
.github/test-stack/up.sh start idle /tmp/neopbx-bin NEOPBX_SESSION_IDLE_SECONDS=10
```

Environment of `start`:

| Variable                  | Effect                                                                                  |
| ------------------------- | --------------------------------------------------------------------------------------- |
| `STACK_DB=postgres`       | PostgreSQL 17 in a container `neopbx-<name>-pg` instead of SQLite; `stop` removes it    |
| `STACK_SEED=0`            | No seed: a new server, for the first-run setup                                          |
| `STACK_SESSION_LIMIT=off` | 1000 sessions per account instead of 10, for suites that sign one account in many times |
| `FAKEIDP_BROWSER_URL`     | The address browsers reach the fake provider at when a proxy is in front of it, such as a dev instance on a tailnet |

Every instance runs with the rate limits and the per-address failure limit raised, because the
suites send everything from one address. The account lockout keeps its default (10 failures).

## The seed

`neopbx-server/cmd/devseed` writes only into a database that carries the marker row
`('devseed_test_stack', '1')` in `server_config`. `devseed mark` writes the marker, and only into a
database without accounts; `devseed seed DIR` then runs every step once and writes the secrets into
`DIR`. `devseed steps` lists the steps. Later parts add their sample data as steps at the end of
`steps.go`.

| Account                          | Role                             | Department  |
| -------------------------------- | -------------------------------- | ----------- |
| `e2e_owner` (Clara Fernhill)     | owner                            | Fernhill IT |
| `e2e_system_admin` (Jonas Weber) | system admin                     | Fernhill IT |
| `e2e_manager` (Mira Novak)       | manager                          | Support     |
| `e2e_group_admin` (Tobias Lang)  | group admin                      | Sales       |
| `e2e_receptionist` (Lea Brandt)  | receptionist                     | Fernhill IT |
| `e2e_user` (Ben Schulz)          | user                             | Support     |
| `e2e_second_factor` (Ada Kim)    | user, signs in with TOTP         | Support     |
| `e2e_lockout` (Pia Krause)       | user, locked by the lockout test | Accounting  |

All of them share one password and have an address at `fernhill.example`. The seed also saves
mail settings for the made-up mail server `smtp.fernhill.example`, so the server writes every mail
into the folder. Seven colleagues without a password (one of them disabled) fill
the lists, and `m.hoffmann` has an expired password link. The departments are Fernhill IT (the
default), Support, Sales and Accounting. The people are invented.

Core calling (calling.md): most of these people have an extension (200 to 203 in Fernhill IT,
300 to 302 in Support, 400 in Sales, 500 in Accounting) with a desk phone, a web caller or an app.
Two trunks from templates are there and off, with made-up logins: "Plusnet main line" for Fernhill
IT, Support and Accounting, and "Telekom sales line" for Sales, each with ten DIDs from +49 30
23125 000 and 100. Some DIDs point at extensions, anonymous callers on the main number go to
Support, Sales has an outbound rule and an emergency caller ID of its own, one range is blocked,
the refused ranges of Germany are in, and the journal has four calls, plus 45 calls of every kind
on the five days before the seed, each with its legs and segments (step `call-log`).

The secrets folder holds:

| File                           | What                                                                                       |
| ------------------------------ | ------------------------------------------------------------------------------------------ |
| `e2e_password`                 | The password of the e2e accounts. A file that is there before the seed keeps its password. |
| `second_factor_totp_secret`    | The TOTP secret of `e2e_second_factor`, base32                                             |
| `second_factor_recovery_codes` | Its eight recovery codes, one per line                                                     |
| `expired_password_link`        | The token of the expired link                                                              |
| `fake_idp_client_secret`       | The client secret the fake OpenID Connect provider takes                                   |
| `fake_ldap_password`           | The password of the fake directory's people and its service account                       |
| `fake_ldap_ca.pem`             | The fake directory's certificate                                                           |

Nothing prints them. Don't copy them into the repository, an issue or a screenshot.

### The fake identity provider and directory

A seeded instance also runs `devseed fake-idp` on two free ports of 127.0.0.1: an OpenID Connect
provider and an LDAP directory with StartTLS (`internal/fakeoidc`, `internal/fakeldap`). The seed
step `identity` points the provider **Fernhill Login** and the directory settings at them, with
127.0.0.1 as their allowed network; `idp_url` in the instance's folder holds the provider's
address and `stop` ends it. The provider's sign-in page has a button per invented person:
Nora Vogel (group `fernhill-support-leads`, so manager in Support) and Emil Hartmann. The
directory knows `lena.richter` (group `reception`, so receptionist) and `paul.schmitt`, with the
password in `fake_ldap_password`. Without `devseed fake-idp` the step seeds the same settings,
switched off. `web-ui/e2e/identity` signs them in.

### A simulated Asterisk

An instance started with `NEOPBX_ASTERISK=on NEOPBX_ASTERISK_SIMULATED=on` runs the real call
engine against an Asterisk in memory (`asterisk/simulated`): every seeded device that is on is a
phone (registered, except the web callers) that answers after three seconds, so calls made with
`POST /api/calls` go through the engine, the journal and the live events:

```sh
STACK_SESSION_LIMIT=off .github/test-stack/up.sh start live /tmp/neopbx-bin NEOPBX_ASTERISK=on NEOPBX_ASTERISK_SIMULATED=on
```

The live calls' browser tests read its address from `E2E_LIVE_URL` and its secrets from
`E2E_LIVE_SECRETS_DIR`, and skip without them.

## Browser tests

`web-ui/e2e` runs Playwright against four instances: `main` (seeded, every flow), `fresh` (no seed,
the first-run setup), `idle` (seeded, sessions end after 10 seconds without activity) and `live`
(seeded, with the simulated Asterisk, for the live calls).

```sh
s=.github/test-stack/up.sh
STACK_SESSION_LIMIT=off $s start main /tmp/neopbx-bin
STACK_SEED=0 $s start fresh /tmp/neopbx-bin
$s start idle /tmp/neopbx-bin NEOPBX_SESSION_IDLE_SECONDS=10
STACK_SESSION_LIMIT=off $s start live /tmp/neopbx-bin NEOPBX_ASTERISK=on NEOPBX_ASTERISK_SIMULATED=on
cd web-ui
export NEOPBX_URL=$(../$s url main) E2E_SECRETS_DIR=$(../$s secrets main)
export E2E_FRESH_URL=$(../$s url fresh)
export E2E_IDLE_URL=$(../$s url idle) E2E_IDLE_SECRETS_DIR=$(../$s secrets idle)
export E2E_LIVE_URL=$(../$s url live) E2E_LIVE_SECRETS_DIR=$(../$s secrets live)
npx playwright test --project chromium
```

- `e2e/global-setup.ts` signs each role's account in through the API once and keeps its session in
  `e2e/.auth/<role>.json`; a test picks one with `test.use({ role: 'manager' })`, or
  `role: 'anonymous'` for a page without a session.
- `e2e/stack.ts` has what tests need besides the browser: an API session, accounts and password
  links made as the owner, TOTP codes (a code works once, so `freshTotp` waits for the next one),
  and `readMails()`, the mails of the instance from the folder next to `E2E_SECRETS_DIR`.
- `expectNoAxeViolations(page)` from `e2e/fixtures.ts` runs axe with the WCAG 2.2 AA rules; every
  page a test opens is checked with it. Every test also fails on a console error, a failed request
  or an HTTP error, unless it allows the pattern (`test.use({ allowProblems: /.../ })`).
- The first-run spec uses its new server once: start `fresh` again before running it again.
- Without the variables the specs that need them skip. `NEOPBX_FIXTURES=1` runs the kit's spec
  and the console pages' specs (`e2e/people`) against the fixture server instead (see
  `web-ui/README.md`); CI runs both before the stack's flows.
- On a machine where other containers come and go, Chromium can abort a request with
  `ERR_NETWORK_CHANGED`; run the test again. CI does not see it.

CI runs the same in the job "browser tests against a seeded server" and keeps the screenshots of
failed tests (not the traces, which hold the sign-ins) as the artifact `e2e-report`.

## Screenshots

`web-ui/scripts/shots.ts` takes each page at 390, 768 and 1440 px, light and dark:

```sh
cd web-ui
node scripts/shots.ts --url "$NEOPBX_URL" --out /tmp/shots --pages /login,/set-password
node scripts/shots.ts --url "$NEOPBX_URL" --out /tmp/shots --pages / --role manager --secrets "$E2E_SECRETS_DIR"
node scripts/shots.ts --url "$NEOPBX_URL" --out /tmp/shots --pages /login --lang ar --widths 1440
```

`--role` signs that e2e account in first, `--lang` sets the language cookie, `--full` takes the
whole page. The pages show Fernhill IT, so the pictures carry no real data; the address under the
sign-in heading is the local one.
