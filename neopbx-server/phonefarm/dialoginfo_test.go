package phonefarm

import (
	"testing"
)

// The bodies below have the shape Asterisk 24's dialog-info and PIDF
// generators write (res_pjsip_dialog_info_body_generator.c,
// res_pjsip_pidf_body_generator.c, res_pjsip_pidf_digium_body_supplement.c).

func TestDialogInfoOfARingingExtension(t *testing.T) {
	n := Notification{Body: []byte(`<?xml version="1.0" encoding="UTF-8"?>
<dialog-info xmlns="urn:ietf:params:xml:ns:dialog-info" version="4" state="full" entity="sip:202@192.0.2.10">
 <dialog id="202" direction="recipient">
  <remote>
   <identity display="Alice">sip:201@192.0.2.10</identity>
   <target uri="sip:201@192.0.2.10"/>
  </remote>
  <local>
   <identity display="Bob">sip:202@192.0.2.10</identity>
   <target uri="sip:202@192.0.2.10"/>
  </local>
  <state>early</state>
 </dialog>
</dialog-info>`)}
	d, ok := n.Dialog()
	if !ok || d.Version != 4 || d.State != "early" || d.Direction != "recipient" || d.Remote != "sip:201@192.0.2.10" || d.RemoteName != "Alice" || d.OnHold {
		t.Fatalf("read %+v (ok %v)", d, ok)
	}
}

func TestDialogInfoOfAHeldCall(t *testing.T) {
	n := Notification{Body: []byte(`<dialog-info xmlns="urn:ietf:params:xml:ns:dialog-info" version="7" state="full" entity="sip:202@192.0.2.10">
 <dialog id="202"><state>confirmed</state>
  <local><target uri="sip:202@192.0.2.10"><param pname="+sip.rendering" pvalue="no"/></target></local>
 </dialog></dialog-info>`)}
	d, ok := n.Dialog()
	if !ok || d.State != "confirmed" || !d.OnHold || d.Direction != "" {
		t.Fatalf("read %+v (ok %v)", d, ok)
	}
	if _, ok := (Notification{Body: []byte("Messages-Waiting: no\r\n")}).Dialog(); ok {
		t.Error("a message summary reads as dialog-info")
	}
}

func TestPresenceWithDigiumsPart(t *testing.T) {
	n := Notification{Body: []byte(`<?xml version="1.0" encoding="UTF-8"?>
<presence entity="sip:202@192.0.2.10" xmlns="urn:ietf:params:xml:ns:pidf" xmlns:pp="urn:ietf:params:xml:ns:pidf:person" xmlns:es="urn:ietf:params:xml:ns:pidf:rpid:status:rpid-status" xmlns:ep="urn:ietf:params:xml:ns:pidf:rpid:rpid-person">
 <note>Ready</note>
 <tuple id="202"><status><basic>open</basic></status><contact priority="1">sip:202@192.0.2.10</contact></tuple>
 <tuple id="digium-presence"><status><digium_presence type="away" subtype="lunch">Back at one</digium_presence></status></tuple>
</presence>`)}
	p, ok := n.Presence()
	if !ok || p.Basic != "open" || p.Note != "Ready" || p.Activity != "away" || p.Subtype != "lunch" || p.Message != "Back at one" {
		t.Fatalf("read %+v (ok %v)", p, ok)
	}
}
