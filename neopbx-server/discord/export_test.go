package discord

// FramesNotDecrypted counts the frames from the channel that the link's
// DAVE sessions could not decrypt.
func FramesNotDecrypted(l *Link) uint64 { return l.dave.notDecrypted.Load() }
