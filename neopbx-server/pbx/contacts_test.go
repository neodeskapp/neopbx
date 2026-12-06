package pbx

import (
	"context"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/fake"
	"github.com/neodeskapp/neopbx/neopbx-server/internal/clock"
)

// commandControl answers each command from a table.
type commandControl struct {
	testControl
	answers map[string]string
}

func (c *commandControl) Command(ctx context.Context, command string) (string, error) {
	if _, err := c.testControl.Command(ctx, command); err != nil {
		return "", err
	}
	return c.answers[command], nil
}

const contactsOutput = `  Contact:  <Aor/ContactUri..............................> <Hash....> <Status> <RTT(ms)..>
==========================================================================================

  Contact:  trk-1/sip:sip.example.net:5060                 4a5b6c7d8e NonQual         nan
  Contact:  trk-2/sip:198.51.100.20:5060                   1a2b3c4d5e Avail         12.430
  Contact:  dev-7/sip:dev-7@192.0.2.30:5062;ob             9f8e7d6c5b Avail          3.101

Objects found: 3
`

func TestParseContacts(t *testing.T) {
	got := ParseContacts(contactsOutput)
	if len(got) != 3 || got["trk-1"][0] != "NonQual" || got["trk-2"][0] != "Avail" {
		t.Fatalf("got %v", got)
	}
}

// A registered trunk that Asterisk does not qualify shows its
// reachability as unknown, not as unreachable (#428).
func TestATrunkWithoutQualifyIsNotUnreachable(t *testing.T) {
	link := newTestLink(clock.NewManual(testStart))
	link.AddPhone("trk-1", asterisk.Party{}, fake.Behaviour{}).SetOnline(false)
	link.AddPhone("trk-2", asterisk.Party{}, fake.Behaviour{}).SetOnline(false)
	c := &commandControl{answers: map[string]string{
		"pjsip show registrations": " trk-1/sip:sip.example.net   trk-1   Registered   (exp. 543s)\n",
		"pjsip show contacts":      contactsOutput,
	}}
	s := &Service{o: Options{Link: link, Control: c}}
	regs, err := s.TrunkRegistrations(context.Background(), []string{"trk-1", "trk-2"})
	if err != nil {
		t.Fatal(err)
	}
	if r := regs["trk-1"]; !r.Known || r.Reachable != nil || r.Status != "Registered" {
		t.Errorf("the trunk without qualify: %+v", r)
	}
	if r := regs["trk-2"]; r.Reachable == nil || *r.Reachable {
		t.Errorf("the qualified trunk that is offline: %+v", r)
	}
}
