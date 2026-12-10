//go:build calls

package provisioning

import (
	"net"
	"net/http"
	"strings"
	"testing"
)

// TestAnAudiocodesPhoneProvisionsAndRegisters walks a 445HD on the MAC
// path: <mac>.cfg with its static provisioning URL, then its own file,
// registration and a call with what line 0 holds.
func TestAnAudiocodesPhoneProvisionsAndRegisters(t *testing.T) {
	t.Parallel()
	e := startE2E(t)
	mac := macFor("audiocodes")
	e.env.phone(mac, "audiocodes-445hd", "a1")
	base, err := e.env.svc.MACURL(e.env.set)
	must(t, err)
	phone := e.phone(strings.Replace(audiocodesTestAgent, "00:00:5e:00:53:c0", FormatMAC(mac), 1), nil)
	code, body := phone.fetch(base + mac + ".cfg")
	if code != http.StatusOK {
		t.Fatalf("the MAC file: %d", code)
	}
	boot, _ := audiocodesParameters(t, []byte(body))
	code, body = phone.fetch(one(t, boot, "provisioning/configuration/url"))
	if code != http.StatusOK {
		t.Fatalf("the phone's own file: %d", code)
	}
	p, _ := audiocodesParameters(t, []byte(body))
	if got := one(t, p, "voip/signalling/sip/transport_protocol"); got != "UDP" {
		t.Fatalf("transport %s", got)
	}
	alice := e.register(one(t, p, "voip/line/0/auth_name"), one(t, p, "voip/line/0/auth_password"),
		net.JoinHostPort(one(t, p, "voip/signalling/sip/proxy_address"), one(t, p, "voip/signalling/sip/proxy_port")))
	e.callBob(alice)
	must(t, alice.Unregister(e.pbx.Context()))
}
