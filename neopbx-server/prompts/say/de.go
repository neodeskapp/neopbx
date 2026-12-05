package say

import (
	"strconv"
	"time"
)

// German speaks German. A number is one word in writing and a row of
// building blocks when spoken: 2345 is "zwei", "tausend", "dreihundert",
// "fünfundvierzig". The rules:
//
//   - One is "eins" on its own, "ein" before tausend, Uhr and masculine or
//     neuter words, "eine" before Million and feminine words (eine
//     Minute, eine Nachricht). 101 follows the same rule at its end:
//     "einhundert" and "eins", "ein" or "eine".
//   - Thousands and millions take the count before them in the form the
//     word after it needs: "einhundertein Tausend" is "einhundert", "ein",
//     "tausend"; "zwei Millionen", "eine Million".
//   - Dates read "am Montag, dem fünften Dezember", with the day as an
//     ordinal after "dem"; today and yesterday are "heute" and "gestern",
//     a day of the last week "am Montag". The year follows when it is not
//     the current one, as a number: "zweitausendfünfundzwanzig".
//   - Times are on the 24-hour clock: "vierzehn Uhr dreißig", "ein Uhr",
//     "null Uhr fünf".
//   - Durations read "eine Stunde, zwei Minuten und fünf Sekunden": the
//     units are feminine, so one is "eine".
//   - Digits in phone numbers say "zwo" for two, keys say "zwei".
type German struct{}

// Language is "de".
func (German) Language() string { return "de" }

// Number says n in the form g needs.
func (d German) Number(n int64, g Gender) ([]string, error) {
	if n < 0 || n > Max {
		return nil, ErrRange
	}
	if n == 0 {
		return []string{numberKey(0)}, nil
	}
	return d.number(n, g), nil
}

func (d German) number(n int64, g Gender) []string {
	var out []string
	if n >= 1_000_000 {
		m := n / 1_000_000
		if m == 1 {
			out = append(out, "say.number.one_feminine", "say.number.million")
		} else {
			out = append(out, d.number(m, Feminine)...)
			out = append(out, "say.number.millions")
		}
		n %= 1_000_000
	}
	if n >= 1000 {
		out = append(out, d.number(n/1000, Masculine)...)
		out = append(out, "say.number.thousand")
		n %= 1000
	}
	if n >= 100 {
		out = append(out, numberKey(n/100*100))
		n %= 100
	}
	switch {
	case n == 1 && g == Masculine:
		out = append(out, "say.number.one_masculine")
	case n == 1 && g == Feminine:
		out = append(out, "say.number.one_feminine")
	case n > 0:
		out = append(out, numberKey(n))
	}
	return out
}

// Digits says s digit by digit.
func (German) Digits(s string) ([]string, error) { return digits(s) }

// Key says one key.
func (German) Key(k string) ([]string, error) { return key(k) }

// Date says the day t falls on, seen from now.
func (d German) Date(t, now time.Time) []string {
	days := daysBetween(t, now)
	switch {
	case days == 0:
		return []string{"say.date.today"}
	case days == 1:
		return []string{"say.date.yesterday"}
	case days > 1 && days < 7:
		return []string{"say.date.on", weekdayKeys[t.Weekday()]}
	}
	out := []string{"say.date.on", weekdayKeys[t.Weekday()], "say.date.the",
		"say.ordinal_dative." + strconv.Itoa(t.Day()), monthKey(t.Month())}
	if t.Year() != now.Year() && t.Year() > 0 && int64(t.Year()) <= Max {
		out = append(out, d.number(int64(t.Year()), None)...)
	}
	return out
}

// Time says "vierzehn Uhr dreißig", "ein Uhr", "null Uhr fünf".
func (d German) Time(t time.Time) []string {
	h, m := t.Hour(), t.Minute()
	var out []string
	if h == 0 {
		out = []string{numberKey(0)}
	} else {
		out = d.number(int64(h), Masculine)
	}
	out = append(out, "say.time.oclock")
	if m > 0 {
		out = append(out, d.number(int64(m), None)...)
	}
	return out
}

// Duration says "eine Stunde, zwei Minuten und fünf Sekunden" without the
// parts that are zero; zero is "null Sekunden".
func (d German) Duration(dur time.Duration) []string {
	h, m, s := parts(dur)
	var groups [][]string
	add := func(n int64, one, many string) {
		if n == 0 {
			return
		}
		unit := many
		if n == 1 {
			unit = one
		}
		groups = append(groups, append(d.number(n, Feminine), unit))
	}
	add(h, "say.duration.hour", "say.duration.hours")
	add(m, "say.duration.minute", "say.duration.minutes")
	add(s, "say.duration.second", "say.duration.seconds")
	if len(groups) == 0 {
		return []string{numberKey(0), "say.duration.seconds"}
	}
	return joinAnd(groups)
}
