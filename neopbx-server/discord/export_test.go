package discord

import "time"

// FramesNotDecrypted counts the frames from the channel that the link's
// DAVE sessions could not decrypt.
func FramesNotDecrypted(l *Link) uint64 { return l.dave.notDecrypted.Load() }

// Flow sums up, per speaker, what happened to their frames on the way to
// the callers.
func Flow(l *Link) string { return l.dave.flow.String() }

// FromPhone counts the 20 ms frames the link took from Asterisk.
func FromPhone(l *Link) int64 { return l.stats.fromPhone.Load() }

// SlowUplink makes the link's uplink take d longer per frame, as on a
// busy server.
func SlowUplink(l *Link, d time.Duration) { l.uplinkWork.Store(int64(d)) }

// PhoneDropped counts the callers' frames the uplink dropped to keep up.
func PhoneDropped(l *Link) int64 { return l.stats.phoneDropped.Load() }
