package authn

import (
	"context"
	"net/http"

	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/allowfrom"
	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/session"
	"github.com/neodeskapp/neopbx/neopbx-server/logging"
)

// ConsoleSocket is the browser session behind an open console socket
// (the live events). Socket upgrades skip the request pipeline, so
// OpenConsoleSocket and CheckConsoleSocket run its checks themselves:
// the allow list, the session, the account's status and the second
// factor the session must enrol first.
type ConsoleSocket struct {
	// AccountID is the account the socket acts as: during "sign in as"
	// the account being viewed.
	AccountID int64
	// SessionID is the session it belongs to.
	SessionID int64
	// impersonating is the account viewed at the open, 0 for none.
	impersonating int64
	cookie        string
	ip            string
}

// Why a console socket is refused or closed.
const (
	SocketRefusedSignedOut  = "signed_out"
	SocketRefusedAddress    = "address_not_allowed"
	SocketRefusedEnrol      = "must_enrol"
	SocketRefusedNoAnswer   = "unavailable"
	SocketRefusedNoAccount  = "account_inactive"
	SocketRefusedViewChange = "impersonation_changed"
)

// socketIP is the client address of an upgrade, counting a trusted proxy.
func (s *Service) socketIP(r *http.Request) string {
	if s.cfg != nil {
		return s.cfg.TrustProxy.ClientIP(r)
	}
	return httpx.SocketIP(r)
}

// OpenConsoleSocket checks an upgrade to a console socket: the address is
// on the console's allow list, the cookie names an active session of an
// active account that need not enrol a second factor first. reason is one
// of the SocketRefused words when ok is false.
func (s *Service) OpenConsoleSocket(r *http.Request) (cs ConsoleSocket, reason string, ok bool) {
	cookie := session.FromRequest(r)
	if cookie == "" {
		return cs, SocketRefusedSignedOut, false
	}
	cs = ConsoleSocket{cookie: cookie, ip: s.socketIP(r)}
	reason, ok = s.checkConsoleSocket(r.Context(), &cs, true)
	return cs, reason, ok
}

// CheckConsoleSocket runs the checks of OpenConsoleSocket again for a
// socket that is open, so a sign-out, an ended session, a disabled
// account, a change of the allow list or the end of "sign in as" closes
// it. A store that does not answer counts as a refusal (reason
// "unavailable"); the caller decides whether that ends the socket.
func (s *Service) CheckConsoleSocket(ctx context.Context, cs ConsoleSocket) (reason string, ok bool) {
	return s.checkConsoleSocket(ctx, &cs, false)
}

func (s *Service) checkConsoleSocket(ctx context.Context, cs *ConsoleSocket, open bool) (string, bool) {
	set, err := s.Settings(ctx)
	if err != nil {
		logging.Logf("authn", "ERROR: read the sign-in settings: %v", err)
		return SocketRefusedNoAnswer, false
	}
	if !allowfrom.Allowed(set.AllowFrom, cs.ip) {
		return SocketRefusedAddress, false
	}
	sess, state, err := s.sessions.Lookup(ctx, cs.cookie, set.Session)
	if err != nil {
		logging.Logf("authn", "ERROR: %v", err)
		return SocketRefusedNoAnswer, false
	}
	if state != session.Active || (!open && sess.ID != cs.SessionID) {
		return SocketRefusedSignedOut, false
	}
	own, found, err := GetAccount(ctx, s.db, sess.AccountID)
	if err != nil {
		logging.Logf("authn", "ERROR: read account %d: %v", sess.AccountID, err)
		return SocketRefusedNoAnswer, false
	}
	if !found || own.Status != "active" {
		return SocketRefusedNoAccount, false
	}
	if sess.MustEnrol && own.SecondFactor == "" {
		return SocketRefusedEnrol, false
	}
	var viewing int64
	if sess.Impersonating != 0 && s.now().Before(sess.ImpersonateEnd) {
		viewing = sess.Impersonating
		target, found, err := GetAccount(ctx, s.db, viewing)
		if err != nil {
			return SocketRefusedNoAnswer, false
		}
		if !found || target.Status != "active" {
			return SocketRefusedNoAccount, false
		}
	}
	if open {
		cs.SessionID, cs.impersonating, cs.AccountID = sess.ID, viewing, sess.AccountID
		if viewing != 0 {
			cs.AccountID = viewing
		}
		return "", true
	}
	if viewing != cs.impersonating {
		// The console loads anew when "sign in as" starts or ends.
		return SocketRefusedViewChange, false
	}
	return "", true
}

// ConsoleSocketGrants are what the socket's account may do now.
func (s *Service) ConsoleSocketGrants(ctx context.Context, cs ConsoleSocket) (*access.Grants, error) {
	return access.Load(ctx, s.db, cs.AccountID)
}
