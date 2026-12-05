package contract

import (
	"fmt"
	"io"
	"sort"
	"strings"
	"time"
)

// Report collects what a run did, for the summary at its end.
type Report struct {
	settings *Settings
	started  time.Time

	tallies  map[string]*tally
	findings []string
	seen     map[string]bool
	slow     []slowRequest
	// schemaPassed and schemaFailed count the answers held against
	// openapi.json.
	schemaPassed, schemaFailed int

	// files counts the golden files a recording wrote, removed those it
	// deleted because no route or case stands for them any more.
	files, removed int

	// redact puts placeholders in place of secret values in a line of the
	// summary; nil leaves lines as they are.
	redact func(string) string
}

type tally struct{ passed, failed int }

type slowRequest struct {
	what string
	took time.Duration
}

// slowAfter is how long a request may take before the summary lists it.
const slowAfter = 3 * time.Second

func newReport(settings *Settings) *Report {
	return &Report{settings: settings, started: time.Now(), tallies: map[string]*tally{}, seen: map[string]bool{}}
}

// count adds one checked (or recorded) answer to a group's tally.
func (r *Report) count(group string, passed bool) {
	t := r.tallies[group]
	if t == nil {
		t = &tally{}
		r.tallies[group] = t
	}
	if passed {
		t.passed++
	} else {
		t.failed++
	}
}

// schema counts one answer held against openapi.json.
func (r *Report) schema(passed bool) {
	if passed {
		r.schemaPassed++
	} else {
		r.schemaFailed++
	}
}

// finding notes something a person should look at: a request without an
// answer, a lost session. The same finding is listed once.
func (r *Report) finding(format string, args ...any) {
	text := fmt.Sprintf(format, args...)
	if !r.seen[text] {
		r.seen[text] = true
		r.findings = append(r.findings, text)
	}
}

func (r *Report) took(what string, d time.Duration) {
	if d >= slowAfter {
		r.slow = append(r.slow, slowRequest{what, d})
	}
}

// Print writes the summary: per group how many answers passed and failed,
// the schema check, and the findings.
func (r *Report) Print(w io.Writer) {
	verb, passed := "compared with", "passed"
	if r.settings.Record {
		verb, passed = "recorded into", "recorded"
		if r.settings.Rewrite != nil {
			verb = "recorded (" + r.settings.Rewrite.String() + ") into"
		}
	}
	fmt.Fprintf(w, "\n== contract summary: %s, %s %s ==\n", r.settings.BaseURL, verb, r.settings.GoldenDir)

	groups := make([]string, 0, len(r.tallies))
	for group := range r.tallies {
		groups = append(groups, group)
	}
	sort.Strings(groups)
	var total tally
	for _, group := range groups {
		t := r.tallies[group]
		total.passed += t.passed
		total.failed += t.failed
		fmt.Fprintf(w, "  %-36s %6d %s %6d failed\n", group, t.passed, passed, t.failed)
	}
	fmt.Fprintf(w, "  %-36s %6d %s %6d failed   (%d groups, %s)\n", "total", total.passed, passed, total.failed, len(groups), time.Since(r.started).Round(time.Second))
	fmt.Fprintf(w, "  answers held against openapi.json: %d follow it, %d do not\n", r.schemaPassed, r.schemaFailed)
	if r.settings.Record {
		fmt.Fprintf(w, "  wrote %d golden files", r.files)
		if r.removed > 0 {
			fmt.Fprintf(w, ", removed %d that no route or case stands for any more", r.removed)
		}
		fmt.Fprintln(w)
	}
	printList(w, "findings", r.redacted(r.findings))
	if len(r.slow) > 0 {
		sort.SliceStable(r.slow, func(i, j int) bool { return r.slow[i].took > r.slow[j].took })
		lines := make([]string, 0, len(r.slow))
		for i, s := range r.slow {
			if i == 15 {
				lines = append(lines, fmt.Sprintf("... and %d more", len(r.slow)-i))
				break
			}
			lines = append(lines, fmt.Sprintf("%s took %s", s.what, s.took.Round(100*time.Millisecond)))
		}
		printList(w, fmt.Sprintf("requests slower than %s", slowAfter), lines)
	}
}

// redacted is lines with the secrets' values replaced.
func (r *Report) redacted(lines []string) []string {
	if r.redact == nil {
		return lines
	}
	out := make([]string, len(lines))
	for i, line := range lines {
		out[i] = r.redact(line)
	}
	return out
}

func printList(w io.Writer, title string, lines []string) {
	if len(lines) == 0 {
		return
	}
	fmt.Fprintf(w, "  %s (%d):\n", title, len(lines))
	for _, line := range lines {
		fmt.Fprintf(w, "    - %s\n", strings.ReplaceAll(line, "\n", "\n      "))
	}
}
