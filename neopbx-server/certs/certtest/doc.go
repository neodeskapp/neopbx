// Package certtest holds the tests of the server's certificates against
// real peers, behind the build tag "asterisk": ACME orders, renewals and
// failures against Pebble, Let's Encrypt's test directory, and a phone
// that registers over TLS with the server's certificate at NeoPBX's own
// Asterisk image. Both run in the sandbox of package calls/sandbox, on an
// internal Docker network that has no route out, so no test ever reaches
// a real certificate authority.
//
//	go test -tags asterisk ./certs/certtest/
//
// The Pebble image is PebbleImage; .github/test-stack/run.sh pulls it.
package certtest

// PebbleImage is the Pebble release the tests run, pinned by digest.
const PebbleImage = "ghcr.io/letsencrypt/pebble:2.10.3@sha256:0c81f05db371f436c97fb894bd6d2ab8fc9c8e2ce40f8bef8a8e15941bcd75ef"
