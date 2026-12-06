package realnet

import (
	"bytes"
	"context"
	"crypto/tls"
	"crypto/x509"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"os"
	"strings"
	"time"
)

// APIError is a refusal of the server.
type APIError struct {
	Status int
	Code   string
	Text   string
}

func (e *APIError) Error() string {
	if e.Code != "" {
		return fmt.Sprintf("HTTP %d, %s: %s", e.Status, e.Code, e.Text)
	}
	return fmt.Sprintf("HTTP %d", e.Status)
}

// api is a small client of NeoPBX's API with one token. It never prints a
// request or an answer.
type api struct {
	base  string
	token string
	http  *http.Client
}

func newAPI(s *Settings, token string) (*api, error) {
	transport := http.DefaultTransport.(*http.Transport).Clone()
	transport.Proxy = nil
	if s.CACert != "" {
		pem, err := os.ReadFile(s.CACert)
		if err != nil {
			return nil, err
		}
		pool := x509.NewCertPool()
		if !pool.AppendCertsFromPEM(pem) {
			return nil, fmt.Errorf("%s holds no certificate", s.CACert)
		}
		transport.TLSClientConfig = &tls.Config{RootCAs: pool, MinVersion: tls.VersionTLS12}
	}
	return &api{
		base:  strings.TrimRight(s.URL, "/"),
		token: token,
		http: &http.Client{Timeout: 60 * time.Second, Transport: transport,
			// The token goes to the address of the settings and nowhere else
			CheckRedirect: func(*http.Request, []*http.Request) error { return http.ErrUseLastResponse }},
	}, nil
}

// do sends a request and reads the envelope's data into out (nil skips
// it).
func (a *api) do(ctx context.Context, method, path string, body, out any) error {
	var rd io.Reader
	if body != nil {
		raw, err := json.Marshal(body)
		if err != nil {
			return err
		}
		rd = bytes.NewReader(raw)
	}
	req, err := http.NewRequestWithContext(ctx, method, a.base+path, rd)
	if err != nil {
		return err
	}
	req.Header.Set("Authorization", "Bearer "+a.token)
	req.Header.Set("Accept", "application/json")
	req.Header.Set("User-Agent", "neopbx-realnet")
	if body != nil {
		req.Header.Set("Content-Type", "application/json")
	}
	resp, err := a.http.Do(req)
	if err != nil {
		// The error names the address, which is the settings' own
		return fmt.Errorf("%s %s: %w", method, path, err)
	}
	defer resp.Body.Close()
	raw, err := io.ReadAll(io.LimitReader(resp.Body, 4<<20))
	if err != nil {
		return err
	}
	var env struct {
		Success bool            `json:"success"`
		Data    json.RawMessage `json:"data"`
		Error   string          `json:"error"`
		Code    string          `json:"code"`
	}
	if err := json.Unmarshal(raw, &env); err != nil {
		return &APIError{Status: resp.StatusCode, Text: "no JSON answer"}
	}
	if resp.StatusCode >= 300 || !env.Success {
		return &APIError{Status: resp.StatusCode, Code: env.Code, Text: env.Error}
	}
	if out != nil && len(env.Data) > 0 {
		return json.Unmarshal(env.Data, out)
	}
	return nil
}

func (a *api) get(ctx context.Context, path string, out any) error {
	return a.do(ctx, http.MethodGet, path, nil, out)
}

func (a *api) post(ctx context.Context, path string, body, out any) error {
	return a.do(ctx, http.MethodPost, path, body, out)
}

func (a *api) patch(ctx context.Context, path string, body, out any) error {
	return a.do(ctx, http.MethodPatch, path, body, out)
}

func (a *api) delete(ctx context.Context, path string) error {
	return a.do(ctx, http.MethodDelete, path, nil, nil)
}

// notFound reports whether err is a 404 of the server.
func notFound(err error) bool {
	var ae *APIError
	return errors.As(err, &ae) && ae.Status == http.StatusNotFound
}

// The answers a run reads.

type tokenInfo struct {
	APIToken struct {
		ID        string  `json:"id"`
		ExpiresAt *string `json:"expires_at"`
	} `json:"api_token"`
	Permissions []string `json:"permissions"`
}

type destination struct {
	Kind string `json:"kind"`
	ID   string `json:"id"`
}

type genericSettings map[string]any

type trunk struct {
	ID                 string          `json:"id"`
	Name               string          `json:"name"`
	TemplateID         string          `json:"template_id"`
	Variant            string          `json:"variant"`
	Transport          string          `json:"transport"`
	Enabled            bool            `json:"enabled"`
	Inbound            bool            `json:"inbound"`
	Outbound           bool            `json:"outbound"`
	MainNumber         string          `json:"main_number"`
	Inputs             map[string]any  `json:"inputs"`
	Settings           genericSettings `json:"settings"`
	DefaultDestination *destination    `json:"default_destination"`
}

func (s genericSettings) text(key string) string {
	v, _ := s[key].(string)
	return v
}

type trunkStatus struct {
	Asterisk     string `json:"asterisk"`
	Registered   *bool  `json:"registered"`
	Registration string `json:"registration"`
	Reachable    *bool  `json:"reachable"`
	LastError    string `json:"last_error"`
}

type did struct {
	ID          string       `json:"id"`
	Number      string       `json:"number"`
	TrunkID     string       `json:"trunk_id"`
	Destination *destination `json:"destination"`
}

type page[T any] struct {
	Items []T `json:"items"`
	Total int `json:"total"`
}

type extension struct {
	ID     string `json:"id"`
	Number string `json:"number"`
}

type device struct {
	ID          string `json:"id"`
	SIPUsername string `json:"sip_username"`
	SIPPassword string `json:"sip_password"`
}

type dryRunTrunk struct {
	TrunkID      string `json:"trunk_id"`
	Number       string `json:"number"`
	CallerIDE164 string `json:"caller_id_e164"`
	Skipped      string `json:"skipped"`
}

type dryRun struct {
	Kind      string        `json:"kind"`
	Number    string        `json:"number"`
	Emergency bool          `json:"emergency"`
	RuleID    string        `json:"rule_id"`
	Trunks    []dryRunTrunk `json:"trunks"`
}

// firstTrunk is the first trunk the call would be tried on, nil for none.
func (d dryRun) firstTrunk() *dryRunTrunk {
	for i := range d.Trunks {
		if d.Trunks[i].Skipped == "" {
			return &d.Trunks[i]
		}
	}
	return nil
}

type callRecord struct {
	ID                  string  `json:"id"`
	Direction           string  `json:"direction"`
	FromExtensionID     string  `json:"from_extension_id"`
	AnsweredExtensionID string  `json:"answered_extension_id"`
	TrunkID             string  `json:"trunk_id"`
	DID                 string  `json:"did"`
	CallerIDReceived    string  `json:"caller_id_received"`
	CallerIDPresented   string  `json:"caller_id_presented"`
	FromNumber          string  `json:"from_number"`
	AnsweredAt          *string `json:"answered_at"`
	EndedAt             *string `json:"ended_at"`
	Outcome             string  `json:"outcome"`
}

func query(kv ...string) string {
	v := url.Values{}
	for i := 0; i+1 < len(kv); i += 2 {
		v.Set(kv[i], kv[i+1])
	}
	return "?" + v.Encode()
}
