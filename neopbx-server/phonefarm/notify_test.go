package phonefarm

import "testing"

func TestNotificationBodies(t *testing.T) {
	mwi := Notification{Body: []byte("Messages-Waiting: no\r\nMessage-Account: sip:100@example.com\r\nVoice-Message: 0/3 (0/0)\r\n")}
	if w, n, o, ok := mwi.MessagesWaiting(); !ok || w || n != 0 || o != 3 {
		t.Errorf("message summary read as %v %d/%d ok %v", w, n, o, ok)
	}
	if _, _, _, ok := (Notification{Body: []byte("nothing")}).MessagesWaiting(); ok {
		t.Error("a body without Messages-Waiting reads as a summary")
	}

	dialog := Notification{Body: []byte(`<?xml version="1.0"?>
<dialog-info xmlns="urn:ietf:params:xml:ns:dialog-info" version="3" state="full" entity="sip:100@example.com">
 <dialog id="abc" direction="recipient"><state>early</state></dialog>
</dialog-info>`)}
	if got := dialog.DialogState(); got != "early" {
		t.Errorf("dialog state %q, want early", got)
	}
	idle := Notification{Body: []byte(`<dialog-info xmlns="urn:ietf:params:xml:ns:dialog-info" version="4" state="full" entity="sip:100@example.com"/>`)}
	if got := idle.DialogState(); got != "" {
		t.Errorf("dialog state of an idle extension %q, want empty", got)
	}

	pidf := Notification{Body: []byte(`<presence xmlns="urn:ietf:params:xml:ns:pidf" entity="sip:100@example.com">
 <tuple id="t1"><status><basic>closed</basic></status></tuple></presence>`)}
	if got := pidf.PresenceBasic(); got != "closed" {
		t.Errorf("presence %q, want closed", got)
	}
}
