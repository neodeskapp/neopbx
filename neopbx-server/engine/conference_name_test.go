package engine

import (
	"strings"
	"testing"
	"time"
)

// A caller who leaves a room while recording their name (hangs up, or is
// a fax machine that fax detection takes) leaves no name behind: the
// recording is discarded with its file (#1491).
func TestANameTheCallerLeftDuringIsDiscarded(t *testing.T) {
	room := openRoom()
	room.Announce = AnnounceNames
	w := newConfWorld(t, room, [2]string{}, true)
	w.a1.Dial("800")
	w.advance(5 * time.Second)
	if !w.ast.Did("record neopbx-conference/r1-") {
		t.Fatalf("no name recorded: %v", w.ast.Actions())
	}
	w.a1.HangUp()
	w.settle()
	for _, name := range w.ast.Stored() {
		if strings.HasPrefix(name, "neopbx-conference/") {
			t.Fatalf("the name of a caller who left stays: %v", w.ast.Stored())
		}
	}
}
