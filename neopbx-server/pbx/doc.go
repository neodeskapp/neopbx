// Package pbx is the part of the server that owns its link to Asterisk.
//
// Asterisk and the server are two processes. The server never starts
// Asterisk: in Docker they are two containers, natively two systemd units.
// Asterisk keeps running when the server stops, and its failsafe
// dialplan (emergency calls, the inbound fallback) takes new calls while
// no server is connected.
//
// A Service does four things:
//
//   - It writes Asterisk's configuration. A Source gives the model
//     (astconf.Config plus the users and devices the call engine knows);
//     the service renders it, writes the files that changed into the
//     configuration folder and reloads the modules that read them. It
//     does this at the start and after Changed, debounced, one apply at a
//     time. A model that does not validate and a write that fails leave
//     the old files.
//   - It keeps the ARI connection up (asterisk/ari) and runs the call
//     engine on it, with a directory fed from the same model.
//   - It reports the link's state (Status): connected or not and since
//     when, Asterisk's version and start, the applied revision and
//     whether the files on disk still match it, whether a restart is
//     needed and why, the last failed apply, registered devices and
//     active calls.
//   - It restarts Asterisk when asked (Restart). Files that Asterisk reads
//     only at its start (asterisk.conf, modules.conf, the transports) take
//     effect only then. The service sends "core restart when convenient"
//     or "core restart now" over Asterisk's control socket, the way
//     "asterisk -rx" does. Asterisk restarts in place, in its own process,
//     so this works the same in a container and under systemd. Unloading
//     and loading modules over ARI cannot do it: res_pjsip refuses to
//     unload while it is in use, and modules.conf and asterisk.conf are
//     read only when the process starts. A restart drops calls, so the
//     service never restarts on its own; it says a restart is needed.
//
// Later parts plug their data in as a Part of the SettingsSource and call
// Changed when it changes; docs/pbx-link.md shows how.
package pbx
