# Release proofs

This branch proves a release on fresh GitHub runners: an older release is
installed from its published files, filled with data and updated, with real
calls against the carrier simulator before and after. It is never merged.

`proof/matrix.json` lists the jobs. For the next candidate:
`sed s/NEXT/X.Y.Z-rc.N/ proof/matrix-next.json >proof/matrix.json`, commit, push; the workflow Proof runs.
`matrix-extra.json` has the rarer ways of the scripts (tarballs, a rollback that is cut off or done twice, a
version that never gets healthy), for when the install scripts changed.

| Field | Values |
|---|---|
| `system` | `runner` (Ubuntu 24.04) or an image such as `debian:12`, run with systemd |
| `kind` | `docker` or `native` |
| `how` | `update` or `command` (by hand), `console`, `fresh`, `chain` (over the release `via`), `tarballs` (Docker), `advice`, `undo`, `back-and-forth`, `back-and-forth-console`, `automatic`, `failing`, `refused`, `restore` (what callers hear after restores) |
| `from`, `to` | releases as X.Y.Z; `to` may be `main`, the build this checkout pins, or `branch`, a build of the checkout itself (neither with `console`) |
| `link` | native: folders that are links to a second file system, `data` or `data,config`. `matrix-links.json` has the update by hand and from the console; `matrix-final.json` is for the final 1.2.0, not for 1.2.0-rc.1: `refused` (a link to a folder of root's), `failing` (an update that fails and goes back, a rollback with the database, a restore; once with `postgres`) and `undo` with `refusals` |
| `level` | the level of Asterisk's build after the update; the build itself is compared with the one `neopbx.sh` of `to` names |

A fresh install types what the website says at that moment (docs.neopbx.org), with the release under proof
in place of the one named there.

The program is `neopbx-server/cmd/proof`. Its log never holds a password.
