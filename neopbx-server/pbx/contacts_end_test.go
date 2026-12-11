package pbx

import (
	"reflect"
	"strings"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
)

// registrarDump is what "database show registrar/contact" prints for two
// contacts of dev-17, one of dev-170 and one of dev-18.
const registrarDump = `/registrar/contact/dev-17;@0a1b2c3d4e5f60718293a4b5c6d7e8f9: {"uri":"sip:dev-17@192.0.2.10:5060","expiration_time":"1765440000"}
/registrar/contact/dev-17;@ffeeddccbbaa99887766554433221100: {"uri":"sip:dev-17@192.0.2.11:5060","expiration_time":"1765440000"}
/registrar/contact/dev-170;@0123456789abcdef0123456789abcdef: {"uri":"sip:dev-170@192.0.2.12:5060","expiration_time":"1765440000"}
/registrar/contact/dev-18;@00112233445566778899aabbccddeeff: {"uri":"sip:dev-18@192.0.2.13:5060","expiration_time":"1765440000"}
4 results found.
`

func TestContactKeysPicksTheEndpointsOwn(t *testing.T) {
	got := ContactKeys(registrarDump, []string{"dev-17"})
	want := []string{"dev-17;@0a1b2c3d4e5f60718293a4b5c6d7e8f9", "dev-17;@ffeeddccbbaa99887766554433221100"}
	if !reflect.DeepEqual(got, want) {
		t.Errorf("keys of dev-17: %v", got)
	}
	// A line that is no key NeoPBX's names make is never picked
	if got := ContactKeys("/registrar/contact/dev-17;@zz; reboot: {}\n", []string{"dev-17"}); len(got) != 0 {
		t.Errorf("a key with other characters: %v", got)
	}
}

// TestEndedLoginsLoseTheirContactsAfterTheReload (#1382): the contacts of
// an endpoint whose SIP login ended are deleted from Asterisk's database
// only after the apply that reloaded PJSIP with the new password, and only
// that endpoint's; an apply whose reload fails keeps them for the next.
func TestEndedLoginsLoseTheirContactsAfterTheReload(t *testing.T) {
	h := newHarness(t)
	h.control.reply = func(cmd string) string {
		switch {
		case cmd == "database show registrar/contact":
			return registrarDump
		case strings.HasPrefix(cmd, "database del "):
			return "Database entry removed.\n"
		}
		return ""
	}
	h.start()
	h.connect(time.Now())
	dels := func() []string {
		var out []string
		for _, c := range h.control.got() {
			if strings.HasPrefix(c, "database ") {
				out = append(out, c)
			}
		}
		return out
	}

	// The reload fails: the contacts stay
	h.link.mu.Lock()
	h.link.reloadErr["res_rtp_asterisk.so"] = &asterisk.Error{Op: "reload module", Kind: asterisk.ErrFailed, Status: 409}
	h.link.mu.Unlock()
	h.svc.EndLogins("dev-17")
	h.change(func(m *Model) { m.Asterisk.System.RTPPortEnd = 11999 })
	if got := dels(); len(got) != 0 {
		t.Fatalf("a failed apply touched the contacts: %v", got)
	}

	// The next apply reloads: dev-17's two contacts go, nobody else's
	h.link.mu.Lock()
	delete(h.link.reloadErr, "res_rtp_asterisk.so")
	h.link.mu.Unlock()
	h.change(func(m *Model) { m.Asterisk.System.RTPPortEnd = 11998 })
	want := []string{
		"database show registrar/contact",
		"database del registrar/contact dev-17;@0a1b2c3d4e5f60718293a4b5c6d7e8f9",
		"database del registrar/contact dev-17;@ffeeddccbbaa99887766554433221100",
	}
	if got := dels(); !reflect.DeepEqual(got, want) {
		t.Errorf("after the reload: %v", got)
	}

	// Done once: a later apply leaves the database alone
	h.change(func(m *Model) { m.Asterisk.System.RTPPortEnd = 11997 })
	if got := dels(); len(got) != len(want) {
		t.Errorf("a later apply: %v", got)
	}
}
