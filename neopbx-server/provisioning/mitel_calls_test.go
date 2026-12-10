//go:build calls

package provisioning

import (
	"net"
	"net/http"
	"strconv"
	"strings"
	"testing"
)

// TestAMitelPhoneProvisionsAndRegisters walks a 6930 on the MAC path:
// startup.cfg and 6930.cfg, then <MAC>.cfg with its own folder, the same
// files there, registration and a call with what line 1 holds.
func TestAMitelPhoneProvisionsAndRegisters(t *testing.T) {
	t.Parallel()
	e := startE2E(t)
	mac := macFor("mitel")
	e.env.phone(mac, "mitel-6930", "a1")
	base, err := e.env.svc.MACURL(e.env.set)
	must(t, err)
	phone := e.phone(strings.Replace(mitelTestAgent, "00:00:5e:00:53:b0", FormatMAC(mac), 1), nil)
	for _, name := range []string{"startup.cfg", "6930.cfg"} {
		if code, _ := phone.fetch(base + name); code != http.StatusOK {
			t.Fatalf("%s on the MAC path: %d", name, code)
		}
	}
	file := strings.ToUpper(mac) + ".cfg"
	code, body := phone.fetch(base + file)
	if code != http.StatusOK {
		t.Fatalf("the MAC file: %d", code)
	}
	boot, _ := mitelParameters(t, []byte(body))
	port, _ := strconv.Atoi(one(t, boot, "https port"))
	folder := "https://" + net.JoinHostPort(one(t, boot, "https server"), strconv.Itoa(port)) + "/" + one(t, boot, "https path") + "/"
	if !strings.HasPrefix(folder, strings.SplitN(base, "/provisioning/", 2)[0]+"/") {
		t.Fatalf("the MAC file points to %s, not to this server (%s)", folder, base)
	}
	for _, name := range []string{"startup.cfg", "6930.cfg"} {
		if code, _ := phone.fetch(folder + name); code != http.StatusOK {
			t.Fatalf("%s in the phone's folder: %d", name, code)
		}
	}
	code, body = phone.fetch(folder + file)
	if code != http.StatusOK {
		t.Fatalf("the phone's own file: %d", code)
	}
	p, _ := mitelParameters(t, []byte(body))
	if got := one(t, p, "sip transport protocol"); got != "1" {
		t.Fatalf("transport %s", got)
	}
	alice := e.register(one(t, p, "sip line1 auth name"), one(t, p, "sip line1 password"), net.JoinHostPort(one(t, p, "sip line1 registrar ip"), one(t, p, "sip line1 registrar port")))
	e.callBob(alice)
	must(t, alice.Unregister(e.pbx.Context()))
}
