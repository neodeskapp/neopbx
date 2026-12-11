//go:build !windows

package faxprinter

import (
	"bytes"
	"encoding/json"
	"os"
	"os/user"
	"path/filepath"
	"strings"
	"testing"
)

// rootAt is the admin step for an account at the prompt, against the fake
// cupsd as root, with the account's groups and the groups it leaves.
func rootAt(t *testing.T, sock string, name string, groups []string) (*RootSetup, string, *[]string) {
	t.Helper()
	me, err := user.Current()
	if err != nil {
		t.Fatal(err)
	}
	home := t.TempDir()
	dir := filepath.Join(home, ".config", "NeoPBX", "fax-printer")
	if err := SaveState(dir, State{Port: 23456 + len(name)}); err != nil {
		t.Fatal(err)
	}
	var left []string
	u := &user.User{Uid: me.Uid, Gid: me.Gid, Username: name, HomeDir: home}
	return &RootSetup{
		Requester:   func() (*user.User, error) { return u, nil },
		CUPS:        &CUPS{Socket: sock, AuthUser: "root"},
		Groups:      func(*user.User) ([]string, error) { return groups, nil },
		LeaveGroup:  func(account, group string) error { left = append(left, account+" "+group); return nil },
		AdminGroups: []string{"lpadmin"},
	}, dir, &left
}

func TestTheAdminStepAddsTheQueueOfTheAccountAtThePromptAndNothingElse(t *testing.T) {
	f, sock := startCUPSD(t)
	f.admins["root"] = true
	// Clara is a standard account an earlier version put into lpadmin
	clara, claraDir, left := rootAt(t, sock, "clara", []string{"clara", "lpadmin"})
	var out bytes.Buffer
	if err := clara.Add(claraDir, strings.NewReader(testSecret+"\n"), &out); err != nil {
		t.Fatal(err)
	}
	var said struct{ Queue string }
	_ = json.Unmarshal(out.Bytes(), &said)
	q := f.queues["NeoPBX_Fax"]
	if said.Queue != "NeoPBX_Fax" || q["requesting-user-name-allowed"] != "clara" || q["device-uri"] != "ipp://fax:"+testSecret+"@127.0.0.1:23461/ipp/print" || q["printer-op-policy"] != "authenticated" {
		t.Fatalf("said %q, queue %v", said.Queue, q)
	}
	if strings.Join(*left, ",") != "clara lpadmin" {
		t.Fatalf("left %v", *left)
	}
	if !strings.Contains(strings.Join(f.auths, ","), "PeerCred root") {
		t.Fatalf("not as root: %v", f.auths)
	}
	// Bob, a standard account in no admin group, gets his own queue; and an administrator stays in hers
	bob, bobDir, bobLeft := rootAt(t, sock, "bob", []string{"bob", "sudo", "lpadmin"})
	if err := bob.Add(bobDir, strings.NewReader(testSecret+"\n"), &out); err != nil {
		t.Fatal(err)
	}
	if f.queues["NeoPBX_Fax_bob"]["requesting-user-name-allowed"] != "bob" || f.queues["NeoPBX_Fax"]["requesting-user-name-allowed"] != "clara" || len(*bobLeft) != 0 {
		t.Fatalf("bob: %v, clara: %v, left %v", f.queues["NeoPBX_Fax_bob"], f.queues["NeoPBX_Fax"], *bobLeft)
	}
	// What the step refuses: no secret, a folder outside the account's home, a link for the state file
	before := len(f.queues)
	if err := clara.Add(claraDir, strings.NewReader("\n"), &out); err == nil {
		t.Error("an empty secret")
	}
	if err := clara.Add(bobDir, strings.NewReader(testSecret+"\n"), &out); err == nil {
		t.Error("another account's folder")
	}
	linked := filepath.Join(filepath.Dir(claraDir), "linked")
	if err := os.MkdirAll(linked, 0o700); err != nil {
		t.Fatal(err)
	}
	if err := os.Symlink(filepath.Join(bobDir, "state.json"), filepath.Join(linked, "state.json")); err != nil {
		t.Fatal(err)
	}
	if err := clara.Add(linked, strings.NewReader(testSecret+"\n"), &out); err == nil {
		t.Error("a state file that is a link")
	}
	if len(f.queues) != before {
		t.Fatalf("a refused step changed the queues: %v", f.queues)
	}
	// A queue name in the account's state file that is not a fax queue's does not lead the step to another
	// queue of the computer: the office printer stays as it is, and the account gets a fax queue of its own
	f.queues["Office"] = map[string]string{"device-uri": "ipp://192.0.2.10/ipp/print", "printer-info": "Office"}
	if err := SaveState(bobDir, State{Port: 23459, Queue: "Office"}); err != nil {
		t.Fatal(err)
	}
	out.Reset()
	if err := bob.Add(bobDir, strings.NewReader(testSecret+"\n"), &out); err != nil {
		t.Fatal(err)
	}
	if f.queues["Office"]["device-uri"] != "ipp://192.0.2.10/ipp/print" || f.queues["Office"]["requesting-user-name-allowed"] != "" || !strings.Contains(out.String(), `"NeoPBX_Fax_bob"`) {
		t.Fatalf("office %v, said %s", f.queues["Office"], out.String())
	}
	delete(f.queues, "Office")
	// Bob's removal takes out his queue and leaves Clara's
	if err := bob.Remove(); err != nil {
		t.Fatal(err)
	}
	if f.queues["NeoPBX_Fax_bob"] != nil || f.queues["NeoPBX_Fax"] == nil {
		t.Fatalf("after bob's removal: %v", f.queues)
	}
}

