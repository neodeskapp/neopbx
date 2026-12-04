// Package housekeeping deletes old rows: every part that keeps a table of
// things that expire (call records, logs, notifications) registers a rule
// with the table, the time column and how long rows stay, and one job
// runs every rule once an hour.
//
// The time column holds times as store.TimeValue writes them (RFC 3339
// UTC text on SQLite, timestamptz on PostgreSQL), so one comparison works
// on both databases.
package housekeeping

import (
	"context"
	"errors"
	"fmt"
	"regexp"
	"sync"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/jobs"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/logging"
)

// Interval is how often the job runs.
const Interval = time.Hour

// Rule is one table's retention.
type Rule struct {
	// Name names the rule in the log and in errors ("call records").
	Name string
	// Table and Column are the table and its time column. Both are plain
	// names of letters, digits and underscores.
	Table, Column string
	// Keep is how long rows stay, read at every run so a setting can
	// change it; zero or less keeps every row.
	Keep func(ctx context.Context) time.Duration
}

var plainName = regexp.MustCompile(`^[a-z_][a-z0-9_]*$`)

// Service holds the rules and runs them.
type Service struct {
	db  *store.DB
	now func() time.Time

	mu    sync.Mutex
	rules []Rule
}

// New returns a service without rules.
func New(db *store.DB) *Service {
	return &Service{db: db, now: time.Now}
}

// Add registers a rule. It panics on a rule with a name that is not plain,
// which is a programming error.
func (s *Service) Add(r Rule) {
	if !plainName.MatchString(r.Table) || !plainName.MatchString(r.Column) || r.Keep == nil {
		panic(fmt.Sprintf("housekeeping: rule %q needs a plain table, a plain column and Keep", r.Name))
	}
	s.mu.Lock()
	defer s.mu.Unlock()
	s.rules = append(s.rules, r)
}

// Rules lists the registered rules' names in order.
func (s *Service) Rules() []string {
	s.mu.Lock()
	defer s.mu.Unlock()
	names := make([]string, len(s.rules))
	for i, r := range s.rules {
		names[i] = r.Name
	}
	return names
}

// Result is what one rule deleted.
type Result struct {
	Name    string
	Deleted int64
}

// RunOnce runs every rule. A rule that fails does not stop the others;
// the error names every rule that failed.
func (s *Service) RunOnce(ctx context.Context) ([]Result, error) {
	s.mu.Lock()
	rules := append([]Rule(nil), s.rules...)
	s.mu.Unlock()
	var out []Result
	var errs []error
	for _, r := range rules {
		keep := r.Keep(ctx)
		if keep <= 0 {
			continue
		}
		cutoff := s.now().Add(-keep)
		res, err := s.db.Exec(ctx, `DELETE FROM `+r.Table+` WHERE `+r.Column+` < ?`, store.TimeValue(cutoff))
		if err != nil {
			errs = append(errs, fmt.Errorf("housekeeping %s: %w", r.Name, err))
			continue
		}
		n, _ := res.RowsAffected()
		out = append(out, Result{Name: r.Name, Deleted: n})
	}
	return out, errors.Join(errs...)
}

// Register adds the job that runs the rules every Interval to reg.
func (s *Service) Register(reg *jobs.Registry) {
	reg.Every("housekeeping", Interval, func(ctx context.Context) {
		results, err := s.RunOnce(ctx)
		for _, r := range results {
			if r.Deleted > 0 {
				logging.Logf("housekeeping", "Deleted %d old rows of %s", r.Deleted, r.Name)
			}
		}
		if err != nil {
			logging.Logf("housekeeping", "WARN: %v", err)
		}
		jobs.Ran(ctx, err)
	})
}
