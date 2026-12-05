package astconf

import (
	_ "embed"
	"encoding/json"
	"fmt"
	"sort"
)

// emergencyNumbersJSON maps a country (ISO 3166-1 alpha-2) to the numbers
// that reach its emergency services. Adding a country is a data change.
//
//go:embed emergency_numbers.json
var emergencyNumbersJSON []byte

var emergencyNumbers = mustParseEmergencyNumbers(emergencyNumbersJSON)

func mustParseEmergencyNumbers(b []byte) map[string][]string {
	m, err := parseEmergencyNumbers(b)
	if err != nil {
		panic(err)
	}
	return m
}

func parseEmergencyNumbers(b []byte) (map[string][]string, error) {
	var m map[string][]string
	if err := json.Unmarshal(b, &m); err != nil {
		return nil, fmt.Errorf("emergency numbers: %w", err)
	}
	for country, numbers := range m {
		if !reCountry.MatchString(country) {
			return nil, fmt.Errorf("emergency numbers: %q is not a country code", country)
		}
		if len(numbers) == 0 {
			return nil, fmt.Errorf("emergency numbers: %s has no numbers", country)
		}
		for _, n := range numbers {
			if !reEmergencyNumber.MatchString(n) {
				return nil, fmt.Errorf("emergency numbers: %s: %q is not a number", country, n)
			}
		}
	}
	return m, nil
}

// EmergencyCountries returns the countries whose emergency numbers are known.
func EmergencyCountries() []string {
	out := make([]string, 0, len(emergencyNumbers))
	for c := range emergencyNumbers {
		out = append(out, c)
	}
	sort.Strings(out)
	return out
}

// EmergencyNumbersFor returns the emergency numbers of a country, or nil when
// the country is not known.
func EmergencyNumbersFor(country string) []string {
	return append([]string(nil), emergencyNumbers[country]...)
}

// emergencyNumberSet returns every emergency number of the config: the lists
// of its countries and its extra numbers, sorted and without repeats.
func emergencyNumberSet(e Emergency) []string {
	seen := map[string]bool{}
	var out []string
	add := func(n string) {
		if !seen[n] {
			seen[n] = true
			out = append(out, n)
		}
	}
	for _, c := range e.Countries {
		for _, n := range emergencyNumbers[c] {
			add(n)
		}
	}
	for _, n := range e.Numbers {
		add(n)
	}
	sort.Strings(out)
	return out
}
