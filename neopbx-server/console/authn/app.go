package authn

import (
	"net/http"

	"github.com/neodeskapp/neopbx/neopbx-server/console/allowfrom"
	"github.com/neodeskapp/neopbx/neopbx-server/console/appsession"
)

func (s *Service) appPrincipal(r *http.Request, token string, secure bool, host string) (*Principal, error) {
	scheme := "http"
	if secure {
		scheme = "https"
	}
	if _, ok := appsession.SecureOrigin(scheme + "://" + host); !ok {
		return nil, appsession.ErrInvalid
	}
	ctx := r.Context()
	sess, err := s.apps.Verify(ctx, token, r.Header.Get("DPoP"), r.Method, appsession.Target(r, scheme, host))
	if err != nil {
		return nil, err
	}
	a, found, err := GetAccount(ctx, s.db, sess.AccountID)
	if err != nil {
		return nil, err
	}
	if !found || a.Status != "active" {
		return nil, appsession.ErrInvalid
	}
	return &Principal{Account: a, App: &sess}, nil
}

func (s *Service) openAppSocket(r *http.Request, token, ip string) (*Principal, string) {
	set, err := s.Settings(r.Context())
	if err != nil {
		return nil, SocketRefusedNoAnswer
	}
	if !allowfrom.Allowed(set.AllowFrom, ip) {
		return nil, SocketRefusedAddress
	}
	secure, host := r.TLS != nil, r.Host
	if s.cfg != nil {
		secure, host = s.cfg.TrustProxy.Scheme(r) == "https", s.cfg.TrustProxy.Host(r)
	}
	p, err := s.appPrincipal(r, token, secure, host)
	if err != nil {
		return nil, SocketRefusedSignedOut
	}
	return p, ""
}
