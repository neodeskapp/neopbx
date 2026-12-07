package appsignin

import (
	"crypto/sha256"
	"crypto/subtle"
	"encoding/base64"
	"encoding/json"
	"net/http"
	"net/url"
	"regexp"
	"slices"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/appsession"
	"github.com/neodeskapp/neopbx/neopbx-server/console/auditlog"
	"github.com/neodeskapp/neopbx/neopbx-server/console/identity"
	"github.com/neodeskapp/neopbx/neopbx-server/console/kit"
	identityroutes "github.com/neodeskapp/neopbx/neopbx-server/console/routes/identity"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/routeutil"
)

const (
	browserGrant = "provider_browser"
	codeGrant    = "provider_code"
	browserPath  = "/api/app/sign-in/provider/browser"
)

var pkceText = regexp.MustCompile(`^[A-Za-z0-9._~-]+$`)

type providerFlow struct {
	ProviderID int64              `json:"provider_id"`
	ReturnURL  string             `json:"return_url"`
	State      string             `json:"state"`
	Challenge  string             `json:"code_challenge"`
	Thumbprint string             `json:"thumbprint"`
	Origin     string             `json:"origin"`
	Install    appsession.Install `json:"install"`
}

func (h *handlers) providerStart(w http.ResponseWriter, r *http.Request) {
	var in struct {
		ProviderID string             `json:"provider_id"`
		ReturnURL  string             `json:"return_url"`
		State      string             `json:"state"`
		Challenge  string             `json:"code_challenge"`
		Install    appsession.Install `json:"install"`
	}
	if !kit.Bind(w, r, &in) {
		return
	}
	s, err := h.settings(r.Context())
	if err != nil {
		routeutil.Internal(w, r, "app settings", err)
		return
	}
	if !validReturn(in.ReturnURL) || !slices.Contains(s.ReturnURLs, in.ReturnURL) {
		fail(w, r, http.StatusBadRequest, "app_return_invalid")
		return
	}
	install, ok := in.Install.Clean()
	if !ok {
		fail(w, r, http.StatusBadRequest, "app_install_invalid")
		return
	}
	id, ok := routeutil.ParseID(in.ProviderID)
	challenge, err := base64.RawURLEncoding.Strict().DecodeString(in.Challenge)
	if !ok || err != nil || len(challenge) != sha256.Size || len(in.State) < 16 || len(in.State) > 128 ||
		!pkceText.MatchString(in.State) {
		fail(w, r, http.StatusBadRequest, "app_provider_invalid")
		return
	}
	key, ok := h.proof(w, r)
	if !ok {
		return
	}
	ctx := r.Context()
	p, found, err := identity.GetProvider(ctx, h.d.Store, id)
	if err != nil {
		routeutil.Internal(w, r, "app provider", err)
		return
	}
	if !found || !p.Enabled {
		fail(w, r, http.StatusBadRequest, "provider_unavailable")
		return
	}
	origin, _ := appsession.SecureOrigin(routeutil.BaseURL(r, ""))
	data, _ := json.Marshal(providerFlow{ProviderID: id, ReturnURL: in.ReturnURL, State: in.State,
		Challenge: in.Challenge, Thumbprint: key, Origin: origin, Install: install})
	ticket, err := h.s.Issue(ctx, appsession.Grant{Purpose: browserGrant, Data: data, ExpiresAt: h.a.Now().Add(identity.SignInLifetime)},
		auditlog.Actor{})
	if err != nil {
		routeutil.Internal(w, r, "app provider start", err)
		return
	}
	kit.OK(w, r, struct {
		BrowserURL string `json:"browser_url"`
	}{origin + browserPath + "?ticket=" + ticket})
}

func (h *handlers) providerBrowser(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Referrer-Policy", "no-referrer")
	if r.Method != http.MethodGet {
		w.WriteHeader(http.StatusMethodNotAllowed)
		return
	}
	ctx := r.Context()
	g, err := h.s.Take(ctx, r.URL.Query().Get("ticket"), browserGrant)
	var f providerFlow
	origin, secure := appsession.SecureOrigin(routeutil.BaseURL(r, ""))
	if err != nil || json.Unmarshal(g.Data, &f) != nil || !secure || f.Origin != origin {
		h.providerFailed(w, r)
		return
	}
	target, state, err := h.id.Start(ctx, identity.StartRequest{ProviderID: f.ProviderID,
		Purpose: identity.PurposeAppSignIn, ReturnTo: string(g.Data), RedirectURL: identityroutes.RedirectURL(r)})
	if err != nil {
		h.providerFailed(w, r)
		return
	}
	identityroutes.SetSignInCookie(w, r, state)
	appRedirect(w, target)
}

