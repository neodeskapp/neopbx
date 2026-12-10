# dave-go in NeoPBX

This is the code of github.com/thomas-vilte/dave-go v0.5.1 (Apache License 2.0, see LICENSE),
without its copy of Discord's protocol text and its images. `neopbx-server/go.mod` replaces the
module with this folder.

Changed by NeoPBX:

- `session/session.go`: the option `WithSendRetention`. dave-go keeps encrypting with the previous
  epoch's key for ten seconds after a transition, so a member the transition removed can decrypt
  what the session sends for that long; with `WithSendRetention(0)` the session switches to the
  new key at execute_transition, as Discord's DAVE protocol says. The default is unchanged.

The Discord bridge (`neopbx-server/discord`) and the fake Discord's speakers use
`WithSendRetention(0)`. When dave-go offers the same upstream, this folder and the replace go.

## Taking a new dave-go release

Dependabot does not offer dave-go updates (`.github/dependabot.yml` ignores it, because the
replace would keep this folder whatever version `go.mod` names). Watch the project's releases and
take one by hand:

```sh
v=v0.5.2   # the new release
mkdir -p /tmp/dave-$v && cd /tmp/dave-$v
curl -fsSO "https://proxy.golang.org/github.com/thomas-vilte/dave-go/@v/$v.zip"
unzip -q "$v.zip"
diff -ru <path to repo>/neopbx-server/third_party/dave-go "github.com/thomas-vilte/dave-go@$v"
```

1. Replace this folder's code with the release's, without `protocol.md` (CC BY-NC-SA, which
   does not fit AGPL-3.0), `assets`, `README.md`, `CHANGELOG.md`, `.github`, `.gitignore` and
   `.golangci.yml`. Keep `LICENSE` and this file.
2. Put `WithSendRetention` and the line at the top of `session/session.go` back, unless the
   release has an option of its own for it.
3. Set the version in this file and in the `require` of `neopbx-server/go.mod`, run
   `go mod tidy` in `neopbx-server` and the tests of `neopbx-server/discord`;
   `TestSomeoneWhoLeftCannotDecryptTheCallers` fails when the send key no longer switches at
   execute_transition.
