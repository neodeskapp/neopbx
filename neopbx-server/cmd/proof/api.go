package main

import (
	"bytes"
	"context"
	"crypto/sha256"
	"crypto/tls"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"io"
	"mime/multipart"
	"net/http"
	"net/http/cookiejar"
	"strings"
	"time"
)

type obj = map[string]any

// api is the console's API as the signed-in owner. It goes over HTTPS with
// the server's own certificate, which every install here serves.
type api struct {
	base, password string
	bearer         string // an API token instead of a session
	client         *http.Client
}

func newAPI(base, password string) *api {
	a := &api{base: base, password: password}
	a.reset()
	return a
}

func (a *api) reset() {
	jar, _ := cookiejar.New(nil)
	a.client = &http.Client{Jar: jar, Timeout: 60 * time.Second, Transport: &http.Transport{
		DisableKeepAlives: true,
		TLSClientConfig:   &tls.Config{InsecureSkipVerify: true}, //nolint:gosec // the throwaway server's own certificate
	}}
}

// raw sends one request and returns the status and the body.
func (a *api) raw(ctx context.Context, method, path, contentType string, body []byte) (int, []byte, error) {
	csrf := ""
	if method != http.MethodGet && a.bearer == "" {
		_, state, err := a.raw(ctx, http.MethodGet, "/api/auth/state", "", nil)
		if err != nil {
			return 0, nil, err
		}
		var s struct {
			Data struct {
				CSRF string `json:"csrf_token"`
			} `json:"data"`
		}
		_ = json.Unmarshal(state, &s)
		csrf = s.Data.CSRF
	}
	req, err := http.NewRequestWithContext(ctx, method, a.base+path, bytes.NewReader(body))
	if err != nil {
		return 0, nil, err
	}
	if contentType != "" {
		req.Header.Set("Content-Type", contentType)
	}
	if a.bearer != "" {
		req.Header.Set("Authorization", "Bearer "+a.bearer)
	}
	if csrf != "" {
		req.Header.Set("X-CSRF-Token", csrf)
	}
	res, err := a.client.Do(req)
	if err != nil {
		return 0, nil, err
	}
	defer res.Body.Close()
	data, err := io.ReadAll(io.LimitReader(res.Body, 256<<20))
	return res.StatusCode, data, err
}

// try sends JSON and returns the answer's data.
func (a *api) try(ctx context.Context, method, path string, in any) (any, error) {
	var body []byte
	ct := ""
	if in != nil {
		body, _ = json.Marshal(in)
		ct = "application/json"
	}
	code, data, err := a.raw(ctx, method, path, ct, body)
	return answer(method, path, code, data, err)
}

func answer(method, path string, code int, data []byte, err error) (any, error) {
	if err != nil {
		return nil, err
	}
	if code/100 != 2 {
		// The request is left out: it may hold a password
		return nil, fmt.Errorf("%s %s answered %d: %.600s", method, path, code, data)
	}
	var out struct {
		Data any `json:"data"`
	}
	if len(data) > 0 {
		if err := json.Unmarshal(data, &out); err != nil {
			return nil, fmt.Errorf("%s %s: %w", method, path, err)
		}
	}
	return out.Data, nil
}

func (a *api) do(ctx context.Context, method, path string, in any) obj {
	out, err := a.try(ctx, method, path, in)
	must(err)
	m, _ := out.(obj)
	return m
}

func (a *api) get(ctx context.Context, path string) obj { return a.do(ctx, "GET", path, nil) }

func (a *api) items(ctx context.Context, path string) []obj {
	list, _ := a.get(ctx, path)["items"].([]any)
	var out []obj
	for _, x := range list {
		if m, ok := x.(obj); ok {
			out = append(out, m)
		}
	}
	return out
}

func (a *api) form(ctx context.Context, method, path string, fields map[string]string, name string, file []byte) obj {
	var b bytes.Buffer
	w := multipart.NewWriter(&b)
	for k, v := range fields {
		_ = w.WriteField(k, v)
	}
	f, _ := w.CreateFormFile("file", name)
	_, _ = f.Write(file)
	_ = w.Close()
	code, data, err := a.raw(ctx, method, path, w.FormDataContentType(), b.Bytes())
	out, err := answer(method, path, code, data, err)
	must(err)
	m, _ := out.(obj)
	return m
}

func (a *api) file(ctx context.Context, path string) []byte {
	code, data, err := a.raw(ctx, "GET", path, "", nil)
	must(err)
	if code != 200 || len(data) == 0 {
		fail("GET %s answered %d with %d bytes", path, code, len(data))
	}
	return data
}

// signIn starts a new session and proves the password again, so that the
// routes with a step-up go through.
func (a *api) signIn(ctx context.Context) {
	a.reset()
	a.do(ctx, "POST", "/api/auth/login", obj{"username": "owner", "password": a.password})
	a.stepUp(ctx)
}

func (a *api) stepUp(ctx context.Context) {
	a.do(ctx, "POST", "/api/auth/step-up", obj{"password": a.password})
}

func (a *api) health(ctx context.Context) obj {
	c, cancel := context.WithTimeout(ctx, 5*time.Second)
	defer cancel()
	out, err := a.try(c, "GET", "/api/health", nil)
	if err != nil {
		return nil
	}
	m, _ := out.(obj)
	return m
}

func str(m obj, path ...string) string {
	var v any = m
	for _, p := range path {
		x, ok := v.(obj)
		if !ok {
			return ""
		}
		v = x[p]
	}
	switch t := v.(type) {
	case nil:
		return ""
	case string:
		return t
	case float64:
		return fmt.Sprintf("%v", t)
	}
	return fmt.Sprint(v)
}

func num(m obj, path ...string) float64 {
	var v any = m
	for _, p := range path {
		x, ok := v.(obj)
		if !ok {
			return 0
		}
		v = x[p]
	}
	f, _ := v.(float64)
	return f
}

func sum(b []byte) string {
	h := sha256.Sum256(b)
	return hex.EncodeToString(h[:])[:16]
}

func national(e164 string) string { return "0" + strings.TrimPrefix(e164, "+49") }
