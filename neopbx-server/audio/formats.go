package audio

// The file formats NeoPBX writes for Asterisk, by the extension Asterisk
// knows them under. Asterisk picks the file whose format costs the least to
// send to a channel: a G.711 call plays .ulaw or .alaw as it is, a G.722
// call .g722, and every other codec (Opus, GSM) gets the 16 kHz .sln16
// translated. Each file is the same sound.
const (
	FormatULaw  = "ulaw"
	FormatALaw  = "alaw"
	FormatG722  = "g722"
	FormatSLN16 = "sln16"
)

// Formats lists the formats in the order they are written.
var Formats = []string{FormatULaw, FormatALaw, FormatG722, FormatSLN16}

// Encoded is one sound in every format Asterisk plays.
type Encoded struct {
	// Files maps an extension from Formats to the file's bytes.
	Files map[string][]byte
	// DurationMS is how long the sound plays.
	DurationMS int64
}

// Encode resamples s to 8 and 16 kHz and writes every format.
func Encode(s Signal) Encoded {
	narrow := Int16(Resample(s, 8000).Samples)
	wide := Int16(Resample(s, 16000).Samples)
	ulaw := make([]byte, len(narrow))
	alaw := make([]byte, len(narrow))
	for i, v := range narrow {
		ulaw[i] = ULaw(v)
		alaw[i] = ALaw(v)
	}
	// G.722 packs two samples into a byte
	if len(wide)%2 == 1 {
		wide = append(wide, 0)
	}
	g722 := NewG722Encoder().Encode(make([]byte, 0, len(wide)/2), wide)
	return Encoded{
		Files: map[string][]byte{
			FormatULaw:  ulaw,
			FormatALaw:  alaw,
			FormatG722:  g722,
			FormatSLN16: SLN(wide),
		},
		DurationMS: (int64(len(wide))*1000 + 8000) / 16000,
	}
}

// DecodeSLN16 reads a .sln16 file back into a signal.
func DecodeSLN16(data []byte) Signal {
	return Signal{Rate: 16000, Samples: Float(ReadSLN(data))}
}
