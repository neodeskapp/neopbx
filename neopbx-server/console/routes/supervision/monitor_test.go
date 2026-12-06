package supervision

import (
	"net/http/httptest"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/monitor"
)

// Another supervisor with call.listen in the call's department sees a
// listen-in session, but only the supervisor who started it may switch
// its mode or end it (#564).
func TestOnlyTheSupervisorWhoStartedASessionMayChangeIt(t *testing.T) {
	s := monitor.Session{CallID: "m1", SupervisorExtensionID: "7", Mode: monitor.Mode("listen"), TargetCallID: "c1", DepartmentID: "3"}
	listener := httptest.NewRequest("PATCH", "/api/monitor/sessions/m1", nil)
	listener = listener.WithContext(authn.WithPrincipal(listener.Context(), &authn.Principal{
		Grants: access.TestGrants(map[int64][]string{3: {"call.listen"}})}))
	stranger := httptest.NewRequest("PATCH", "/api/monitor/sessions/m1", nil)
	stranger = stranger.WithContext(authn.WithPrincipal(stranger.Context(), &authn.Principal{
		Grants: access.TestGrants(map[int64][]string{4: {"call.listen"}})}))

	if !maySee(listener, s, "8") {
		t.Error("a supervisor with call.listen in the department does not see the session")
	}
	if maySee(stranger, s, "8") {
		t.Error("call.listen in another department sees the session")
	}
	if mayManage(listener, s, "8") {
		t.Error("another supervisor may switch or end the session")
	}
	if !mayManage(stranger, s, "7") {
		t.Error("the supervisor who started the session may not switch or end it")
	}
	if mayManage(listener, s, "") {
		t.Error("a person without an extension may switch or end the session")
	}
}
