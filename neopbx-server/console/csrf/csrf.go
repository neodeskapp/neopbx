// Package csrf protects the browser's writes against cross-site request
// forgery with a double-submit token.
//
// The server makes a token of 32 random bytes and its HMAC-SHA256 under
// the server's secret over the token and the request's binding (a value
// only the signed-in session has, "" without one), and sets both in one
// cookie:
//
//	neopbx_csrf=<token hex>.<mac hex>      Path=/, HttpOnly, SameSite=Lax
//
// Secure when the request came over HTTPS. The page cannot read the cookie;
// it gets the token from the API (Token, in the answer of a GET) and sends
// it back in the X-CSRF-Token header with every write. A write passes when
// the header holds the cookie's token and the cookie's MAC fits it and the
// request's binding. A token made for one session therefore fails in
// another and after sign-in or sign-out: a page that can plant cookies
// for the server's host cannot plant a pair that works for someone's
// session. A GET after the binding changed gets a new token.
//
// A request that no cookie authenticates (CookieAuth) and that carries a
// bearer token passes the gate unchecked: scripts and apps with an API
// token send no cookies, and a page of another site cannot send the
// Authorization header without the server's CORS answer allowing it.
package csrf

import (
	"context"
	"crypto/hmac"
	"crypto/rand"
	"crypto/sha256"
	"crypto/subtle"
	"encoding/hex"
	"errors"
	"net/http"
	"strings"
)

// CookieName is the cookie that holds the token and its MAC.
const CookieName = "neopbx_csrf"

// HeaderName is the header a write sends the token in.
const HeaderName = "X-CSRF-Token"

// ErrInvalidToken is what Check returns for a write without a good token.
var ErrInvalidToken = errors.New("invalid csrf token")

// Options configure a Protector.
type Options struct {
	// Secret is the server's secret (config.LoadSecret).
	Secret string
	// Secure reports whether a request came over HTTPS, counting a trusted
	// proxy; the cookie is then Secure. nil: the connection's TLS.
	Secure func(r *http.Request) bool
	// CookieAuth reports whether a cookie authenticates the request (a
	// session). Such a request is checked whatever else it carries. nil:
	// no cookie authenticates anything, which is the case until sign-in
	// exists.
	CookieAuth func(r *http.Request) bool
	// OnError answers a refused request. nil answers 403 with the answer
	// envelope and the code csrf_invalid.
	OnError func(w http.ResponseWriter, r *http.Request)
	// Binding is the value a request's token is bound to: one only its
	// session has. nil binds every token to "".
	Binding func(r *http.Request) string
}

// Protector hands out and checks tokens.
type Protector struct {
	secret     []byte
	secure     func(r *http.Request) bool
	cookieAuth func(r *http.Request) bool
	onError    func(w http.ResponseWriter, r *http.Request)
	binding    func(r *http.Request) string
}

// New returns a Protector.
func New(opts Options) (*Protector, error) {
	if len(opts.Secret) < 16 {
		return nil, errors.New("csrf: the secret is shorter than 16 characters")
	}
	p := &Protector{secret: []byte(opts.Secret), secure: opts.Secure, cookieAuth: opts.CookieAuth, onError: opts.OnError, binding: opts.Binding}
	if p.binding == nil {
		p.binding = func(*http.Request) string { return "" }
	}
	if p.secure == nil {
		p.secure = func(r *http.Request) bool { return r.TLS != nil }
	}
	if p.cookieAuth == nil {
		p.cookieAuth = func(*http.Request) bool { return false }
	}
	if p.onError == nil {
		p.onError = func(w http.ResponseWriter, _ *http.Request) {
			w.Header().Set("Content-Type", "application/json; charset=utf-8")
			w.WriteHeader(http.StatusForbidden)
			_, _ = w.Write([]byte(`{"success":false,"error":"The security token is missing or expired. Reload the page and try again.","code":"csrf_invalid"}`))
		}
	}
	return p, nil
}

type contextKey struct{}

