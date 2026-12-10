package provisioning

import (
	"errors"
	"slices"
	"sort"
	"strconv"
	"strings"
	"testing"
)

func TestNormalizeMAC(t *testing.T) {
	for in, want := range map[string]string{
		"00:15:65:AA:BB:01": "001565aabb01",
		"00-15-65-aa-bb-01": "001565aabb01",
		"0015.65aa.bb01":    "001565aabb01",
		"001565AABB01":      "001565aabb01",
	} {
		if got, ok := NormalizeMAC(in); !ok || got != want {
			t.Errorf("NormalizeMAC(%q) = %q, %v", in, got, ok)
		}
	}
	for _, bad := range []string{"", "00:15:65:aa:bb", "001565aabb0g", "000000000000", "ffffffffffff", "001565aabb011"} {
		if _, ok := NormalizeMAC(bad); ok {
			t.Errorf("NormalizeMAC(%q) took it", bad)
		}
	}
}

func TestValidateRefusesWhatAFileCannotCarry(t *testing.T) {
	cases := map[string]func(p *Profile){
		"no line":                func(p *Profile) { p.Lines = nil },
		"user name":              func(p *Profile) { p.Lines[0].User = "Dev 17" },
		"empty password":         func(p *Profile) { p.Lines[0].Password = "" },
		"srtp without tls":       func(p *Profile) { p.Server.Transport = TransportUDP },
		"unknown codec":          func(p *Profile) { p.Codecs = []string{"speex"} },
		"codec twice":            func(p *Profile) { p.Codecs = []string{CodecPCMA, CodecPCMA} },
		"no codec":               func(p *Profile) { p.Codecs = nil },
		"key value on a line":    func(p *Profile) { p.Keys = []Key{{Index: 1, Kind: KeyLine, Value: "1"}} },
		"blf without a number":   func(p *Profile) { p.Keys = []Key{{Index: 1, Kind: KeyBLF}} },
		"key twice":              func(p *Profile) { p.Keys = []Key{{Index: 1, Kind: KeyNone}, {Index: 1, Kind: KeyNone}} },
		"key for a missing line": func(p *Profile) { p.Keys = []Key{{Index: 1, Kind: KeyLine, Line: 3}} },
		"unknown key kind":       func(p *Profile) { p.Keys = []Key{{Index: 1, Kind: "macro"}} },
		"paging not multicast":   func(p *Profile) { p.Paging = []PagingGroup{{Address: "10.0.0.1:5000"}} },
		"phonebook not http":     func(p *Profile) { p.Phonebook.URL = "ftp://pbx.example.com/pb.xml" },
		"admin password colon":   func(p *Profile) { p.AdminPassword = "ab:cd" },
		"vlan":                   func(p *Profile) { p.Network.VLANID = 5000 },
		"host":                   func(p *Profile) { p.Server.Host = "pbx example" },
	}
	for name, change := range cases {
		p := sampleProfile("yealink-t54w", "001565aabb01", 1)
		if err := p.Validate(); err != nil {
			t.Fatalf("the sample does not validate: %v", err)
		}
		change(&p)
		if err := p.Validate(); !errors.Is(err, ErrInvalid) {
			t.Errorf("%s: Validate = %v, want an invalid profile", name, err)
		}
	}
}

// injections are values that would change a file's structure if they
// reached it unchanged.
var injections = []string{
	"a\nstatic.security.user_password = admin:x",
	"a\rb",
	"a\x00b",
	"a b",
	" leading",
	"trailing ",
	`"/><fkey idx="9">speed 110</fkey><x a="`,
	"</user_pass><setting_server>http://evil.example</setting_server>",
	"]]><!--",
	"&amp;&#10;",
	"example : SIP1 Enable Reg :0",
	`x</item><P2>changed</P2>`,
}

// injectionCheck is what TestInjectedValuesAreRefusedOrWrittenIntact
// needs of a vendor. Each vendor's own test file registers it with
// checksInjection, so a new vendor adds no line to a shared list.
type injectionCheck struct {
	// model is the model to fill, one with keys
	model string
	// read lists a file's parameters as the phone reads them: name to
	// values
	read func(t *testing.T, body []byte) map[string][]string
	// unwritten are the fields of the test the driver leaves out
	unwritten []string
	// keyLabelMax is the longest key label the vendor writes, 0 for no
	// limit
	keyLabelMax int
	// drops says which values of a field the driver leaves out with a
	// warning because its format cannot carry them; nil for none
	drops func(field, value string) bool
}

