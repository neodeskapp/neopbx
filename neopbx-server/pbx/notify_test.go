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