// Token is the token for the page to send back with its writes. It is set
// behind Provider on GET, HEAD and OPTIONS requests and "" otherwise.
func Token(r *http.Request) string {
	token, _ := r.Context().Value(contextKey{}).(string)
	return token
}

func safeMethod(method string) bool {
	return method == http.MethodGet || method == http.MethodHead || method == http.MethodOptions
}

// Provider gives GET, HEAD and OPTIONS requests a token: the one in the
// cookie when it is good, else a new one, whose cookie it sets. Other
// methods, and requests that a bearer token signs without a cookie
// session, pass untouched.
func (p *Protector) Provider(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if !safeMethod(r.Method) || (bearer(r) && !p.cookieAuth(r)) {
			// A script with a bearer token needs no token and gets no cookie
			next.ServeHTTP(w, r)
			return
		}
		token, ok := p.cookieToken(r)
		if !ok {
			raw := make([]byte, 32)
			if _, err := rand.Read(raw); err != nil {
				next.ServeHTTP(w, r)
				return
			}
			token = hex.EncodeToString(raw)
			http.SetCookie(w, &http.Cookie{
				Name: CookieName, Value: token + "." + p.mac(p.binding(r), token), Path: "/",
				HttpOnly: true, Secure: p.secure(r), SameSite: http.SameSiteLaxMode,
			})
		}
		next.ServeHTTP(w, r.WithContext(context.WithValue(r.Context(), contextKey{}, token)))
	})
}

// Gate refuses writes without a good token through OnError (see the
// package comment for who passes unchecked).
func (p *Protector) Gate(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if !safeMethod(r.Method) && bearer(r) && !p.cookieAuth(r) {
			next.ServeHTTP(w, r)
			return
		}
		if err := p.Check(r); err != nil {
			p.onError(w, r)
			return
		}
		next.ServeHTTP(w, r)
	})
}

// Check reports whether a request may go on: GET, HEAD and OPTIONS always,
// any other method only with the cookie's token in the header.
func (p *Protector) Check(r *http.Request) error {
	if safeMethod(r.Method) {
		return nil
	}
	token, ok := p.cookieToken(r)
	if !ok {
		return ErrInvalidToken
	}
	sent := strings.TrimSpace(r.Header.Get(HeaderName))
	if subtle.ConstantTimeCompare([]byte(token), []byte(sent)) != 1 {
		return ErrInvalidToken
	}
	return nil
}

// DoubleSubmitted reports whether the header matches the cookie's token,
// apart from the session binding. A same-origin write whose session just
// ended passes this check while a request without the token does not.
func (p *Protector) DoubleSubmitted(r *http.Request) bool {
	c, err := r.Cookie(CookieName)
	if err != nil {
		return false
	}
	token, mac, ok := strings.Cut(c.Value, ".")
	if !ok || len(token) != 64 || len(mac) != 64 {
		return false
	}
	sent := strings.TrimSpace(r.Header.Get(HeaderName))
	return subtle.ConstantTimeCompare([]byte(token), []byte(sent)) == 1
}

// cookieToken is the token of the request's cookie when its MAC fits the
// token and the request's binding.
func (p *Protector) cookieToken(r *http.Request) (string, bool) {
	c, err := r.Cookie(CookieName)
	if err != nil {
		return "", false
	}
	token, mac, ok := strings.Cut(c.Value, ".")
	if !ok || len(token) != 64 || !hmac.Equal([]byte(mac), []byte(p.mac(p.binding(r), token))) {
		return "", false
	}
	return token, true
}

func (p *Protector) mac(binding, token string) string {
	m := hmac.New(sha256.New, p.secret)
	m.Write([]byte(binding))
	m.Write([]byte{0})
	m.Write([]byte(token))
	return hex.EncodeToString(m.Sum(nil))
}

// bearer reports an Authorization header with a bearer token.
func bearer(r *http.Request) bool {
	scheme, token, ok := strings.Cut(r.Header.Get("Authorization"), " ")
	return ok && strings.EqualFold(scheme, "bearer") && strings.TrimSpace(token) != ""
}