var injectionChecks = map[string]injectionCheck{}

func checksInjection(vendor string, c injectionCheck) bool {
	injectionChecks[vendor] = c
	return true
}

// TestInjectedValuesAreRefusedOrWrittenIntact puts every injection into
// every free text field. Validate must refuse it, or the files must keep
// their structure and carry the value back unchanged.
func TestInjectedValuesAreRefusedOrWrittenIntact(t *testing.T) {
	c, drivers := testDrivers(t)
	fields := map[string]func(p *Profile, v string){
		"label":          func(p *Profile, v string) { p.Lines[0].Label = v },
		"display_name":   func(p *Profile, v string) { p.Lines[0].DisplayName = v },
		"password":       func(p *Profile, v string) { p.Lines[0].Password = v },
		"admin_password": func(p *Profile, v string) { p.AdminPassword = v },
		"key_label":      func(p *Profile, v string) { p.Keys[0].Label = v },
		"phonebook_name": func(p *Profile, v string) { p.Phonebook.Name = v },
		"paging_label":   func(p *Profile, v string) { p.Paging[0].Label = v },
		"firmware_url":   func(p *Profile, v string) { p.Firmware.URL = "https://pbx.example.com/" + v },
	}
	for _, v := range c.Vendors() {
		check, ok := injectionChecks[v.ID]
		if !ok {
			t.Errorf("vendor %s registers no injection check (checksInjection in its test file)", v.ID)
			continue
		}
		m := c.Model(check.model)
		if m == nil || m.VendorID != v.ID {
			t.Errorf("vendor %s: model %q is not its own", v.ID, check.model)
			continue
		}
		d := drivers[v.ID]
		mac := macFor(v.ID)
		clean := sampleProfile(m.ID, mac, 1)
		want := structure(t, d, m, mac, clean, check.read)
		for name, set := range fields {
			for _, inj := range injections {
				p := sampleProfile(m.ID, mac, 1)
				set(&p, inj)
				if err := p.Validate(); err != nil || refusedByDriver(d, m, mac, p) {
					continue
				}
				got, values := structureAndValues(t, d, m, mac, p, check.read)
				if got != want {
					t.Errorf("%s %s with %q changed the files' structure:\n%s", m.ID, name, inj, lineDiff(want, got))
				}
				if slices.Contains(check.unwritten, name) || (name == "key_label" && check.keyLabelMax > 0 && len(inj) > check.keyLabelMax) ||
					(check.drops != nil && check.drops(name, inj)) {
					continue
				}
				written := inj
				if name == "firmware_url" {
					written = "https://pbx.example.com/" + inj
				}
				if !values[written] {
					t.Errorf("%s %s with %q: the value did not come back intact", m.ID, name, inj)
				}
			}
		}
	}
}

// refusedByDriver: a driver may refuse a value its format cannot carry,
// as Validate does, with an ErrInvalid naming the field.
func refusedByDriver(d Driver, m *Model, mac string, p Profile) bool {
	for _, spec := range d.Files(m, mac) {
		if _, err := d.Render(spec, RenderInput{Profile: &p, Model: m, MAC: mac}); errors.Is(err, ErrInvalid) {
			return true
		}
	}
	return false
}

func structure(t *testing.T, d Driver, m *Model, mac string, p Profile, read func(*testing.T, []byte) map[string][]string) string {
	s, _ := structureAndValues(t, d, m, mac, p, read)
	return s
}

// structureAndValues reads every file of the profile as the phone would:
// the parameter names with how often each appears, and the set of
// values.
func structureAndValues(t *testing.T, d Driver, m *Model, mac string, p Profile, read func(*testing.T, []byte) map[string][]string) (string, map[string]bool) {
	t.Helper()
	var names []string
	values := map[string]bool{}
	for _, spec := range d.Files(m, mac) {
		r, err := d.Render(spec, RenderInput{Profile: &p, Model: m, MAC: mac})
		if err != nil {
			t.Fatalf("%s: %v", spec.Name, err)
		}
		for k, vs := range read(t, r.Body) {
			names = append(names, spec.Name+" "+k+" x"+strconv.Itoa(len(vs)))
			for _, v := range vs {
				values[v] = true
				values[strings.TrimPrefix(v, "admin:")] = true
			}
		}
	}
	sort.Strings(names)
	return strings.Join(names, "\n"), values
}
