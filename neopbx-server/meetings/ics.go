package meetings

import (
	"bytes"
	"fmt"
	"strings"
	"time"
	"unicode/utf8"
)

// Invitation is what a calendar invitation of a scheduled meeting says.
type Invitation struct {
	Meeting *Meeting
	// URL is the meeting's address; Passcode its passcode in plain text,
	// "" for none; DialIn the number callers dial, "" for none.
	URL, Passcode, DialIn string
	// OrganiserName and OrganiserEmail name the organiser.
	OrganiserName, OrganiserEmail string
	// Description is the text of the event: the link, the meeting number
	// and the passcode, in the invitee's language.
	Description string
	// Sequence counts the changes of the meeting, so calendars replace an
	// older copy.
	Sequence int64
	Now      time.Time
}

// ICS writes an invitation as an iCalendar file (RFC 5545) with method
// REQUEST, which calendars offer to add. Times are in UTC.
func ICS(inv Invitation) []byte {
	m := inv.Meeting
	var b bytes.Buffer
	line := func(s string) { b.WriteString(fold(s)) }
	line("BEGIN:VCALENDAR")
	line("VERSION:2.0")
	line("PRODID:-//NeoPBX//Meetings//EN")
	line("CALSCALE:GREGORIAN")
	line("METHOD:REQUEST")
	line("BEGIN:VEVENT")
	line("UID:meeting-" + m.Link + "@neopbx")
	line("DTSTAMP:" + icsTime(inv.Now))
	line("DTSTART:" + icsTime(m.StartsAt.Time))
	line("DTEND:" + icsTime(m.EndsAt.Time))
	line(fmt.Sprintf("SEQUENCE:%d", inv.Sequence))
	line("SUMMARY:" + icsText(m.Title))
	if inv.Description != "" {
		line("DESCRIPTION:" + icsText(inv.Description))
	}
	if inv.URL != "" {
		line("LOCATION:" + icsText(inv.URL))
		line("URL:" + inv.URL)
	}
	if inv.OrganiserEmail != "" {
		line("ORGANIZER;CN=" + icsParam(inv.OrganiserName) + ":mailto:" + inv.OrganiserEmail)
	}
	for _, i := range m.Invitees {
		cn := ""
		if i.Name != "" {
			cn = ";CN=" + icsParam(i.Name)
		}
		line("ATTENDEE" + cn + ";ROLE=REQ-PARTICIPANT;PARTSTAT=NEEDS-ACTION;RSVP=FALSE:mailto:" + i.Email)
	}
	line("STATUS:CONFIRMED")
	line("TRANSP:OPAQUE")
	line("END:VEVENT")
	line("END:VCALENDAR")
	return b.Bytes()
}

func icsTime(t time.Time) string { return t.UTC().Format("20060102T150405Z") }

// icsText escapes a TEXT value: backslash, semicolon, comma and line
// breaks.
func icsText(s string) string {
	r := strings.NewReplacer(`\`, `\\`, ";", `\;`, ",", `\,`, "\r\n", `\n`, "\n", `\n`, "\r", `\n`)
	return r.Replace(s)
}

// icsParam quotes a parameter value; quotes and line breaks cannot
// appear in one and are dropped.
func icsParam(s string) string {
	s = strings.Map(func(r rune) rune {
		if r == '"' || r == '\r' || r == '\n' {
			return -1
		}
		return r
	}, s)
	return `"` + s + `"`
}

// fold breaks a content line after 75 octets, never inside a character,
// and ends it with CRLF.
func fold(s string) string {
	var b strings.Builder
	n := 0
	for _, r := range s {
		size := utf8.RuneLen(r)
		if n+size > 75 {
			b.WriteString("\r\n ")
			n = 1
		}
		b.WriteRune(r)
		n += size
	}
	b.WriteString("\r\n")
	return b.String()
}
