package lines

import (
	"context"
	"errors"
	"net"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/pbx"
)

// The results of a connection test. Each names the first thing that
// failed, or how far the test could look when nothing did.
const (
	// TestSignedIn: the provider took the sign-in.
	TestSignedIn = "signed_in"
	// TestAnswers: the line does not sign in, and the provider answers.
	TestAnswers = "answers"
	// TestNotChecked: the line does not sign in and the phone engine does
	// not check whether the provider answers; only a call shows more.
	TestNotChecked = "not_checked"
	// TestEngineOff and TestEngineLost: the phone engine is off or not
	// connected, so nothing could be tried.
	TestEngineOff  = "engine_off"
	TestEngineLost = "engine_lost"
	// TestLineOff: the line is turned off.
	TestLineOff = "line_off"
	// TestAddressUnknown: the provider's address does not resolve.
	TestAddressUnknown = "address_unknown"
	// TestRejected: the provider refused the sign-in (user name or
	// password).
	TestRejected = "rejected"
	// TestNoAnswer: the provider did not answer the sign-in or is not
	// reached (address, port, transport or a firewall).
	TestNoAnswer = "no_answer"
)

// Probe is what a connection test needs from the running server.
type Probe struct {
	Engine  Engine
	Enabled bool
	// Registers is whether the line signs in at the provider.
	Registers bool
	// Host is the provider's address the line uses.
	Host string
	// Resolve looks an address up; nil skips the look.
	Resolve func(ctx context.Context, host string) error
	// Register has Asterisk send the line's sign-in again now.
	Register func(ctx context.Context) error
	// Read asks Asterisk about the line now.
	Read func(ctx context.Context) (pbx.Registration, error)
	// Wait is how long the test waits for the provider's answer; zero is
	// TestWait. Every is the step; zero is half a second.
	Wait, Every time.Duration
	// Sleep stands in for time.Sleep in tests; nil waits for real.
	Sleep func(ctx context.Context, d time.Duration) error
}

// TestWait is how long a test waits for the provider's answer to the
// sign-in.
const TestWait = 8 * time.Second

// Result is what a connection test found.
type Result struct {
	Result string `json:"result"`
	// Registration is Asterisk's word for the sign-in at the end ("" for a
	// line that does not sign in); Reachable whether the provider answers
	// (nil when not checked).
	Registration string `json:"registration"`
	Reachable    *bool  `json:"reachable"`
}

// Test tries a line's connection and says what failed first.
func Test(ctx context.Context, p Probe) (Result, error) {
	switch {
	case p.Engine == EngineOff:
		return Result{Result: TestEngineOff}, nil
	case p.Engine == EngineLost:
		return Result{Result: TestEngineLost}, nil
	case !p.Enabled:
		return Result{Result: TestLineOff}, nil
	}
	if p.Resolve != nil && p.Host != "" && net.ParseIP(p.Host) == nil {
		rctx, cancel := context.WithTimeout(ctx, 5*time.Second)
		err := p.Resolve(rctx, p.Host)
		cancel()
		if err != nil {
			return Result{Result: TestAddressUnknown}, nil
		}
	}
	sleep := p.Sleep
	if sleep == nil {
		sleep = func(ctx context.Context, d time.Duration) error {
			t := time.NewTimer(d)
			defer t.Stop()
			select {
			case <-ctx.Done():
				return ctx.Err()
			case <-t.C:
				return nil
			}
		}
	}
	wait, every := p.Wait, p.Every
	if wait <= 0 {
		wait = TestWait
	}
	if every <= 0 {
		every = 500 * time.Millisecond
	}
	if p.Registers {
		err := p.Register(ctx)
		switch {
		case errors.Is(err, pbx.ErrNotRunning):
			return Result{Result: TestEngineLost}, nil
		case errors.Is(err, pbx.ErrNoRegistration):
			// Asterisk has no sign-in for it: the configuration has not
			// reached Asterisk yet; read what it knows.
		case err != nil:
			return Result{}, err
		}
	}
	for waited := time.Duration(0); ; waited += every {
		if err := sleep(ctx, every); err != nil {
			return Result{}, err
		}
		reg, err := p.Read(ctx)
		if err != nil {
			return Result{}, err
		}
		if res, done := judge(p.Registers, reg, waited+every >= wait); done {
			return res, nil
		}
	}
}

// judge reads one look at a line during a test: whether the answer is
// final, and which. final is set on the last look.
func judge(registers bool, reg pbx.Registration, final bool) (Result, bool) {
	res := Result{Registration: reg.Status, Reachable: reg.Reachable}
	if registers {
		switch reg.Status {
		case "Registered":
			res.Result = TestSignedIn
			return res, true
		case "Rejected":
			res.Result = TestRejected
			return res, true
		}
		if final {
			res.Result = TestNoAnswer
			return res, true
		}
		return res, false
	}
	switch {
	case reg.Reachable != nil && *reg.Reachable:
		res.Result = TestAnswers
		return res, true
	case !final:
		return res, false
	case reg.Reachable == nil:
		res.Result = TestNotChecked
	default:
		res.Result = TestNoAnswer
	}
	return res, true
}
