package provisioning

import (
	"encoding/xml"
	"net/http"
	"strings"
	"testing"
	"time"
)

const auerswaldTestAgent = "Auerswald COMfortel D-210 2.12.0 00:00:5E:00:53:04"

// TestAnAuerswaldPhoneFetchesThroughTheGuard: a D-210 fetches its own file
// over HTTPS with a User-Agent that names it; plain HTTP, another model's
// header, another MAC address and a new address after the window are
// refused.
func TestAnAuerswaldPhoneFetchesThroughTheGuard(t *testing.T) {
	e := newTestEnv(t)
	ph := e.phone(macFor("auerswald"), "auerswald-d210", "17")
	file := "auerswald-00005E005304.xml"
	got := e.get(e.own(ph, file, auerswaldTestAgent))
	if got.status != 200 || !strings.Contains(got.body, "<password>sip-pass-17</password>") {
		t.Fatalf("own file: %d (%s)", got.status, e.lastFetch().Reason)
	}
	plain := e.own(ph, file, auerswaldTestAgent)
	plain.Secure = false
	if got := e.get(plain); got.status != 404 || e.lastFetch().Reason != ReasonNeedsHTTPS {
		t.Errorf("plain HTTP: %d (%s)", got.status, e.lastFetch().Reason)
	}
	if got := e.get(e.own(ph, file, strings.Replace(auerswaldTestAgent, "D-210", "D-400", 1))); got.status != 404 || e.lastFetch().Reason != ReasonUserAgent {
		t.Errorf("another model's header: %d (%s)", got.status, e.lastFetch().Reason)
	}
	if got := e.get(e.own(ph, file, strings.Replace(auerswaldTestAgent, "00:00:5E:00:53:04", "00:00:5E:00:53:09", 1))); got.status != 404 || e.lastFetch().Reason != ReasonMAC {
		t.Errorf("another MAC address: %d (%s)", got.status, e.lastFetch().Reason)
	}
	e.clock.Add(25 * time.Hour)
	req := e.own(ph, file, auerswaldTestAgent)
	req.Address = "198.51.100.7"
	if got := e.get(req); got.status != 404 || e.lastFetch().Reason != ReasonFirstContact {
		t.Errorf("a new address after the window: %d (%s)", got.status, e.lastFetch().Reason)
	}
}

// TestAnAuerswaldPhoneOnTheMACPathGetsAReferenceToItsOwnURL: DHCP option
// 67 "auerswald-<MACADR>.xml" brings the phone to the MAC path, where it
// gets a reference file with its own URL and no password, over HTTPS only.
func TestAnAuerswaldPhoneOnTheMACPathGetsAReferenceToItsOwnURL(t *testing.T) {
	e := newTestEnv(t)
	ph := e.phone(macFor("auerswald"), "auerswald-d210", "17")
	req := PhoneRequest{File: "auerswald-00005E005304.xml", UserAgent: auerswaldTestAgent, Secure: true}
	got := e.get(req)
	if got.status != 200 || strings.Contains(got.body, "sip-pass-17") {
		t.Fatalf("the bootstrap: %d (%s)\n%s", got.status, e.lastFetch().Reason, got.body)
	}
	var refs struct {
		URLs []string `xml:"URL"`
	}
	if err := xml.Unmarshal([]byte(got.body), &refs); err != nil || len(refs.URLs) != 1 {
		t.Fatalf("no reference: %v\n%s", err, got.body)
	}
	token := e.svc.Tokens.For(ph.ID, ph.TokenGeneration)
	if want := "https://pbx.example.com/provisioning/" + ph.ID + "/" + token + "/auerswald-00005E005304.xml"; refs.URLs[0] != want {
		t.Errorf("the reference points to %s, want %s", refs.URLs[0], want)
	}
	req.Secure = false
	if got := e.get(req); got.status != http.StatusNotFound || strings.Contains(got.body, token) {
		t.Errorf("the bootstrap over plain HTTP: %d", got.status)
	}
}

// The driver writes no line label, admin password, keys, phone book,
// paging or firmware
var _ = checksInjection("auerswald", injectionCheck{
	model: "auerswald-d400",
	read: func(t *testing.T, body []byte) map[string][]string {
		var root xmlNode
		if err := xml.Unmarshal(body, &root); err != nil {
			t.Fatal(err)
		}
		out := map[string][]string{}
		var walk func(n xmlNode, path string)
		walk = func(n xmlNode, path string) {
			for _, a := range n.Attrs {
				out[path+"/@"+a.Name.Local] = append(out[path+"/@"+a.Name.Local], a.Value)
			}
			if len(n.Children) == 0 {
				out[path] = append(out[path], n.Text)
			}
			for _, c := range n.Children {
				walk(c, path+"/"+c.XMLName.Local)
			}
		}
		walk(root, root.XMLName.Local)
		return out
	},
	unwritten: []string{"label", "admin_password", "key_label", "phonebook_name", "paging_label", "firmware_url"},
})

func TestAuerswaldUserAgents(t *testing.T) {
	_, drivers := testDrivers(t)
	for header, want := range map[string]UserAgent{
		auerswaldTestAgent:                          {Model: "D210", Firmware: "2.12.0", MAC: macFor("auerswald")},
		"FONtevo COMfortel D110/2.10.4":             {Model: "D110", Firmware: "2.10.4"},
		"Dalvik/2.1.0 (Linux; U; Android 9; D-210)": {},
	} {
		got, ok := drivers["auerswald"].ParseUserAgent(header)
		if ok != (want.Model != "") || got != want {
			t.Errorf("%q: %+v (%t), want %+v", header, got, ok, want)
		}
	}
}

var _ = readsFirmwareSettings("auerswald", func(t *testing.T, body []byte) []string {
	// Element paths below the configuration, attributes as @name
	var root xmlNode
	if err := xml.Unmarshal(body, &root); err != nil {
		t.Fatal(err)
	}
	var out []string
	var walk func(n xmlNode, path string)
	walk = func(n xmlNode, path string) {
		for _, a := range n.Attrs {
			out = append(out, path+"/@"+a.Name.Local)
		}
		for _, c := range n.Children {
			walk(c, strings.TrimPrefix(path+"/"+c.XMLName.Local, "/"))
		}
	}
	for _, c := range root.Children {
		walk(c, c.XMLName.Local)
		out = append(out, c.XMLName.Local)
	}
	return out
})