func appRedirect(w http.ResponseWriter, target string) {
	w.Header().Set("Location", target)
	w.WriteHeader(http.StatusFound)
}

func (h *handlers) providerFailed(w http.ResponseWriter, r *http.Request) {
	_ = auditlog.Write(r.Context(), h.d.Store, auditlog.Actor{Via: auditlog.ViaApp, IP: kit.ClientIP(r)}, auditlog.Entry{
		Action: "app_session.sign_in_failed", TargetType: "account", Details: map[string]any{"method": "provider"}})
	appRedirect(w, "/login?error=provider_refused")
}

func (h *handlers) providerComplete(w http.ResponseWriter, r *http.Request, f identity.Finished, signInErr error) {
	w.Header().Set("Referrer-Policy", "no-referrer")
	ctx := r.Context()
	var flow providerFlow
	origin, secure := appsession.SecureOrigin(routeutil.BaseURL(r, ""))
	s, err := h.settings(ctx)
	if signInErr != nil || err != nil || json.Unmarshal([]byte(f.ReturnTo), &flow) != nil || !secure || flow.Origin != origin ||
		!validReturn(flow.ReturnURL) || !slices.Contains(s.ReturnURLs, flow.ReturnURL) {
		h.providerFailed(w, r)
		return
	}
	code, err := h.s.Issue(ctx, appsession.Grant{AccountID: f.Account.ID, AuthVersion: f.Account.AppAuthVersion,
		Purpose: codeGrant, Data: []byte(f.ReturnTo), ExpiresAt: h.a.Now().Add(time.Minute)}, auditlog.Actor{})
	if err != nil {
		h.providerFailed(w, r)
		return
	}
	params := url.Values{"code": {code}, "state": {flow.State}}
	appRedirect(w, flow.ReturnURL+"#"+params.Encode())
}

func constantTime(a, b string) bool { return subtle.ConstantTimeCompare([]byte(a), []byte(b)) == 1 }

func (h *handlers) providerExchange(w http.ResponseWriter, r *http.Request) {
	var in struct {
		Code      string `json:"code"`
		Verifier  string `json:"code_verifier"`
		State     string `json:"state"`
		ReturnURL string `json:"return_url"`
	}
	if !kit.Bind(w, r, &in) {
		return
	}
	if len(in.Verifier) < 43 || len(in.Verifier) > 128 || !pkceText.MatchString(in.Verifier) {
		h.signInFailure(w, r, appsession.ErrInvalid, "provider")
		return
	}
	key, ok := h.proof(w, r)
	if !ok {
		return
	}
	ctx := r.Context()
	origin, _ := appsession.SecureOrigin(routeutil.BaseURL(r, ""))
	s, err := h.settings(ctx)
	if err != nil {
		routeutil.Internal(w, r, "app settings", err)
		return
	}
	if !slices.Contains(s.ReturnURLs, in.ReturnURL) {
		fail(w, r, http.StatusBadRequest, "app_return_invalid")
		return
	}
	hash := sha256.Sum256([]byte(in.Verifier))
	challenge := base64.RawURLEncoding.EncodeToString(hash[:])
	pair, err := h.s.Redeem(ctx, in.Code, codeGrant, appsession.SignIn{Thumbprint: key, Method: "provider", IP: kit.ClientIP(r)},
		func(g appsession.Grant, signIn *appsession.SignIn) error {
			var flow providerFlow
			if err := json.Unmarshal(g.Data, &flow); err != nil {
				return err
			}
			if !constantTime(flow.Thumbprint, key) || !constantTime(flow.Challenge, challenge) ||
				!constantTime(flow.State, in.State) || flow.ReturnURL != in.ReturnURL || flow.Origin != origin {
				return appsession.ErrInvalid
			}
			signIn.Install = flow.Install
			return nil
		})
	h.answerPair(w, r, pair, err, "provider")
}
