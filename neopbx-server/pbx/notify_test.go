package pbx

import (
	"context"
	"errors"
	"testing"
)

// answerControl answers every command with out.
type answerControl struct {
	testControl
	out string
}

func (c *answerControl) Command(ctx context.Context, command string) (string, error) {
	if _, err := c.testControl.Command(ctx, command); err != nil {
		return "", err
	}
	return c.out, nil
}

func TestSendNotifyRunsPJSIPSendNotify(t *testing.T) {
	c := &answerControl{out: "Sending NOTIFY of type 'neopbx-check-sync' to 'dev-17'\n"}
	s := &Service{o: Options{Control: c}}
	if err := s.SendNotify(context.Background(), "neopbx-check-sync", "dev-17"); err != nil {
		t.Fatal(err)
	}
	if got := c.got(); len(got) != 1 || got[0] != "pjsip send notify neopbx-check-sync endpoint dev-17" {
		t.Errorf("commands: %q", got)
	}
	c.out = "Unable to retrieve endpoint dev-99\n"
	if err := s.SendNotify(context.Background(), "neopbx-check-sync", "dev-99"); !errors.Is(err, ErrNoContact) {
		t.Errorf("unknown endpoint: %v", err)
	}
	c.out = "Unable to find notify type 'neopbx-x'\n"
	if err := s.SendNotify(context.Background(), "neopbx-x", "dev-17"); err == nil {
		t.Error("an unknown type passed")
	}
	for _, bad := range [][2]string{{"neopbx-check-sync", "dev-1 endpoint dev-2"}, {"x;core restart now", "dev-1"}, {"neopbx-check-sync", ""}} {
		if err := s.SendNotify(context.Background(), bad[0], bad[1]); err == nil {
			t.Errorf("%q to %q passed", bad[0], bad[1])
		}
	}
	if n := len(c.got()); n != 3 {
		t.Errorf("%d commands ran, want 3: the refused names must not reach Asterisk", n)
	}
	var off *Service
	if err := off.SendNotify(context.Background(), "neopbx-check-sync", "dev-17"); !errors.Is(err, ErrNotRunning) {
		t.Errorf("without Asterisk: %v", err)
	}
}

func TestContactHostsReadsTheRegisteredAddresses(t *testing.T) {
	c := &answerControl{out: `
      Aor:  <Aor..............................................>  <MaxContact>
    Contact:  <Aor/ContactUri............................> <Hash....> <Status> <RTT(ms)..>
==========================================================================================

      Aor:  dev-17                                               1
    Contact:  dev-17/sip:dev-17@192.0.2.10:5060;ob             6f1c2b0a1e Avail        12.345
    Contact:  dev-17/sips:dev-17@[2001:db8::7]:5061;transport=tls 7a1c2b0a1e Avail      9.000
    Contact:  dev-17/sip:192.0.2.10:5062                      8b1c2b0a1e Unknown       nan
`}
	s := &Service{o: Options{Control: c}}
	hosts, err := s.ContactHosts(context.Background(), "dev-17")
	if err != nil {
		t.Fatal(err)
	}
	if len(hosts) != 2 || hosts[0] != "192.0.2.10" || hosts[1] != "2001:db8::7" {
		t.Errorf("hosts: %q", hosts)
	}
	if got := c.got(); len(got) != 1 || got[0] != "pjsip show aor dev-17" {
		t.Errorf("commands: %q", got)
	}
	c.out = "Unable to find object dev-18.\n"
	if hosts, err := s.ContactHosts(context.Background(), "dev-18"); err != nil || len(hosts) != 0 {
		t.Errorf("no contact: %q %v", hosts, err)
	}
	if _, err := s.ContactHosts(context.Background(), "dev-1; core restart now"); err == nil {
		t.Error("a name with a command passed")
	}
	var off *Service
	if _, err := off.ContactHosts(context.Background(), "dev-17"); !errors.Is(err, ErrNotRunning) {
		t.Errorf("without Asterisk: %v", err)
	}
}
