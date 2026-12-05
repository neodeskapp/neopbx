<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/logo/logo-on-dark.svg">
    <img src="docs/assets/logo/logo-on-light.svg" alt="NeoPBX" height="64">
  </picture>
</p>

NeoPBX is a phone system you run yourself: a Go server with a web console, a web caller and apps,
on top of Asterisk. Everything it does can be done through the API, the command line and the web
console.

It is being built and has no release yet. Don't run it for real calls.

## What is in this repository

| Folder | What it is |
|---|---|
| `neopbx-server/` | The server: call engine, API, command line and console in one Go binary |
| `web-ui/` | The web console: SvelteKit app, components, shell and their tests ([web-ui/README.md](web-ui/README.md)) |
| `docker/` | Container builds; `docker/asterisk/` is NeoPBX's own Asterisk build ([docs](docs/asterisk-build.md)) |
| `docs/` | Notes for people who work on NeoPBX |
| `.github/` | The checks every pull request runs |

## Working on it

```sh
cd neopbx-server
go vet ./...
go test ./...
go run ./cmd/repotool help
```

Every change is a pull request against `main`. "CI passed" is the check a merge waits for.

## Licence

AGPL-3.0, see [LICENSE](LICENSE) and [NOTICE.md](NOTICE.md).
