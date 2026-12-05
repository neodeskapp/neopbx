package kit

import (
	"net/http"

	"github.com/neodeskapp/neopbx/neopbx-server/logging"
)

// The guards go first in a route's middleware list. Each answers with the
// answer envelope:
//
//	RequireAuth          401 session_required             nobody is signed in
//	                     401 session_idle, session_expired, session_signed_out
//	                                                      the request's session ended
//	RequirePermission    401 session_required             nobody is signed in
//	                     403 permission_denied            the identity lacks it
//	                     503 permission_service_unavailable  the lookup failed

// RequireAuth lets a signed-in identity through.
func (d *Deps) RequireAuth(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if Who(r) == nil {
			signInRequired(w, r)
			return
		}
		next.ServeHTTP(w, r)
	})
}

func signInRequired(w http.ResponseWriter, r *http.Request) {
	switch code := SessionEnded(r); code {
	case "session_idle":
		FailCode(w, r, http.StatusUnauthorized, text(r, "api_errors.session_idle", "You were signed out after a time without activity. Sign in again."), code)
	case "session_expired":
		FailCode(w, r, http.StatusUnauthorized, text(r, "api_errors.session_expired", "Your session has ended. Sign in again."), code)
	case "session_signed_out":
		FailCode(w, r, http.StatusUnauthorized, text(r, "api_errors.session_signed_out", "You were signed out. Sign in again."), code)
	default:
		FailCode(w, r, http.StatusUnauthorized, text(r, "api_errors.sign_in_required", "Sign in to continue."), "session_required")
	}
}

// SignInRequired answers 401 like the guards do, with the code of a
// session that ended on this request.
func SignInRequired(w http.ResponseWriter, r *http.Request) { signInRequired(w, r) }

// permissionGuard is what RequirePermission puts in front of a route, with
// the permission it asks for, which the route table keeps.
type permissionGuard struct {
	http.Handler
	need string
}

// RequirePermission lets an identity through that has the permission
// (Deps.Permitted). It needs no RequireAuth in front of it.
func (d *Deps) RequirePermission(permission string) Middleware {
	return func(next http.Handler) http.Handler {
		return &permissionGuard{need: permission, Handler: http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			if Who(r) == nil {
				signInRequired(w, r)
				return
			}
			allowed := false
			if d.Permitted != nil {
				var err error
				if allowed, err = d.Permitted(r, permission); err != nil {
					logging.Logf("kit", "ERROR: permission lookup for %s: %v", permission, err)
					FailCode(w, r, http.StatusServiceUnavailable,
						text(r, "api_errors.permission_service_unavailable", "Permissions cannot be checked right now. Try again shortly."),
						"permission_service_unavailable")
					return
				}
			}
			if !allowed {
				msg := T(r, "api_errors.permission_denied", Vars{"permission": permission})
				if msg == "api_errors.permission_denied" {
					msg = "You do not have the permission " + permission + "."
				}
				FailCode(w, r, http.StatusForbidden, msg, "permission_denied")
				return
			}
			next.ServeHTTP(w, r)
		})}
	}
}
