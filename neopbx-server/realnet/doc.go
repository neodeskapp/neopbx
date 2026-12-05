// Package realnet is the real-network smoke test: a small check, meant to
// run nightly on a test server, that a NeoPBX instance still makes calls
// through a real provider's trunk.
//
// A run reads a settings file on the server (mode 0600): the instance's
// address, the file with an API token, the trunk, the trunk's own numbers
// and the numbers the owner allows. It creates two test extensions with a
// device each, registers a phone of the phone farm on each device, calls
// one of the trunk's own numbers from the first so that the call comes
// back in on that DID to the second, checks the audio by frequency both
// ways, the caller ID that arrives and the call journal, asks the dry run
// where 110 and 112 would go without dialling them, and removes what it
// made. It writes a result file next to the settings and can open or
// update a GitHub issue.
//
// The probe mode is the checklist for a provider without a template run
// by a program: on a generic trunk it tries the documented caller ID
// modes one after the other against the trunk's own number and reports
// which the provider took, and where the dialled number arrives.
//
// Three rules hold without exception (docs/real-network-test.md):
//
//   - It never dials an emergency number. The guard refuses everything
//     that is not exactly one of the listed numbers, and the listed
//     numbers cannot be emergency, short, premium or foreign numbers.
//     Emergency routing is checked with the dry run only.
//   - It calls only the trunk's own numbers and the numbers the owner
//     listed, and at most the daily cap of calls, counted in a file next
//     to the settings before each call.
//   - It never takes the trunk's login as input: the login is set up by
//     another command that reads it from standard input. A run reads the
//     trunk through the API only to hide its login and hosts and to put
//     its settings back. Numbers appear in its output with their last
//     three digits only, and the trunk's login, hosts and the token
//     never.
package realnet
