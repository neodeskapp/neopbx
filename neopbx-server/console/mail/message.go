package mail

import (
	"bytes"
	"crypto/rand"
	"encoding/base64"
	"encoding/hex"
	"errors"
	"fmt"
	"mime"
	"mime/multipart"
	"mime/quotedprintable"
	"net/mail"
	"net/textproto"
	"strings"
	"time"
)

// Message is one mail as the transports take it.
type Message struct {
	// Kind names what the mail is about ("welcome", "test"), for the sink
	// and the log.
	Kind string
	// From is the sender, To the one recipient.
	From mail.Address
	To   string
	// Lang is the language the mail is written in (Content-Language).
	Lang    string
	Subject string
	// Text is the plain-text part, HTML the HTML part. Inline are images
	// the HTML shows by Content-ID.
	Text   string
	HTML   string
	Inline []Inline
}

// Inline is an image the HTML part refers to as cid:<ContentID>.
type Inline struct {
	ContentID   string
	ContentType string
	Name        string
	Data        []byte
}

// ErrAddress is a recipient that is not one plain email address.
var ErrAddress = errors.New("mail: the recipient is not an email address")

// Build writes the message in MIME form: multipart/alternative with the
// text part and the HTML part, the HTML in multipart/related with its
// images. Every header value is checked or encoded, so no value can add a
// header line.
func Build(m Message, now time.Time) ([]byte, error) {
	to, err := mail.ParseAddress(m.To)
	if err != nil || to.Address != strings.TrimSpace(m.To) {
		return nil, ErrAddress
	}
	if strings.ContainsAny(m.From.Address, "\r\n<>") || m.From.Address == "" {
		return nil, ErrFrom
	}
	var buf bytes.Buffer
	h := func(k, v string) { fmt.Fprintf(&buf, "%s: %s\r\n", k, v) }
	h("From", m.From.String())
	h("To", "<"+to.Address+">")
	h("Subject", mime.QEncoding.Encode("utf-8", oneLine(m.Subject)))
	h("Date", now.UTC().Format(time.RFC1123Z))
	h("Message-ID", "<"+randomHex(16)+"@"+domainOf(m.From.Address)+">")
	h("MIME-Version", "1.0")
	if lang := oneLine(m.Lang); lang != "" && !strings.ContainsAny(lang, " ;:") {
		h("Content-Language", lang)
	}
	h("Auto-Submitted", "auto-generated")

	alt := multipart.NewWriter(&buf)
	h("Content-Type", `multipart/alternative; boundary="`+alt.Boundary()+`"`)
	buf.WriteString("\r\n")

	if err := writeText(alt, "text/plain", m.Text); err != nil {
		return nil, err
	}
	if m.HTML != "" {
		if len(m.Inline) == 0 {
			if err := writeText(alt, "text/html", m.HTML); err != nil {
				return nil, err
			}
		} else {
			var related bytes.Buffer
			rel := multipart.NewWriter(&related)
			if err := writeText(rel, "text/html", m.HTML); err != nil {
				return nil, err
			}
			for _, in := range m.Inline {
				if err := writeInline(rel, in); err != nil {
					return nil, err
				}
			}
			if err := rel.Close(); err != nil {
				return nil, err
			}
			part, err := alt.CreatePart(textproto.MIMEHeader{
				"Content-Type": {`multipart/related; boundary="` + rel.Boundary() + `"`},
			})
			if err != nil {
				return nil, err
			}
			if _, err := part.Write(related.Bytes()); err != nil {
				return nil, err
			}
		}
	}
	if err := alt.Close(); err != nil {
		return nil, err
	}
	return buf.Bytes(), nil
}

func writeText(w *multipart.Writer, kind, body string) error {
	part, err := w.CreatePart(textproto.MIMEHeader{
		"Content-Type":              {kind + "; charset=utf-8"},
		"Content-Transfer-Encoding": {"quoted-printable"},
	})
	if err != nil {
		return err
	}
	qp := quotedprintable.NewWriter(part)
	if _, err := qp.Write([]byte(strings.ReplaceAll(strings.ReplaceAll(body, "\r\n", "\n"), "\n", "\r\n"))); err != nil {
		return err
	}
	return qp.Close()
}

func writeInline(w *multipart.Writer, in Inline) error {
	for _, v := range []string{in.ContentID, in.ContentType, in.Name} {
		if strings.ContainsAny(v, "\r\n\"<>") {
			return errors.New("mail: an inline image has a bad header value")
		}
	}
	part, err := w.CreatePart(textproto.MIMEHeader{
		"Content-Type":              {in.ContentType},
		"Content-Transfer-Encoding": {"base64"},
		"Content-ID":                {"<" + in.ContentID + ">"},
		"Content-Disposition":       {`inline; filename="` + in.Name + `"`},
	})
	if err != nil {
		return err
	}
	enc := base64.StdEncoding.EncodeToString(in.Data)
	for len(enc) > 76 {
		if _, err := part.Write([]byte(enc[:76] + "\r\n")); err != nil {
			return err
		}
		enc = enc[76:]
	}
	_, err = part.Write([]byte(enc + "\r\n"))
	return err
}

// oneLine joins the lines of a header value.
func oneLine(s string) string {
	return strings.Join(strings.Fields(strings.NewReplacer("\r", " ", "\n", " ").Replace(s)), " ")
}

func domainOf(address string) string {
	if i := strings.LastIndexByte(address, '@'); i >= 0 && i < len(address)-1 {
		return address[i+1:]
	}
	return "localhost"
}

func randomHex(n int) string {
	b := make([]byte, n)
	_, _ = rand.Read(b)
	return hex.EncodeToString(b)
}
