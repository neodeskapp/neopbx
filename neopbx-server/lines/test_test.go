package lines

import (
	"context"
	"errors"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/pbx"
)

// probe is a line whose Asterisk answers the looks in order, the last one
// again and again.
func probe(registers bool, looks ...pbx.Registration) (*Probe, *int) {
	n, sent := 0, 0
	return &Probe{
		Engine: EngineConnected, Enabled: true, Registers: registers, Host: "sip.provider.example.com",
		Resolve:  func(context.Context, string) error { return nil },
		Register: func(context.Context) error { sent++; return nil },
		Read: func(context.Context) (pbx.Registration, error) {
			r := looks[min(n, len(looks)-1)]
			n++
			return r, nil
		},
		Sleep: func(context.Context, time.Duration) error { return nil },
		Wait:  2 * time.Second, Every: 500 * time.Millisecond,
	}, &sent
}

func TestConnectionTestSaysWhatFailedFirst(t *testing.T) {
	yes, no := true, false
	ctx := context.Background()
	cases := []struct {
		name string
		p    func() *Probe
		want string
	}{
		{"engine off", func() *Probe { p, _ := probe(true, pbx.Registration{}); p.Engine = EngineOff; return p }, TestEngineOff},
		{"engine lost", func() *Probe { p, _ := probe(true, pbx.Registration{}); p.Engine = EngineLost; return p }, TestEngineLost},
		{"line off", func() *Probe { p, _ := probe(true, pbx.Registration{}); p.Enabled = false; return p }, TestLineOff},
		{"address unknown", func() *Probe {
			p, _ := probe(true, pbx.Registration{Status: "Registered"})
			p.Resolve = func(context.Context, string) error { return errors.New("no such host") }
			return p
		}, TestAddressUnknown},
		{"signed in after a wait", func() *Probe {
			p, _ := probe(true, pbx.Registration{Status: "Unregistered"}, pbx.Registration{Status: "Registered"})
			return p
		}, TestSignedIn},
		{"rejected", func() *Probe { p, _ := probe(true, pbx.Registration{Status: "Rejected", Reachable: &yes}); return p }, TestRejected},
		{"no answer to the sign-in", func() *Probe { p, _ := probe(true, pbx.Registration{Status: "Unregistered", Reachable: &no}); return p }, TestNoAnswer},
		{"answers without sign-in", func() *Probe { p, _ := probe(false, pbx.Registration{Reachable: &yes}); return p }, TestAnswers},
		{"not reached without sign-in", func() *Probe { p, _ := probe(false, pbx.Registration{Reachable: &no}); return p }, TestNoAnswer},
		{"not checked", func() *Probe { p, _ := probe(false, pbx.Registration{}); return p }, TestNotChecked},
		{"an address given as an address is not looked up", func() *Probe {
			p, _ := probe(true, pbx.Registration{Status: "Registered"})
			p.Host = "192.0.2.10"
			p.Resolve = func(context.Context, string) error { return errors.New("looked up") }
			return p
		}, TestSignedIn},
		{"asterisk not running", func() *Probe {
			p, _ := probe(true, pbx.Registration{})
			p.Register = func(context.Context) error { return pbx.ErrNotRunning }
			return p
		}, TestEngineLost},
	}
	for _, c := range cases {
		got, err := Test(ctx, *c.p())
		if err != nil || got.Result != c.want {
			t.Errorf("%s: %+v %v, want %s", c.name, got, err, c.want)
		}
	}
}

func TestConnectionTestSendsTheSignInOnlyForALineThatSignsIn(t *testing.T) {
	yes := true
	p, sent := probe(true, pbx.Registration{Status: "Registered"})
	if _, err := Test(context.Background(), *p); err != nil || *sent != 1 {
		t.Errorf("signs in: sent %d, %v", *sent, err)
	}
	p, sent = probe(false, pbx.Registration{Reachable: &yes})
	if _, err := Test(context.Background(), *p); err != nil || *sent != 0 {
		t.Errorf("does not sign in: sent %d, %v", *sent, err)
	}
}

func TestConnectionTestWaitsNoLongerThanItsWait(t *testing.T) {
	p, _ := probe(true, pbx.Registration{Status: "Unregistered"})
	looks := 0
	read := p.Read
	p.Read = func(ctx context.Context) (pbx.Registration, error) { looks++; return read(ctx) }
	got, err := Test(context.Background(), *p)
	if err != nil || got.Result != TestNoAnswer || looks != 4 {
		t.Errorf("got %+v after %d looks, %v", got, looks, err)
	}
}
