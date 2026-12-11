package calling

import (
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
)

// TestSignInAsCountsAgainstTheAdmin (decision P91): during "sign in as"
// the SIP passwords count against the admin who acts, not the account
// being viewed. An admin past the limit is refused while viewing mia, and
// mia's own limit is untouched by what the admin asked for as her.
func TestSignInAsCountsAgainstTheAdmin(t *testing.T) {
	l := revealLimiter()
	olivia, mia := authn.Account{ID: 1, Username: "olivia"}, authn.Account{ID: 2, Username: "mia"}
	ask := func(p *authn.Principal) int {
		r := httptest.NewRequest(http.MethodPost, "/api/devices/7/password/reveal", nil)
		r = r.WithContext(authn.WithPrincipal(r.Context(), p))
		w := httptest.NewRecorder()
		if l.Allow(w, r) {
			return http.StatusOK
		}
		return w.Code
	}
	viewing := &authn.Principal{Account: mia, Impersonator: &olivia}
	for i := 0; i < RevealsPerHour-1; i++ {
		if got := ask(&authn.Principal{Account: olivia}); got != http.StatusOK {
			t.Fatalf("olivia's reveal %d: %d", i+1, got)
		}
	}
	if got := ask(viewing); got != http.StatusOK {
		t.Fatalf("olivia's last reveal while viewing mia: %d", got)
	}
	if got := ask(viewing); got != http.StatusTooManyRequests {
		t.Errorf("olivia past her limit while viewing mia: %d", got)
	}
	for i := 0; i < RevealsPerHour; i++ {
		if got := ask(&authn.Principal{Account: mia}); got != http.StatusOK {
			t.Fatalf("mia's own reveal %d after olivia viewed her: %d", i+1, got)
		}
	}
}
