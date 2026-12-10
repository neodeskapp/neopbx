package ldap

import (
	"testing"

	ldapv3 "github.com/go-ldap/ldap/v3"
)

// An entry's id is the same however the directory spells it, and a
// binary id stays its bytes, also when they happen to read as text.
func TestAnEntryIDKeepsItsBytesAndIgnoresLetterCase(t *testing.T) {
	entry := func(attr string, value []byte) *ldapv3.Entry {
		return &ldapv3.Entry{DN: "uid=lea,dc=fernhill,dc=test", Attributes: []*ldapv3.EntryAttribute{{Name: attr, ByteValues: [][]byte{value}}}}
	}
	c := Config{}
	for _, tc := range []struct {
		name  string
		attr  string
		value []byte
		want  string
	}{
		{"entryUUID", "entryUUID", []byte("6F1C9A2E-0D4B-4C7E-9A51-2B8E7F3D4C10"), "entryuuid:6f1c9a2e-0d4b-4c7e-9a51-2b8e7f3d4c10"},
		{"objectGUID of bytes", "objectGUID", []byte{0x10, 0x32, 0x54, 0x76, 0x98, 0xba, 0xdc, 0xfe, 0x01, 0x23, 0x45, 0x67, 0x89, 0xab, 0xcd, 0xef},
			"objectguid:1032547698badcfe0123456789abcdef"},
		// Sixteen bytes that are valid text, with capitals and a space at
		// the end: lower-cased or trimmed it would be another id
		{"objectGUID that reads as text", "objectGUID", []byte("Ab3Dq7Fg9Hj2Kl5 "), "objectguid:416233447137466739486a324b6c3520"},
	} {
		got := c.EntryID(entry(tc.attr, tc.value))
		if got != tc.want {
			t.Errorf("%s: %q, want %q", tc.name, got, tc.want)
			continue
		}
		f, ok := idFilter(got)
		if !ok {
			t.Errorf("%s: no filter for %q", tc.name, got)
			continue
		}
		parsed, err := ldapv3.CompileFilter(f)
		if err != nil {
			t.Errorf("%s: filter %s: %v", tc.name, f, err)
			continue
		}
		if v := parsed.Children[1].Data.String(); tc.attr == "objectGUID" && v != string(tc.value) {
			t.Errorf("%s: the filter asks for %x, want %x", tc.name, v, tc.value)
		}
	}
	if a, b := c.EntryID(entry("entryUUID", []byte("6F1C9A2E-0D4B-4C7E-9A51-2B8E7F3D4C10"))),
		c.EntryID(entry("entryUUID", []byte("6f1c9a2e-0d4b-4c7e-9a51-2b8e7f3d4c10"))); a != b {
		t.Errorf("one entryUUID in two letter cases: %q and %q", a, b)
	}
}
