## server

The server itself: whether it runs, its version, its API description, its languages and its metrics.

### neopbx server app-settings

Show the app sign-in settings.

```sh
neopbx server app-settings [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/settings/apps`.

### neopbx server app-settings-set

Change the app sign-in settings.

```sh
neopbx server app-settings-set [flags]
```

| Flag | What it is |
|---|---|
| `--ios-bundle-id IOS_BUNDLE_ID` | the iOS bundle ID |
| `--ios-team-id IOS_TEAM_ID` | the Apple team ID |
| `--android-package-name ANDROID_PACKAGE_NAME` | the Android package name |
| `--android-sha256-fingerprints A,B` | the SHA-256 fingerprints of the Android signing certificates |
| `--return-urls A,B` | the registered app return URLs |

Needs the permission server.config; changes something, so the token needs read and write access; changes who may do what. Calls `PATCH /api/settings/apps`.

### neopbx server health

Check that the server and its database answer.

Shows the status, the server's version and whether the database answers. It needs no token, so a monitoring script can call it. The exit status is 8 when the database does not answer.

```sh
neopbx server health [flags]
```

Needs no token; only reads. Calls `GET /api/health`.

```sh
neopbx server health --url https://pbx.example.com
neopbx server health --value version
```

### neopbx server languages

List the languages the console can be in.

Lists the languages whose files the server has, with the server's default language.

```sh
neopbx server languages [flags]
```

Needs no token; only reads. Calls `GET /api/i18n/languages`.

```sh
neopbx server languages
neopbx server languages --value code
```

### neopbx server metrics

Print the server's Prometheus metrics.

Prints the metrics in Prometheus' text format. The route exists only while the metrics are on (NEOPBX_METRICS).

```sh
neopbx server metrics [flags]
```

Needs the permission metrics.view; only reads. Calls `GET /metrics`.

```sh
neopbx server metrics
neopbx server metrics --output metrics.txt
```

### neopbx server openapi

Save or print the description of the server's API.

The OpenAPI 3.1 description of every route, with the version of the running server. Save it with --output to feed it to a client generator.

```sh
neopbx server openapi [flags]
```

Needs no token; only reads. Calls `GET /api/openapi.json`.

```sh
neopbx server openapi --output openapi.json
neopbx server openapi --value info.version
```

### neopbx server parameters

List the documented settings with their values, sources and whether a change needs a restart.

```sh
neopbx server parameters [flags]
```

| Flag | What it is |
|---|---|
| `--q Q` | part of the name, the saved key or the text |
| `--source saved\|environment\|default` | only values from here |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission server.config; only reads. Calls `GET /api/system/parameters`.

```sh
neopbx server parameters --q sip
neopbx server parameters --source environment
```
