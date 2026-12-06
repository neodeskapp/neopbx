package callflows

import (
	"slices"
	"time"
)

func parseDate(s string) (time.Time, error) { return time.Parse("2006-01-02", s) }

// MatchDateTime reports whether a moment, seen in the flow's time zone,
// falls into the rule: on a listed date (when there are dates), at a
// listed time on a listed weekday (when there are times), and for one of
// the listed DIDs (when there are any). did is the number the caller
// dialled, in E.164.
func MatchDateTime(cfg *DateTimeConfig, at time.Time, did string) bool {
	if len(cfg.DIDs) > 0 && !slices.Contains(cfg.DIDs, did) {
		return false
	}
	if len(cfg.Dates) > 0 {
		day := at.Format("2006-01-02")
		in := false
		for _, r := range cfg.Dates {
			if day >= r.From && day <= r.To {
				in = true
				break
			}
		}
		if !in {
			return false
		}
	}
	if len(cfg.Times) == 0 {
		return true
	}
	weekday := int(at.Weekday())
	if weekday == 0 {
		weekday = 7
	}
	clock := at.Format("15:04")
	for _, r := range cfg.Times {
		if len(r.Days) > 0 && !slices.Contains(r.Days, weekday) {
			continue
		}
		if clock >= r.From && clock < r.To {
			return true
		}
	}
	return false
}
