package callflows

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"io"
	"net/http"
	"strconv"
	"strings"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/ssrfguard"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// Settings are the server's rules for the HTTP requests of every flow.
// Only system roles change them: they decide what the server may reach.
type Settings struct {
	// AllowedNetworks are private networks requests may reach besides the
	// public internet (addresses or CIDR networks). Loopback, link-local
	// and cloud metadata stay closed unless listed; metadata always.
	AllowedNetworks []string `json:"allowed_networks"`
	// AllowHTTP allows plain http:// besides https://.
	AllowHTTP bool `json:"allow_http"`
}

// The keys of the settings in server_config.
const (
	KeyAllowedNetworks = "callflow.allowed_networks"
	KeyAllowHTTP       = "callflow.allow_http"
)

// LoadSettings reads the settings.
func LoadSettings(ctx context.Context, q store.Querier) (Settings, error) {
	s := Settings{AllowedNetworks: []string{}}
	var raw string
	err := q.QueryRow(ctx, `SELECT value FROM server_config WHERE key = ?`, KeyAllowedNetworks).Scan(&raw)
	if err == nil && raw != "" {
		_ = json.Unmarshal([]byte(raw), &s.AllowedNetworks)
	}
	if err := q.QueryRow(ctx, `SELECT value FROM server_config WHERE key = ?`, KeyAllowHTTP).Scan(&raw); err == nil {
		s.AllowHTTP = raw == "true"
	}
	if s.AllowedNetworks == nil {
		s.AllowedNetworks = []string{}
	}
	return s, nil
}

// SaveSettings writes checked settings.
func SaveSettings(ctx context.Context, q store.Querier, s Settings, now time.Time) error {
	nets, err := json.Marshal(s.AllowedNetworks)
	if err != nil {
		return err
	}
	for _, kv := range [][2]string{{KeyAllowedNetworks, string(nets)}, {KeyAllowHTTP, strconv.FormatBool(s.AllowHTTP)}} {
		if _, err := q.Exec(ctx, `INSERT INTO server_config (key, value, updated_at) VALUES (?, ?, ?)
			ON CONFLICT (key) DO UPDATE SET value = excluded.value, updated_at = excluded.updated_at`,
			kv[0], kv[1], store.TimeValue(now)); err != nil {
			return err
		}
	}
	return nil
}

// CheckSettings checks settings before they are saved.
func CheckSettings(s Settings) (Settings, error) {
	if len(s.AllowedNetworks) > 50 {
		return s, ErrSettingsInvalid
	}
	nets, err := ssrfguard.ParseNetworks(s.AllowedNetworks)
	if err != nil {
		return s, ErrSettingsInvalid
	}
	s.AllowedNetworks = ssrfguard.FormatNetworks(nets)
	return s, nil
}

// ErrBlocked is a request to an address the settings do not allow.
var ErrBlocked = errors.New("the address is not allowed")

// ErrSecretHostRefused is a request with a secret to, or redirected to,
// a host the secret is not bound to.
var ErrSecretHostRefused = errors.New("a secret may not go to this host")

// HTTPRequester sends requests through the SSRF guard (package
// ssrfguard): only http(s), no proxy, private and local addresses only
// when the settings allow their network, the address checked again at
// every connect so a name that resolves elsewhere later cannot get past.
// The answer is read up to the request's limit.
type HTTPRequester struct {
	Settings func(ctx context.Context) (Settings, error)
}

// UserAgent is what the server says it is in a flow's requests.
const UserAgent = "NeoPBX call flow"

// Do sends one request.
func (h HTTPRequester) Do(ctx context.Context, req Request) Response {
	set, err := h.Settings(ctx)
	if err != nil {
		return Response{Err: err}
	}
	u, err := ssrfguard.CheckURL(req.URL, set.AllowHTTP)
	if err != nil {
		return Response{Err: ErrBlocked}
	}
	nets, err := ssrfguard.ParseNetworks(set.AllowedNetworks)
	if err != nil {
		return Response{Err: err}
	}
	client := ssrfguard.Policy{Allowed: nets}.HTTPClient(req.Timeout)
	defer client.CloseIdleConnections()
	if req.Host != "" {
		// A secret bound to one host never follows a redirect elsewhere,
		// and never goes to another host in the first place (#587).
		if HostOf(u.String()) != req.Host {
			return Response{Err: ErrSecretHostRefused}
		}
		check := client.CheckRedirect
		client.CheckRedirect = func(next *http.Request, via []*http.Request) error {
			if HostOf(next.URL.String()) != req.Host {
				return ErrSecretHostRefused
			}
			return check(next, via)
		}
	}
	r, err := http.NewRequestWithContext(ctx, req.Method, u.String(), bytes.NewReader(req.Body))
	if err != nil {
		return Response{Err: err}
	}
	for k, v := range req.Header {
		r.Header[k] = v
	}
	r.Header.Set("User-Agent", UserAgent)
	resp, err := client.Do(r)
	if err != nil {
		if errors.Is(err, ssrfguard.ErrBlocked) {
			return Response{Err: ErrBlocked}
		}
		if errors.Is(err, ErrSecretHostRefused) {
			return Response{Err: ErrSecretHostRefused}
		}
		return Response{Err: errors.New(strings.TrimPrefix(cleanErr(err), "ssrfguard: "))}
	}
	defer resp.Body.Close()
	limit := req.MaxBytes
	if limit <= 0 {
		limit = 65536
	}
	body, err := io.ReadAll(io.LimitReader(resp.Body, int64(limit)+1))
	if err != nil {
		return Response{Err: err}
	}
	out := Response{Status: resp.StatusCode, Body: body}
	if len(body) > limit {
		out.Body, out.Truncated = body[:limit], true
	}
	return out
}

// cleanErr drops the URL from an error of net/http, which quotes it; the
// URL may hold a secret.
func cleanErr(err error) string {
	var ue interface{ Unwrap() error }
	if errors.As(err, &ue) {
		if inner := ue.Unwrap(); inner != nil {
			return inner.Error()
		}
	}
	return err.Error()
}
