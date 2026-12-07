package livepush

import (
	"encoding/json"
	"strings"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/live"
)

// grants is an account that holds call.view in department 7 only.
func grants(t *testing.T) *access.Grants {
	t.Helper()
	return access.TestGrants(map[int64][]string{7: {"call.view"}})
}

func callIn(id string, dept int64, exts ...string) *live.Message {
	return &live.Message{Type: live.TypeCallStarted, Call: &live.Call{ID: id},
		Audience: live.Audience{Permission: "call.view", Department: dept, Extensions: exts}}
}

func TestSeesByPermissionDepartmentOrOwnExtension(t *testing.T) {
	g := grants(t)
	g.AccountID = 42
	cases := []struct {
		name string
		a    live.Audience
		ext  string
		want bool
	}{
		{"own department", live.Audience{Permission: "call.view", Department: 7}, "", true},
		{"other department", live.Audience{Permission: "call.view", Department: 8}, "", false},
		{"other department, own extension", live.Audience{Permission: "call.view", Department: 8, Extensions: []string{"5"}}, "5", true},
		{"other department, someone else's extension", live.Audience{Permission: "call.view", Department: 8, Extensions: []string{"6"}}, "5", false},
		{"no department", live.Audience{Permission: "call.view"}, "", false},
		{"one of the departments", live.Audience{Permission: "call.view", Department: 8, Departments: []int64{9, 7}}, "", true},
		{"none of the departments", live.Audience{Permission: "call.view", Department: 7, Departments: []int64{8, 9}}, "", false},
		{"one of the departments, not held", live.Audience{Permission: "trunk.view", Departments: []int64{7}}, "", false},
		{"everyone", live.Audience{}, "", true},
		{"one of the accounts", live.Audience{Accounts: []int64{3, 42}}, "", true},
		{"none of the accounts", live.Audience{Accounts: []int64{3, 4}}, "", false},
		{"not one of the accounts, but the permission", live.Audience{Permission: "call.view", Department: 7, Accounts: []int64{3}}, "", true},
		{"one of the accounts, without the permission", live.Audience{Permission: "chat.edit", Department: 7, Accounts: []int64{42}}, "", true},
		{"member department match", live.Audience{Permission: "presence.view", Department: 8, MemberDepartments: []int64{7}}, "", true},
		{"member department mismatch", live.Audience{Permission: "presence.view", Department: 8, MemberDepartments: []int64{8}}, "", false},
		{"published department", live.Audience{Permission: "presence.view", Department: 8, PublishedDepartment: true}, "", true},
	}
	for _, c := range cases {
		if got := Sees(c.a, g, c.ext); got != c.want {
			t.Errorf("%s: %v, want %v", c.name, got, c.want)
		}
	}
	restricted := &access.Grants{AccountID: 99, Restricted: true}
	if Sees(live.Audience{PublishedDepartment: true}, restricted, "") {
		t.Error("restricted socket saw published department")
	}
	if Sees(live.Audience{MemberDepartments: []int64{7}}, restricted, "") {
		t.Error("restricted socket saw member department")
	}
	if !Sees(live.Audience{}, restricted, "") {
		t.Error("restricted socket did not see broadcast")
	}
	if Sees(live.Audience{Permission: "call.view", Department: 7}, nil, "") {
		t.Error("no grants see a call")
	}
}

type sent struct{ frames []string }

func (s *sent) send(b []byte) { s.frames = append(s.frames, string(b)) }

func newClient(t *testing.T, ext string) (*client, *sent) {
	out := &sent{}
	return &client{send: out.send, grants: grants(t), extension: ext}, out
}

func TestOneFramePerFlushWithTheNewestOfEachThing(t *testing.T) {
	s := New(Options{MaxBatch: 10})
	c, out := newClient(t, "")
	s.add(c)
	first := callIn("c1", 7)
	s.Handle(first)
	later := callIn("c1", 7)
	later.Type = live.TypeCallAnswered
	s.Handle(later)
	s.Handle(callIn("c2", 8)) // another department: not for this socket
	s.Flush()
	if len(out.frames) != 1 {
		t.Fatalf("frames %v", out.frames)
	}
	var m map[string]any
	if err := json.Unmarshal([]byte(out.frames[0]), &m); err != nil || m["type"] != live.TypeCallAnswered {
		t.Errorf("frame %s", out.frames[0])
	}
	s.Flush()
	if len(out.frames) != 1 {
		t.Errorf("a flush with nothing waiting sent %v", out.frames[1:])
	}
	s.Handle(callIn("c3", 7))
	s.Handle(callIn("c4", 7))
	s.Flush()
	var batch struct {
		Type   string           `json:"type"`
		Events []map[string]any `json:"events"`
	}
	if err := json.Unmarshal([]byte(out.frames[1]), &batch); err != nil || batch.Type != TypeBatch || len(batch.Events) != 2 {
		t.Errorf("batch %s", out.frames[1])
	}
	if s.Stats().Frames != 2 {
		t.Errorf("stats %+v", s.Stats())
	}
}

func TestTooManyThingsAtOnceBecomeOneResync(t *testing.T) {
	s := New(Options{MaxBatch: 3})
	c, out := newClient(t, "")
	s.add(c)
	for _, id := range []string{"a", "b", "c", "d"} {
		s.Handle(callIn(id, 7))
	}
	s.Flush()
	if len(out.frames) != 1 || !strings.Contains(out.frames[0], `"resync"`) {
		t.Fatalf("frames %v", out.frames)
	}
	s.resyncAll()
	s.Flush()
	if len(out.frames) != 2 || !strings.Contains(out.frames[1], `"resync"`) {
		t.Errorf("after lost messages: %v", out.frames)
	}
}

func TestAChangedPermissionChangesWhatTheSocketGets(t *testing.T) {
	s := New(Options{})
	c, out := newClient(t, "")
	s.add(c)
	c.set(access.TestGrants(map[int64][]string{8: {"call.view"}}), "")
	s.Handle(callIn("c1", 7))
	s.Flush()
	if len(out.frames) != 0 {
		t.Errorf("a call of department 7 after losing it: %v", out.frames)
	}
	c.set(access.TestGrants(nil), "42")
	s.Handle(callIn("c2", 7, "42"))
	s.Flush()
	if len(out.frames) != 1 {
		t.Errorf("a call of one's own extension without a permission: %v", out.frames)
	}
	s.remove(c)
	s.Handle(callIn("c3", 7, "42"))
	s.Flush()
	if len(out.frames) != 1 || s.Clients() != 0 {
		t.Errorf("a closed socket still gets messages: %v", out.frames)
	}
}

func TestConnectedNamesTheAccountsWithASocket(t *testing.T) {
	s := New(Options{})
	c, _ := newClient(t, "")
	c.grants.AccountID = 42
	s.add(c)
	if !s.Connected(42) || s.Connected(43) {
		t.Errorf("connected: 42 %v, 43 %v", s.Connected(42), s.Connected(43))
	}
	s.remove(c)
	if s.Connected(42) {
		t.Error("an account whose socket closed is still connected")
	}
}
