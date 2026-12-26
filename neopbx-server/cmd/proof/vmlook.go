package main

import (
	"context"
	"os/exec"
	"regexp"
	"strings"
	"time"
)

var rateLines = regexp.MustCompile(`(?im)^(HTTP/\S+ \d+|x-ratelimit-(?:remaining|used): \d+)`)

// looks asks the console for a new release, as Check now does, and shows what
// GitHub tells this runner beside it.
func (r *rig) looks(ctx context.Context, from, to string) {
	r.api.stepUp(ctx)
	r.api.do(ctx, "PUT", "/api/settings/updates", obj{"channel": "stable", "check_enabled": true})
	for try := range 4 {
		st := r.api.do(ctx, "POST", "/api/system/updates/check", nil)
		say("  look for releases on %s, try %d: %q, offers %q", from, try+1, str(st, "check_error"), str(st, "available", "version"))
		head, _ := exec.CommandContext(ctx, "curl", "-sS", "-o", "/dev/null", "-D", "-", "https://api.github.com/repos/neo-stk/neopbx/releases?per_page=1").CombinedOutput()
		say("  this runner asks GitHub the same: %s", strings.Join(rateLines.FindAllString(string(head), -1), ", "))
		if str(st, "available", "version") == to {
			pass("%s finds %s after Go back", from, to)
			return
		}
		pause(ctx, time.Minute)
	}
	say("NOTE %s did not find %s after Go back", from, to)
}
