package sipws

import (
	"bytes"
	"errors"
	"strings"
)

// Why the proxy refuses a message from the browser. Each is a reason in
// the metrics and the close frame.
var (
	errNotSIP       = errors.New("not a SIP message")
	errMethod       = errors.New("a SIP method the web caller does not use")
	errFromUser     = errors.New("a request that names another user in From")
	errAuthUser     = errors.New("credentials of another user")
	errMissingFrom  = errors.New("a request without From")
	errMissingTo    = errors.New("a request without To")
	errHeaderFolded = errors.New("a folded header line")
	errLineEnd      = errors.New("a header line that does not end in CRLF")
	errTwice        = errors.New("a request with From or To twice")
)

// methods are the requests a web caller sends. Everything else is refused
// before Asterisk sees it.
var methods = map[string]bool{
	"REGISTER": true, "INVITE": true, "ACK": true, "BYE": true, "CANCEL": true, "OPTIONS": true,
	"INFO": true, "UPDATE": true, "REFER": true, "NOTIFY": true, "SUBSCRIBE": true, "MESSAGE": true,
	"PRACK": true,
}

// checkFromBrowser decides whether a message the browser sent may go to
// Asterisk on the socket of the device whose SIP user is username.
//
// Keep-alives (CRLF) and responses pass. A request must be one of methods; a request that is not
// inside a dialog (its To has no tag) must name the device's user in From,
// because Asterisk finds the endpoint by that user; and credentials in
// Authorization or Proxy-Authorization must be the device's. A request
// inside a dialog carries the dialog's own From (for a call the browser
// took, the address Asterisk called), which Asterisk matches by Call-ID and
// tags, not by user.
func checkFromBrowser(msg []byte, username string) error {
	// A keep-alive of RFC 5626: Asterisk pings each connection with a
	// double CRLF and the browser answers with one.
	if len(msg) > 0 && len(bytes.Trim(msg, "\r\n")) == 0 && len(msg) <= 4 {
		return nil
	}
	head, _, _ := bytes.Cut(msg, []byte("\r\n\r\n"))
	lines := strings.Split(string(head), "\r\n")
	first := lines[0]
	if strings.HasPrefix(first, "SIP/2.0 ") {
		return nil
	}
	// Asterisk's parser also ends a line at a bare LF or CR. A header
	// hidden behind one would reach Asterisk unchecked.
	if n := bytes.Count(head, []byte("\r\n")); bytes.Count(head, []byte("\n")) != n || bytes.Count(head, []byte("\r")) != n {
		return errLineEnd
	}
	method, rest, ok := strings.Cut(first, " ")
	if !ok || !strings.HasSuffix(rest, " SIP/2.0") {
		return errNotSIP
	}
	if !methods[method] {
		return errMethod
	}
	var from, to string
	var haveFrom, haveTo bool
	for _, line := range lines[1:] {
		if line == "" {
			continue
		}
		if line[0] == ' ' || line[0] == '\t' {
			return errHeaderFolded
		}
		name, value, ok := strings.Cut(line, ":")
		if !ok {
			return errNotSIP
		}
		value = strings.TrimSpace(value)
		switch strings.ToLower(strings.TrimSpace(name)) {
		case "from", "f":
			if haveFrom {
				return errTwice
			}
			from, haveFrom = value, true
		case "to", "t":
			if haveTo {
				return errTwice
			}
			to, haveTo = value, true
		case "authorization", "proxy-authorization":
			if u, ok := digestUsername(value); !ok || u != username {
				return errAuthUser
			}
		}
	}
	if !haveFrom {
		return errMissingFrom
	}
	if !haveTo {
		return errMissingTo
	}
	if hasTag(to) {
		return nil
	}
	if uriUser(from) != username {
		return errFromUser
	}
	return nil
}

// addressPart returns the URI of a From or To value without its display
// name and header parameters.
func addressPart(v string) (uri string, params string) {
	v = strings.TrimSpace(v)
	if strings.HasPrefix(v, `"`) {
		// Skip the quoted display name, which may hold anything.
		i := 1
		for i < len(v) && v[i] != '"' {
			if v[i] == '\\' {
				i++
			}
			i++
		}
		v = v[min(i+1, len(v)):]
	}
	if open := strings.IndexByte(v, '<'); open >= 0 {
		end := strings.IndexByte(v[open:], '>')
		if end < 0 {
			return "", ""
		}
		return v[open+1 : open+end], v[open+end+1:]
	}
	uri, params, _ = strings.Cut(strings.TrimSpace(v), ";")
	return uri, ";" + params
}

// uriUser is the user part of the URI in a From or To value, "" for none.
func uriUser(v string) string {
	uri, _ := addressPart(v)
	lower := strings.ToLower(uri)
	switch {
	case strings.HasPrefix(lower, "sip:"):
		uri = uri[4:]
	case strings.HasPrefix(lower, "sips:"):
		uri = uri[5:]
	default:
		return ""
	}
	user, _, ok := strings.Cut(uri, "@")
	if !ok {
		return ""
	}
	user, _, _ = strings.Cut(user, ":") // a password in the URI
	return user
}

// hasTag reports whether a To value carries a tag parameter.
func hasTag(v string) bool {
	_, params := addressPart(v)
	for _, p := range strings.Split(params, ";") {
		name, _, _ := strings.Cut(strings.TrimSpace(p), "=")
		if strings.EqualFold(name, "tag") {
			return true
		}
	}
	return false
}

// digestUsername reads the username of a Digest credential.
func digestUsername(v string) (string, bool) {
	scheme, rest, ok := strings.Cut(strings.TrimSpace(v), " ")
	if !ok || !strings.EqualFold(scheme, "Digest") {
		return "", false
	}
	for len(rest) > 0 {
		rest = strings.TrimLeft(rest, " ,\t")
		name, after, ok := strings.Cut(rest, "=")
		if !ok {
			return "", false
		}
		name = strings.TrimSpace(name)
		after = strings.TrimLeft(after, " \t")
		var value string
		if strings.HasPrefix(after, `"`) {
			end := 1
			for end < len(after) && after[end] != '"' {
				if after[end] == '\\' {
					end++
				}
				end++
			}
			if end >= len(after) {
				return "", false
			}
			value, rest = after[1:end], after[end+1:]
		} else {
			value, rest, _ = strings.Cut(after, ",")
			value = strings.TrimSpace(value)
		}
		if strings.EqualFold(name, "username") {
			return value, true
		}
	}
	return "", false
}
