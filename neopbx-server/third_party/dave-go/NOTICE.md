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
