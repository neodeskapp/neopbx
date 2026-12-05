// Package say turns numbers, digits, keys, dates, times and durations into
// the building blocks of the prompt catalogue (the say.* keys), with the
// rules of each language as code: German says "einundzwanzig", "eine
// Minute" and "am Montag, dem fünften Dezember", English "twenty-one",
// "one minute" and "on Monday, December fifth".
//
// A Speaker answers keys; the prompt resolver turns them into sound files.
// Every key a speaker answers is a prompt of the catalogue in that
// language; the catalogue's tests check it.
package say

import (
	"errors"
	"fmt"
	"strconv"
	"time"
)

// Gender is the grammatical gender of the word a number counts. Only
// German uses it: one is "eins" alone, "ein" before a masculine or neuter
// word and "eine" before a feminine one.
type Gender int

const (
	// None is a number on its own: "eins".
	None Gender = iota
	// Masculine is "ein" (also for neuter words).
	Masculine
	// Feminine is "eine".
	Feminine
)

// GenderOf reads a placeholder's form: "m" or "n" is Masculine, "f"
// Feminine, "" None.
func GenderOf(form string) (Gender, error) {
	switch form {
	case "":
		return None, nil
	case "m", "n":
		return Masculine, nil
	case "f":
		return Feminine, nil
	}
	return None, fmt.Errorf("say: unknown form %q", form)
}

// Max is the largest number a speaker says.
const Max = 999_999_999

// ErrRange says a number is negative or above Max.
var ErrRange = errors.New("say: the number is out of range")

// ErrDigit says a string holds a character that is no digit or key.
var ErrDigit = errors.New("say: not a digit or key")

// Speaker speaks one language.
type Speaker interface {
	// Language is the catalogue language, "en" or "de".
	Language() string
	// Number says a whole number from 0 to Max.
	Number(n int64, g Gender) ([]string, error)
	// Digits says digit by digit: 0 to 9, star, hash and plus.
	Digits(s string) ([]string, error)
	// Key says one key of the keypad, as in "press one".
	Key(k string) ([]string, error)
	// Date says the day t falls on, seen from now (both in the caller's
	// time zone): today, yesterday, the weekday within the last week, or
	// the date, with the year when it is not now's.
	Date(t, now time.Time) []string
	// Time says the time of day.
	Time(t time.Time) []string
	// Duration says a duration in hours, minutes and seconds, rounded to
	// the second.
	Duration(d time.Duration) []string
}

// For returns the speaker of a language, nil when there is none.
func For(lang string) Speaker {
	switch lang {
	case "en":
		return English{}
	case "de":
		return German{}
	}
	return nil
}

// Languages are the languages that have a speaker.
var Languages = []string{"en", "de"}

func numberKey(n int64) string { return "say.number." + strconv.FormatInt(n, 10) }

// digits says every character of s with the language's digit keys.
func digits(s string) ([]string, error) {
	var out []string
	for _, c := range s {
		switch {
		case c >= '0' && c <= '9':
			out = append(out, "say.digit."+string(c))
		case c == '*':
			out = append(out, "say.digit.star")
		case c == '#':
			out = append(out, "say.digit.hash")
		case c == '+':
			out = append(out, "say.digit.plus")
		case c == ' ' || c == '-' || c == '/' || c == '(' || c == ')':
			// separators people write in phone numbers
		default:
			return nil, fmt.Errorf("%w: %q", ErrDigit, c)
		}
	}
	return out, nil
}

func key(k string) ([]string, error) {
	switch {
	case len(k) == 1 && k[0] >= '0' && k[0] <= '9':
		return []string{"say.key." + k}, nil
	case k == "*":
		return []string{"say.digit.star"}, nil
	case k == "#":
		return []string{"say.digit.hash"}, nil
	}
	return nil, fmt.Errorf("%w: %q", ErrDigit, k)
}

var weekdayKeys = [7]string{
	time.Monday: "say.day.monday", time.Tuesday: "say.day.tuesday", time.Wednesday: "say.day.wednesday",
	time.Thursday: "say.day.thursday", time.Friday: "say.day.friday", time.Saturday: "say.day.saturday",
	time.Sunday: "say.day.sunday",
}

func monthKey(m time.Month) string { return "say.month." + strconv.Itoa(int(m)) }

// daysBetween is how many calendar days t lies before now.
func daysBetween(t, now time.Time) int {
	a := time.Date(t.Year(), t.Month(), t.Day(), 0, 0, 0, 0, time.UTC)
	b := time.Date(now.Year(), now.Month(), now.Day(), 0, 0, 0, 0, time.UTC)
	return int(b.Sub(a).Hours() / 24)
}

// parts splits a duration into hours, minutes and seconds, rounded.
func parts(d time.Duration) (h, m, s int64) {
	if d < 0 {
		d = 0
	}
	total := int64(d.Round(time.Second) / time.Second)
	return total / 3600, total % 3600 / 60, total % 60
}

// joinAnd puts "and" before the last of several groups.
func joinAnd(groups [][]string) []string {
	var out []string
	for i, g := range groups {
		if i > 0 && i == len(groups)-1 {
			out = append(out, "say.and")
		}
		out = append(out, g...)
	}
	return out
}