// macOS's admin prompt has no standard input: the secret comes in a file
// of the account's, read once and gone.
func TestTheAdminStepOnMacOSTakesTheSecretFromTheHandoffFileOnce(t *testing.T) {
	f, sock := startCUPSD(t)
	f.admins["root"] = true
	rs, dir, _ := rootAt(t, sock, "clara", []string{"staff"})
	rs.Darwin = true
	handoff := filepath.Join(dir, SecretHandoff)
	if err := os.WriteFile(handoff, []byte(testSecret+"\n"), 0o600); err != nil {
		t.Fatal(err)
	}
	if err := rs.Add(dir, strings.NewReader(""), &bytes.Buffer{}); err != nil {
		t.Fatal(err)
	}
	if _, err := os.Stat(handoff); !os.IsNotExist(err) || !strings.Contains(f.queues["NeoPBX_Fax"]["device-uri"], testSecret) {
		t.Fatalf("handoff %v, queue %v", err, f.queues["NeoPBX_Fax"])
	}
}

// A standard account's queue, added by an administrator, stays at its
// sign-out (what it prints waits in CUPS), and turning the printer off
// needs the admin prompt.
func TestAStandardAccountsQueueStaysAtSignOut(t *testing.T) {
	f, sock := startCUPSD(t)
	// Clara is a standard account: cupsd lets her change no queue
	delete(f.admins, "clara")
	f.queues["NeoPBX_Fax"] = map[string]string{"device-uri": "ipp://fax:" + testSecret + "@127.0.0.1:23456/ipp/print", "printer-info": "NeoPBX Fax", "requesting-user-name-allowed": "clara"}
	c := &Control{Setup: &CUPS{Socket: sock, IsAdmin: func(string) bool { return false }},
		Reg: Registration{User: "clara", Port: 23456, Secret: testSecret, Queue: "NeoPBX_Fax"}, Manage: true}
	if st := c.Apply(true, false); st.State != StateReady {
		t.Fatalf("in: %+v", st)
	}
	if st := c.Leave(false); st.State != StateKept || f.queues["NeoPBX_Fax"] == nil {
		t.Fatalf("sign-out: %+v, queue %v", st, f.queues["NeoPBX_Fax"])
	}
	if st := c.Apply(false, false); st.State != StateStuck {
		t.Fatalf("turned off without the prompt: %+v", st)
	}
	// Adding again without the prompt is the admin step's alone
	c.Reg.Queue = ""
	f.queues = map[string]map[string]string{}
	if st := c.Apply(true, false); st.State != StateNeedsAdmin {
		t.Fatalf("a standard account added a queue itself: %+v", st)
	}
}
