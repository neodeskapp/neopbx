//go:build calls

package provisioning

import (
	"net/http"
	"strings"
	"testing"
)

// TestAMediatrixUnitProvisionsAndRegisters walks a 4102S from DHCP option
// 66 (the MAC path) to its own folder: the MAC file names the folder and
// the file, the unit fetches it with its MAC address in the User-Agent,
// and port 1 registers through Asterisk and calls.
func TestAMediatrixUnitProvisionsAndRegisters(t *testing.T) {
	t.Parallel()
	e := startE2E(t)
	mac := macFor("mediatrix")
	e.env.phone(mac, "mediatrix-4102s", "a1")
	macPath, err := e.env.svc.MACURL(e.env.set)
	must(t, err)
	first := e.phone("Mediatrix 4102S/v50.4.2941 4102-MX-D2000-54", nil)
	status, body := first.fetch(macPath + "mediatrix-" + mac + ".cfg")
	if status != http.StatusOK {
		t.Fatalf("the MAC file: HTTP %d", status)
	}
	boot, _ := mediatrixScript(t, []byte(body))
	own := "https://" + one(t, boot, "Conf.ScriptsTransferSrvHostname") + "/" + one(t, boot, "Conf.ScriptsLocation") + "/" +
		strings.ReplaceAll(one(t, boot, "Conf.ScriptSpecificFileName"), "%mac%", mac)
	unit := e.phone("Mediatrix 4102S/v50.4.2941 4102-MX-D2000-54 "+mac, nil)
	status, body = unit.fetch(own)
	if status != http.StatusOK {
		t.Fatalf("the unit's own file at %s: HTTP %d", own, status)
	}
	s, _ := mediatrixScript(t, []byte(body))
	if one(t, s, "SipEp.TransportConfig[GatewayName=default].UdpEnable") != "Enable" {
		t.Fatal("UDP is off")
	}
	alice := e.register(one(t, s, "SipEp.UserAgent[EpId=Phone-Fax1].Username"), one(t, s, "SipEp.Authentication[Index=1].Password"),
		one(t, s, "SipEp.DefaultStaticRegistrarServerHost"))
	e.callBob(alice)
	must(t, alice.Unregister(e.pbx.Context()))
}
