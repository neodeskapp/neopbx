package say

import (
	"strconv"
	"time"
)

// English speaks British English, to match the voice: "two thousand three
// hundred and forty-five", "on Monday, the fifth of December", "two thirty
// p.m.", "two minutes and five seconds".
type English struct{}

// Language is "en".
func (English) Language() string { return "en" }

// Number says n.
func (e English) Number(n int64, _ Gender) ([]string, error) {
	if n < 0 || n > Max {
		return nil, ErrRange
	}
	if n == 0 {
		return []string{numberKey(0)}, nil
	}
	return e.number(n), nil
}

// number says n > 0. "and" comes before the last part under a hundred
// when something bigger came first: one hundred and five, two thousand and
// twenty-six, one million and one.
func (e English) number(n int64) []string {
	var out []string
	if n >= 1_000_000 {
		out = append(out, e.number(n/1_000_000)...)
		out = append(out, "say.number.million")
		n %= 1_000_000
	}
	if n >= 1000 {
		out = append(out, e.number(n/1000)...)
		out = append(out, "say.number.thousand")
		n %= 1000
	}
	if n >= 100 {
		out = append(out, numberKey(n/100*100))
		n %= 100
	}
	if n > 0 {
		if len(out) > 0 {
			out = append(out, "say.and")
		}
		out = append(out, numberKey(n))
	}
	return out
}

// Digits says s digit by digit.
func (English) Digits(s string) ([]string, error) { return digits(s) }

// Key says one key.
func (English) Key(k string) ([]string, error) { return key(k) }

// Date says "today", "yesterday", "on Monday" within the last week, else
// "on Monday, the fifth of December", with the year when it is not this
// year.
func (e English) Date(t, now time.Time) []string {
	days := daysBetween(t, now)
	switch {
	case days == 0:
		return []string{"say.date.today"}
	case days == 1:
		return []string{"say.date.yesterday"}
	case days > 1 && days < 7:
		return []string{"say.date.on", weekdayKeys[t.Weekday()]}
	}
	out := []string{"say.date.on", weekdayKeys[t.Weekday()], "say.date.the", "say.ordinal." + strconv.Itoa(t.Day()), "say.date.of", monthKey(t.Month())}
	if t.Year() != now.Year() {
		out = append(out, e.year(t.Year())...)
	}
	return out
}

// year says a year the way people do: twenty twenty-five, two thousand
// and five, nineteen oh eight.
func (e English) year(y int) []string {
	if y <= 0 || y > 9999 {
		return nil
	}
	if y%100 == 0 || (y >= 2000 && y < 2010) || y < 1000 {
		return e.number(int64(y))
	}
	out := e.number(int64(y / 100))
	if r := y % 100; r < 10 {
		out = append(out, "say.time.oh", numberKey(int64(r)))
	} else {
		out = append(out, numberKey(int64(r)))
	}
	return out
}

// Time says the time on the 12-hour clock: "two p.m.", "two oh five p.m.",
// "two thirty p.m.", "noon", "midnight".
func (English) Time(t time.Time) []string {
	h, m := t.Hour(), t.Minute()
	if m == 0 && h == 0 {
		return []string{"say.time.midnight"}
	}
	if m == 0 && h == 12 {
		return []string{"say.time.noon"}
	}
	suffix := "say.time.am"
	if h >= 12 {
		suffix = "say.time.pm"
	}
	h12 := h % 12
	if h12 == 0 {
		h12 = 12
	}
	out := []string{numberKey(int64(h12))}
	switch {
	case m == 0:
	case m < 10:
		out = append(out, "say.time.oh", numberKey(int64(m)))
	default:
		out = append(out, numberKey(int64(m)))
	}
	return append(out, suffix)
}

// Duration says "one hour, two minutes and five seconds" without the
// parts that are zero; zero is "zero seconds".
func (e English) Duration(d time.Duration) []string {
	h, m, s := parts(d)
	var groups [][]string
	add := func(n int64, one, many string) {
		if n == 0 {
			return
		}
		unit := many
		if n == 1 {
			unit = one
		}
		groups = append(groups, append(e.number(n), unit))
	}
	add(h, "say.duration.hour", "say.duration.hours")
	add(m, "say.duration.minute", "say.duration.minutes")
	add(s, "say.duration.second", "say.duration.seconds")
	if len(groups) == 0 {
		return []string{numberKey(0), "say.duration.seconds"}
	}
	return joinAnd(groups)
}
