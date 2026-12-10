//go:build calls

package provisioning

import (
	"net/http"
	"strings"
	"testing"
)

// TestAnAlgoPagingAdapterProvisionsAndRegisters walks an 8301 from the MAC
// path to its own folder; its page extension registers through Asterisk
// and calls.
func TestAnAlgoPagingAdapterProvisionsAndRegisters(t *testing.T) {
	t.Parallel()
	e := startE2E(t)
	mac := macFor("algo")
	e.env.phone(mac, "algo-8301", "a1")
	macPath, err := e.env.svc.MACURL(e.env.set)
	must(t, err)
	unit := e.phone("Algo 8301 5.5", nil)
	file := "algom" + strings.ToUpper(mac) + ".conf"
	status, body := unit.fetch(macPath + file)
	if status != http.StatusOK {
		t.Fatalf("the MAC file: HTTP %d", status)
	}
	boot, _ := algoParameters(t, []byte(body))
	own := "https://" + one(t, boot, "prov.server.static") + "/" + one(t, boot, "prov.download.cfgpath") + "/" + file
	status, body = unit.fetch(own)
	if status != http.StatusOK {
		t.Fatalf("the own file at %s: HTTP %d", own, status)
	}
	s, _ := algoParameters(t, []byte(body))
	if one(t, s, "sip.transp") != "udp" {
		t.Fatalf("transport %s", one(t, s, "sip.transp"))
	}
	alice := e.register(one(t, s, "sip.u1.user"), one(t, s, "sip.u1.pwd"), one(t, s, "sip.proxy"))
	e.callBob(alice)
	must(t, alice.Unregister(e.pbx.Context()))
}
