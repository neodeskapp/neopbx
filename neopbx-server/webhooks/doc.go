// Package webhooks sends what happens on the phone system to other
// systems: each webhook is an address that gets the events it subscribes
// to as signed HTTP POST requests. docs/webhooks.md is the contract for
// receivers.
//
// # Events and the queue
//
// Something that happened is an Event (events.go has the catalogue). The
// parts of the server call Service.Emit, and Bridge turns what they
// publish on the event bus into events: the live state (calls, device
// registrations, trunks, presence, the link to Asterisk), the call
// journal's record of a call that ended, the numbers of the queues, and
// the audit log (accounts, sign-ins, tokens and every other change).
// Emit writes the event into webhook_events, so a restart loses nothing
// that was emitted.
//
// Service.Run hands each new event to every webhook that wants it: its
// type is one the webhook subscribed to, and it lies in the webhook's
// department when the webhook has one. One row per webhook goes into
// webhook_deliveries, and a unique index keeps an event from reaching a
// webhook twice.
//
// # Deliveries
//
// A delivery is tried until it succeeds, up to MaxAttempts times, with
// Backoff between attempts (30 s doubling to 6 h, 20 % jitter either
// way; a Retry-After answer can ask for longer). The row keeps the last
// attempt's request (headers and body) and answer (status, headers and the
// start of the body) for the console's delivery log, for 30 days. A
// webhook that failed DisableAfterFailures times in a row over at least
// DisableAfterTime, or answered 410 Gone, is paused with an audit entry.
//
// The request is a POST of the JSON Payload with the headers
// X-NeoPBX-Event, X-NeoPBX-Delivery, X-NeoPBX-Timestamp and
// X-NeoPBX-Signature: "sha256=" and the hex HMAC-SHA256 of the timestamp,
// a dot and the body, keyed with the webhook's secret (Sign). The secret
// is made by the server, shown once and stored sealed.
//
// # Outgoing addresses
//
// Every connection goes through console/ssrfguard: public addresses only,
// and private ones inside the networks the webhook allows. The check runs
// on the address the dialer connects to, so redirects and names that
// resolve elsewhere are covered.
package webhooks
