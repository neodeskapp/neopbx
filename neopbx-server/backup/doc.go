// Package backup makes and restores NeoPBX's backups: one archive file
// with the database, the settings file, the keys of the data folder and
// the folders features register, and a manifest that says what is in it.
//
// # The archive
//
// A backup is a tar file with two entries, so tar can list it:
//
//	manifest.json        what the backup is: version, time, contents, sizes,
//	                     the payload's SHA-256. Never encrypted.
//	payload.tar.gz       the contents, a gzip-compressed tar; with a
//	  or .tar.gz.age     passphrase encrypted with age (scrypt).
//
// The payload's first entry is files.json, every file of the payload with
// its size and SHA-256; a restore checks each one. Its paths:
//
//	database/neopbx.db   SQLite: a copy made with VACUUM INTO, consistent
//	                     while the server writes
//	database/neopbx.sql  PostgreSQL: pg_dump of the server's schema, plain SQL
//	keys/secret          the server secret, which seals the second factors
//	                     and stored passwords in the database
//	keys/ari-password    the password of Asterisk's ARI user
//	keys/certs/...       the certificates and their keys
//	settings/neopbx.env  the env file NEOPBX_ENV_FILE names
//	files/<item>/...     the folders of Items: Asterisk's custom/ and what
//	                     later features add
//
// The keys and the env file are only in a backup with a passphrase, since
// the file leaves the machine. Without one the manifest says so, and a
// restore on another machine needs the old secret (see Stage).
//
// # Restore
//
// A restore runs in three steps, so it never leaves a half-restored
// install:
//
//  1. Stage checks the archive (manifest, version, checksums, passphrase)
//     and unpacks it into DATA_DIR/restore/staged. Nothing of the install
//     changes.
//  2. Prepare copies each staged part next to its place on disk and writes
//     the plan, DATA_DIR/restore/plan.json.
//  3. Apply, with the server stopped, swaps every part in with renames, and
//     the PostgreSQL database in one transaction, writing its progress into
//     the plan. A failure rolls the renames back. After a crash Recover
//     finishes or rolls back from the plan at the next start.
//
// The server applies a pending plan at its start, before it opens the
// store; the console's restore stages, prepares and asks for a restart.
// "neopbx-server restore" does all three while the server is stopped.
package backup
