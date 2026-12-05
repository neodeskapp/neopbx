package astconf

import (
	_ "embed"
	"encoding/json"
	"fmt"
	"regexp"
	"sort"
)

// toneZonesJSON holds the call progress tones (dial tone, busy, ringing) of
// each tone zone, as Asterisk's indications.conf names them. The values are
// the ones in Asterisk's indications.conf.sample, which follow the ITU's
// list of national tones. Adding a country is a data change.
//
//go:embed tone_zones.json
var toneZonesJSON []byte

var toneZones = mustParseToneZones(toneZonesJSON)

// toneKeys are the indications.conf options of a zone, in the order they
// are written.
var toneKeys = []string{
	"description", "ringcadence", "dial", "busy", "ring", "congestion",
	"callwaiting", "dialrecall", "record", "info", "stutter",
}

var (
	reToneZone  = regexp.MustCompile(`^[a-z]{2}$`)
	reToneValue = regexp.MustCompile(`^[0-9!+*/,]{1,400}$`)
	reToneDesc  = regexp.MustCompile(`^[A-Za-z ]{1,40}$`)
)

func mustParseToneZones(b []byte) map[string]map[string]string {
	m, err := parseToneZones(b)
	if err != nil {
		panic(err)
	}
	return m
}

func parseToneZones(b []byte) (map[string]map[string]string, error) {
	var m map[string]map[string]string
	if err := json.Unmarshal(b, &m); err != nil {
		return nil, fmt.Errorf("tone zones: %w", err)
	}
	known := map[string]bool{}
	for _, k := range toneKeys {
		known[k] = true
	}
	for zone, tones := range m {
		if !reToneZone.MatchString(zone) {
			return nil, fmt.Errorf("tone zones: %q is not a zone name", zone)
		}
		for _, need := range []string{"description", "ringcadence", "dial", "busy", "ring", "congestion"} {
			if tones[need] == "" {
				return nil, fmt.Errorf("tone zones: %s has no %s", zone, need)
			}
		}
		for k, v := range tones {
			switch {
			case !known[k]:
				return nil, fmt.Errorf("tone zones: %s: unknown tone %q", zone, k)
			case k == "description" && !reToneDesc.MatchString(v):
				return nil, fmt.Errorf("tone zones: %s: bad description", zone)
			case k != "description" && !reToneValue.MatchString(v):
				return nil, fmt.Errorf("tone zones: %s: bad %s", zone, k)
			}
		}
	}
	return m, nil
}

// ToneZones returns the tone zones NeoPBX knows, sorted.
func ToneZones() []string {
	out := make([]string, 0, len(toneZones))
	for z := range toneZones {
		out = append(out, z)
	}
	sort.Strings(out)
	return out
}
