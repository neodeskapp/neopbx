package main

import (
	"context"
	"time"
)

// callUp updates by hand while 201 and 202 talk: the call stays up with sound
// both ways, Asterisk stays the one from before, and the same command brings
// the new one once the call is over.
func (r *rig) callUp(ctx context.Context, to string) {
	out, err := r.alice.Dial(ctx, "202")
	must(err)
	in, err := r.bob.WaitCall(ctx)
	must(err)
	must(in.Answer(ctx))
	hears := func(when string) {
		c, cancel := context.WithTimeout(ctx, 20*time.Second)
		defer cancel()
		if err := out.HearsOnly(c, bobTone); err != nil {
			fail("FINDING: %s 201 does not hear 202: %v", when, err)
		}
		if err := in.HearsOnly(c, aliceTone); err != nil {
			fail("FINDING: %s 202 does not hear 201: %v", when, err)
		}
	}
	hears("before the update")
	recipe := func() string { return str(r.api.get(ctx, "/api/pbx/status"), "asterisk", "build", "recipe") }
	old := recipe()
	r.m.update(ctx, to)
	r.waitUp(ctx, r.proving)
	r.api.signIn(ctx)
	hears("after the update")
	if now := recipe(); now != old {
		fail("FINDING: Asterisk went from %s to %s with a call up", old, now)
	}
	must(in.Hangup(ctx))
	must(out.WaitEnded(ctx))
	pass("the call stays up over the update with sound both ways, and Asterisk stays %s", old)
	pause(ctx, 5*time.Second)
	step("the same command once the call is over")
	r.m.update(ctx, to)
}
