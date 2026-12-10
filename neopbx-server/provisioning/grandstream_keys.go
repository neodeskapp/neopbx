package provisioning

import (
	"strconv"
)

// The keys of the numbered GXP desk phones, from the GXP16xx 1.0.9.1 and
// GXP17xx 1.0.1.133 templates. Each key has four settings: its mode, its
// account (0 for account 1), its description and its value.
//
//   - Line keys (GXP16xx) and the fixed VPKs 1 to 6 (GXP17xx): P1363 and
//     P1364 for the mode and account, P1465 and P1466 for the description
//     and value, two numbers further for each next key.
//   - VPKs 7 to 32 (GXP17xx): P23800 to P23803 for VPK 7, four numbers
//     further for each next key. The GXP1780/1782 have 8 fixed VPKs, so
//     their keys 7 and 8 sit there too and keep the fixed modes.
//   - MPKs 1 to 8 (GXP1628/1630): P323 to P329 for the modes, P301 to P321
//     for account, description and value, MPK 8 at P353 to P356.
//
// Fixed keys take the line-key modes, dynamic VPKs and MPKs their own:
var (
	gxpFixedModes   = map[KeyKind]int{KeyNone: -1, KeyLine: 0, KeySpeedDial: 10, KeyBLF: 11, KeyDTMF: 15, KeyVoicemail: 16, KeyPark: 19, KeyIntercom: 20}
	gxpDynamicModes = map[KeyKind]int{KeyNone: -1, KeySpeedDial: 0, KeyBLF: 1, KeyDTMF: 5, KeyVoicemail: 6, KeyPark: 9, KeyIntercom: 10}
)

// gxpKeyParams are a key's mode, account, description and value settings.
func gxpKeyParams(m *Model, position int) [4]int {
	fixed, _ := strconv.Atoi(m.Vars["fixed_keys"])
	switch {
	case m.Family == "GXP16xx" && position > fixed:
		mpk := position - fixed
		if mpk == 8 {
			return [4]int{353, 354, 355, 356}
		}
		return [4]int{323 + mpk - 1, 301 + 3*(mpk-1), 302 + 3*(mpk-1), 303 + 3*(mpk-1)}
	case position <= 6:
		return [4]int{1363 + 2*(position-1), 1364 + 2*(position-1), 1465 + 2*(position-1), 1466 + 2*(position-1)}
	default:
		base := 23800 + 4*(position-7)
		return [4]int{base, base + 1, base + 2, base + 3}
	}
}

// numberedKeys writes every key of the phone. A GXP16xx line key and an
// MPK have no "none" mode: an empty line key is a line key of its own
// account, an empty MPK a speed dial with nothing to dial.
func (c *grandstreamConfig) numberedKeys(m *Model, p *Profile, warn func(string, ...any)) error {
	slots, err := placeKeys(p, m)
	if err != nil {
		return err
	}
	fixed, _ := strconv.Atoi(m.Vars["fixed_keys"])
	for _, key := range slots {
		params := gxpKeyParams(m, key.Position)
		modes := gxpFixedModes
		if key.Position > fixed {
			modes = gxpDynamicModes
		}
		kind := key.Kind
		mode, ok := modes[kind]
		if !ok {
			if key.Set {
				warn("Grandstream key %d cannot use %s mode", key.Index, kind)
			}
			kind, mode = KeyNone, modes[KeyNone]
		}
		label, value, account := key.Label, key.Value, key.Line-1
		if kind == KeyVoicemail {
			value = ""
		}
		if kind == KeyNone {
			label, value = "", ""
			if m.Family == "GXP16xx" {
				if key.Position <= fixed {
					// The line key of its own account where the profile has one
					mode, account = gxpFixedModes[KeyLine], 0
					if key.Position <= len(p.Lines) {
						account = key.Position - 1
					}
				} else {
					mode = gxpDynamicModes[KeySpeedDial]
				}
			}
		}
		if len(label) > 32 {
			warn("Grandstream key %d label exceeds 32 characters", key.Index)
			label = ""
		}
		if len(value) > 64 {
			warn("Grandstream key %d value exceeds 64 characters", key.Index)
			value = ""
		}
		c.integer(params[0], mode)
		c.integer(params[1], max(account, 0))
		c.number(params[2], label)
		c.number(params[3], value)
	}
	return nil
}
