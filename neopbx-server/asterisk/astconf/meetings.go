package astconf

// FilePJSIPMeetings holds the endpoint through which the call engine
// bridges phone callers into video meetings (docs/meetings.md).
const FilePJSIPMeetings = "pjsip_meetings.conf"

// MeetingsEndpoint is the PJSIP endpoint of LiveKit SIP, the room's side
// of a caller in a meeting. The engine dials
// PJSIP/meet-sfu/sip:<room>@<host>:<port>.
const MeetingsEndpoint = "meet-sfu"

// MeetingsContext is the context of the meetings endpoint. Nothing comes
// in through it: the endpoint has no identify section and no
// credentials, so a request from LiveKit SIP never matches it, and the
// context has no dialplan.
const MeetingsContext = "neopbx-meetings"

// MeetingsSFU is LiveKit SIP on this machine.
type MeetingsSFU struct {
	// Host and Port are where LiveKit SIP listens (127.0.0.1).
	Host string
	Port int
	// Codecs are the codecs offered to it, in order.
	Codecs []string
}

// renderMeetings writes the meetings endpoint, or a file with only a
// comment when meetings take no phone calls.
func renderMeetings(cfg Config) *confWriter {
	w := newConfWriter(FilePJSIPMeetings)
	m := cfg.Meetings
	if m == nil {
		w.comment("", "Video meetings take no phone calls on this server.")
		return w
	}
	codecs := m.Codecs
	if len(codecs) == 0 {
		codecs = []string{"g722", "ulaw", "alaw"}
	}
	w.section(MeetingsEndpoint, "LiveKit SIP: phone callers in video meetings. Only the call engine dials it.")
	w.set("type", "endpoint")
	w.set("context", MeetingsContext)
	w.set("transport", TransportName(TransportUDP))
	w.set("aors", MeetingsEndpoint)
	w.set("disallow", "all")
	w.set("allow", joinComma(codecs))
	w.set("dtmf_mode", "rfc4733")
	w.setBool("direct_media", false)
	w.setBool("rtp_symmetric", true)
	w.setBool("send_pai", false)
	w.section(MeetingsEndpoint)
	w.set("type", "aor")
	w.set("contact", sipURI("", m.Host, m.Port, TransportUDP))
	w.setInt("qualify_frequency", 0)
	return w
}

func joinComma(list []string) string {
	out := ""
	for i, s := range list {
		if i > 0 {
			out += ","
		}
		out += s
	}
	return out
}

// The meetings endpoint reloads with res_pjsip like the others.
func init() { fileOwners[FilePJSIPMeetings] = owner{module: "res_pjsip.so"} }
