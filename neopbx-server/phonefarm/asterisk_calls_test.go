//go:build calls

package phonefarm_test

import (
	"os"
	"strings"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/phonefarm"
)

// This test calls through a real Asterisk. It runs only with the build tag
// "calls" and when NEOPBX_TEST_SIP_ADDR is set:
//
//	NEOPBX_TEST_SIP_ADDR  host:port of Asterisk's SIP UDP listener
//	NEOPBX_TEST_PHONE_IP  address the phones bind to; Asterisk must reach it
//	                      (default 127.0.0.1)
//	NEOPBX_TEST_PHONE_A   user:password of the calling endpoint
//	NEOPBX_TEST_PHONE_B   user:password of the called endpoint
//	NEOPBX_TEST_DIAL_B    what A dials to reach B (default B's user)
//
// go test -tags calls -run TestAsterisk ./phonefarm/

type endpoint struct{ user, password string }

func endpointFromEnv(t *testing.T, name string) endpoint {
	t.Helper()
	v := os.Getenv(name)
	user, pw, ok := strings.Cut(v, ":")
	if !ok || user == "" {
		t.Fatalf("%s must be user:password, got %q", name, v)
	}
	return endpoint{user, pw}
}

func asteriskFarm(t *testing.T) *phonefarm.Farm {
	t.Helper()
	addr := os.Getenv("NEOPBX_TEST_SIP_ADDR")
	if addr == "" {
		t.Skip("NEOPBX_TEST_SIP_ADDR is not set")
	}
	ip := os.Getenv("NEOPBX_TEST_PHONE_IP")
	if ip == "" {
		ip = "127.0.0.1"
	}
	return phonefarm.New(t, phonefarm.WithRegistrar(addr), phonefarm.WithIP(ip))
}

func TestAsteriskCallBothWays(t *testing.T) {
	f := asteriskFarm(t)
	ctx := f.Context()
	a := endpointFromEnv(t, "NEOPBX_TEST_PHONE_A")
	b := endpointFromEnv(t, "NEOPBX_TEST_PHONE_B")
	dial := os.Getenv("NEOPBX_TEST_DIAL_B")
	if dial == "" {
		dial = b.user
	}

	alice := f.Phone(a.user, phonefarm.Password(a.password), phonefarm.DisplayName("Alice Example"))
	bob := f.Phone(b.user, phonefarm.Password(b.password))
	must(t, alice.Register(ctx))
	must(t, bob.Register(ctx))

	out, err := alice.Dial(ctx, dial)
	must(t, err)
	in, err := bob.WaitCall(ctx)
	must(t, err)
	must(t, in.Ring(ctx))
	must(t, out.WaitRinging(ctx))
	must(t, in.Answer(ctx))
	must(t, out.WaitAnswered(ctx))

	// Audio crosses Asterisk in both directions, and nothing else is mixed in.
	must(t, out.HearsOnly(ctx, bob.Tone()))
	must(t, in.HearsOnly(ctx, alice.Tone()))
	if got := in.Remote().User; got != a.user {
		t.Errorf("bob sees the caller as %q, want %q", got, a.user)
	}

	// Hold through Asterisk: the held side hears nothing of the holder.
	must(t, out.Hold(ctx))
	must(t, out.HearsSilence(ctx))
	must(t, out.Resume(ctx))
	must(t, out.HearsOnly(ctx, bob.Tone()))
	must(t, in.HearsOnly(ctx, alice.Tone()))

	// DTMF as RFC 4733 events through Asterisk.
	must(t, out.SendDTMF(ctx, "159#"))
	must(t, in.WaitDTMF(ctx, "159#"))

	must(t, in.Hangup(ctx))
	must(t, out.WaitEnded(ctx))
	must(t, alice.Unregister(ctx))
	must(t, bob.Unregister(ctx))
}
