# Upstream

This package follows NeoDesk's server updater, read at commit 48f6d3f3d:

- `neodesk-server/console/updater` (`pending.go`, `swap.go`, `install.go`): the swap that keeps the
  running binary as `<binary>.prev`, the marker `<binary>.update-pending.json` that each start
  counts, the rollback after the failed starts, and exit status 3 so the supervisor starts the
  server again.
- `neodesk-server/console/restart` and `neodesk-server/console/servicedef`: how a restart is asked
  for and what the systemd unit allows.

What NeoPBX changed:

- The code is written new for NeoPBX, not copied file by file: one package, no compatibility
  layer, no NeoDesk names.
- Releases are checked against an ed25519 signature of a manifest with each binary's SHA-256
  (`manifest.go`, `keys.go`), with the public key compiled in.
- NeoDesk's client, Companion and desktop releases, its cluster restart and its editor of service
  definitions are left out. The native install's root unit (`install/neopbx.sh`) installs with
  `neopbx-server update install --request`; the server never writes its own unit.
- The Docker install is never updated by the server: the page names the manager's command.
