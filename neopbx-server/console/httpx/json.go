package httpx

import (
	"bytes"
	"compress/gzip"
	"crypto/sha256"
	"encoding/base64"
	"encoding/json"
	"net/http"
	"strconv"
	"strings"
	"time"
)

// CompressMinBytes is the size from which a JSON answer is compressed.
const CompressMinBytes = 1024

// Marshal encodes v as JSON: no escaping of <, > and &, no trailing
// newline. Structs keep their field order, so an answer built from a
// struct has its keys in a fixed order.
func Marshal(v any) ([]byte, error) {
	var buf bytes.Buffer
	enc := json.NewEncoder(&buf)
	enc.SetEscapeHTML(false)
	if err := enc.Encode(v); err != nil {
		return nil, err
	}
	return bytes.TrimSuffix(buf.Bytes(), []byte("\n")), nil
}

// ETag is the weak entity tag of a body: its length in hex and the first
// 27 characters of its SHA-256 in base64.
func ETag(body []byte) string {
	sum := sha256.Sum256(body)
	return `W/"` + strconv.FormatInt(int64(len(body)), 16) + "-" + base64.StdEncoding.EncodeToString(sum[:])[:27] + `"`
}

// Fresh reports whether the client's copy is still good, for a GET or HEAD
// with If-None-Match or If-Modified-Since. Every validator the request sent
// has to hold: If-None-Match must name etag (weak comparison, or "*"), and
// If-Modified-Since must not be before lastModified. A request that says
// Cache-Control: no-cache is never fresh.
func Fresh(r *http.Request, etag string, lastModified time.Time) bool {
	if r.Method != http.MethodGet && r.Method != http.MethodHead {
		return false
	}
	noneMatch := r.Header.Get("If-None-Match")
	modifiedSince := r.Header.Get("If-Modified-Since")
	if noneMatch == "" && modifiedSince == "" {
		return false
	}
	for _, part := range strings.Split(r.Header.Get("Cache-Control"), ",") {
		if strings.TrimSpace(part) == "no-cache" {
			return false
		}
	}
	if noneMatch != "" && noneMatch != "*" {
		if etag == "" {
			return false
		}
		matched := false
		for _, candidate := range strings.Split(noneMatch, ",") {
			if strings.TrimPrefix(strings.TrimSpace(candidate), "W/") == strings.TrimPrefix(etag, "W/") {
				matched = true
				break
			}
		}
		if !matched {
			return false
		}
	}
	if modifiedSince != "" {
		if lastModified.IsZero() {
			return false
		}
		since, err := http.ParseTime(modifiedSince)
		if err != nil || lastModified.Truncate(time.Second).After(since) {
			return false
		}
	}
	return true
}

// WriteJSON answers with v as JSON and the given status.
//
// The answer carries a weak ETag, and a GET or HEAD whose If-None-Match
// names it gets 304 without a body. An answer of at least
// CompressMinBytes goes out gzip-compressed when the request's
// Accept-Encoding offers gzip; such an answer says Vary: Accept-Encoding.
// Its ETag is the one of the plain body, so a client that asks again with
// it gets 304 whichever encoding it takes.
func WriteJSON(w http.ResponseWriter, r *http.Request, status int, v any) {
	body, err := Marshal(v)
	if err != nil {
		http.Error(w, `{"success":false,"error":"Internal Server Error"}`, http.StatusInternalServerError)
		return
	}
	WriteJSONBytes(w, r, status, body)
}

// WriteJSONBytes is WriteJSON for a body that is already JSON.
func WriteJSONBytes(w http.ResponseWriter, r *http.Request, status int, body []byte) {
	h := w.Header()
	if h.Get("Content-Type") == "" {
		h.Set("Content-Type", "application/json; charset=utf-8")
	}
	compress := false
	if len(body) >= CompressMinBytes && h.Get("Content-Encoding") == "" {
		AddVary(h, "Accept-Encoding")
		compress = AcceptsGzip(strings.Join(r.Header.Values("Accept-Encoding"), ", "))
	}
	if h.Get("ETag") == "" {
		h.Set("ETag", ETag(body))
	}
	if status >= 200 && status < 300 && Fresh(r, h.Get("ETag"), time.Time{}) {
		h.Del("Content-Type")
		w.WriteHeader(http.StatusNotModified)
		return
	}
	if status == http.StatusNoContent || status == http.StatusNotModified {
		h.Del("Content-Type")
		w.WriteHeader(status)
		return
	}
	if !compress {
		h.Set("Content-Length", strconv.Itoa(len(body)))
		w.WriteHeader(status)
		if r.Method != http.MethodHead {
			_, _ = w.Write(body)
		}
		return
	}
	h.Set("Content-Encoding", "gzip")
	h.Del("Content-Length")
	w.WriteHeader(status)
	if r.Method == http.MethodHead {
		return
	}
	zw, _ := gzip.NewWriterLevel(w, 6)
	_, _ = zw.Write(body)
	_ = zw.Close()
}

// AcceptsGzip reports whether an Accept-Encoding header allows gzip: it
// names gzip (or "*") with a quality above zero.
func AcceptsGzip(header string) bool {
	accepted, wildcard := false, false
	gzipNamed := false
	for _, part := range strings.Split(header, ",") {
		name, params, _ := strings.Cut(strings.TrimSpace(part), ";")
		name = strings.ToLower(strings.TrimSpace(name))
		if name != "gzip" && name != "*" {
			continue
		}
		q := 1.0
		for _, p := range strings.Split(params, ";") {
			if v, ok := strings.CutPrefix(strings.TrimSpace(p), "q="); ok {
				if f, err := strconv.ParseFloat(v, 64); err == nil {
					q = f
				} else {
					q = 0
				}
			}
		}
		if name == "gzip" {
			gzipNamed, accepted = true, q > 0
		} else {
			wildcard = q > 0
		}
	}
	if gzipNamed {
		return accepted
	}
	return wildcard
}

// AddVary adds a field to the Vary header unless it is there already: the
// fields end up in one header, and "*" stays "*".
func AddVary(h http.Header, field string) {
	current := strings.Join(h.Values("Vary"), ", ")
	if current == "" {
		h.Set("Vary", field)
		return
	}
	for _, name := range strings.Split(current, ",") {
		name = strings.TrimSpace(name)
		if name == "*" {
			h.Set("Vary", "*")
			return
		}
		if strings.EqualFold(name, field) {
			h.Set("Vary", current)
			return
		}
	}
	h.Set("Vary", current+", "+field)
}
