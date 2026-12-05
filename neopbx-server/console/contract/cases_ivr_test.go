//go:build contract

package contract_test

import (
	"bytes"
	"encoding/binary"
	"net/url"

	"github.com/neodeskapp/neopbx/neopbx-server/console/contract"
)

// silenceWAV is half a second of 16-bit mono silence at 8 kHz.
func silenceWAV() []byte {
	var b bytes.Buffer
	put := func(v any) { _ = binary.Write(&b, binary.LittleEndian, v) }
	const n = 4000
	b.WriteString("RIFF")
	put(uint32(36 + 2*n))
	b.WriteString("WAVEfmt ")
	put(uint32(16))
	put(uint16(1))
	put(uint16(1))
	put(uint32(8000))
	put(uint32(16000))
	put(uint16(2))
	put(uint16(16))
	b.WriteString("data")
	put(uint32(2 * n))
	b.Write(make([]byte, 2*n))
	return b.Bytes()
}

// IVR menus. The seed gives Fernhill IT its main menu on 800 with a
// support menu on 801. Each turn adds a menu on 850 that sends key 1 to
// the seeded extension 200, uploads a greeting, listens to it, removes it
// and deletes the menu.
func init() {
	owner := contract.Role("owner")
	contract.Group("ivr",
		contract.Case{
			Name: "seed-extension", Path: "/api/extensions", Query: url.Values{"q": {"200"}}, As: owner,
			Capture: map[string]string{"ext200": "data.items[0].id"},
		},
		contract.Case{Name: "list", Path: "/api/ivr-menus", Query: url.Values{"limit": {"5"}}},
		contract.Case{
			Name: "create", Method: "POST", Path: "/api/ivr-menus",
			Body: map[string]any{"number": "850", "name": "Contract menu", "direct_dial": true, "timeout_seconds": 4,
				"options": []any{
					map[string]any{"key": "1", "action": "destination", "destination": map[string]any{"kind": "extension", "id": "{ext200}"},
						"prompt": "ivr.option_sales"},
					map[string]any{"key": "9", "action": "language", "language": "de"},
				},
				"language_rules": []any{map[string]any{"caller_pattern": "+43*", "language": "de"}}},
			Capture: map[string]string{"menu": "data.id"},
		},
		contract.Case{
			Name: "create-number-taken", Method: "POST", Path: "/api/ivr-menus", Roles: contract.Roles("owner"),
			Body: map[string]any{"number": "200", "name": "Twin"},
		},
		contract.Case{
			Name: "create-bad-option", Method: "POST", Path: "/api/ivr-menus", Roles: contract.Roles("owner"),
			Body:    map[string]any{"number": "851", "name": "Bad", "options": []any{map[string]any{"key": "A", "action": "repeat"}}},
			BadBody: "a key no phone has",
		},
		contract.Case{Name: "read", Path: "/api/ivr-menus/{menu}"},
		contract.Case{
			Name: "update", Method: "PATCH", Path: "/api/ivr-menus/{menu}",
			Body: map[string]any{"name": "Contract menu 2", "repeats": 1,
				"timeout_destination": map[string]any{"kind": "extension", "id": "{ext200}"}},
		},
		contract.Case{
			Name: "upload", Method: "PUT", Path: "/api/ivr-menus/{menu}/greetings/de/recording",
			Multipart: []contract.Part{{Field: "file", FileName: "greeting.wav", ContentType: "audio/wav", Content: silenceWAV()}},
		},
		contract.Case{
			Name: "upload-not-audio", Method: "PUT", Path: "/api/ivr-menus/{menu}/greetings/default/recording", Roles: contract.Roles("owner"),
			Multipart: []contract.Part{{Field: "file", FileName: "greeting.wav", ContentType: "audio/wav", Content: []byte("not a wav file")}},
		},
		contract.Case{Name: "listen", Path: "/api/ivr-menus/{menu}/greetings/de/recording"},
		contract.Case{Name: "listen-missing", Path: "/api/ivr-menus/{menu}/greetings/default/recording", Roles: contract.Roles("owner")},
		contract.Case{Name: "remove-recording", Method: "DELETE", Path: "/api/ivr-menus/{menu}/greetings/de/recording"},
		contract.Case{Name: "delete", Method: "DELETE", Path: "/api/ivr-menus/{menu}"},
		contract.Case{Name: "delete-left", Method: "DELETE", Path: "/api/ivr-menus/{menu}", As: owner},
		contract.Case{Name: "missing", Path: "/api/ivr-menus/999999999", Roles: contract.Roles("owner")},
	)
}
