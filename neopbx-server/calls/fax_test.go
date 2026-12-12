//go:build calls

package calls_test

import (
	"context"
	"fmt"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/astconf"
	"github.com/neodeskapp/neopbx/neopbx-server/calls"
	"github.com/neodeskapp/neopbx/neopbx-server/calls/sandbox"
	"github.com/neodeskapp/neopbx/neopbx-server/carriersim"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/fax/document"
)

// Faxes between NeoPBX and the carrier simulator's fax peer, over T.38 and
// as audio (G.711), in both directions. Each test sends a known page and
// checks that the page that arrives is the same, pixel for pixel. The
// files an upload refuses are covered without Asterisk, in fax/document
// and console (TestUploadsThatAreNoDocumentAreRefused,
// TestUploadsThatAreNoDocumentLeaveNothingBehind).

// testPage is the page the tests send: a frame, boxes of every size and
// lines of "text", at the fine resolution.
func testPage(t *testing.T) (*document.Page, []byte) {
	t.Helper()
	p := document.NewPage(document.FaxWidth, document.A4Rows(document.FineYRes), document.FaxXRes, document.FineYRes)
	for x := 150; x < document.FaxWidth-150; x++ {
		for _, y := range []int{150, 151, p.Height - 150} {
			p.Set(x, y)
		}
	}
	for i := 0; i < 12; i++ {
		size := 10 + i*12
		for y := 300 + i*40; y < 300+i*40+size/4; y++ {
			for x := 200 + i*90; x < 200+i*90+size; x++ {
				p.Set(x, y)
			}
		}
	}
	for line := 0; line < 30; line++ {
		y := 900 + line*30
		for x := 200; x < 1500; x++ {
			if (x/7+line)%5 != 0 && (x/40)%6 != 0 {
				for dy := 0; dy < 12; dy++ {
					if (x+dy)%3 != 0 {
						p.Set(x, y+dy)
					}
				}
			}
		}
	}
	data, err := document.WriteTIFF([]*document.Page{p})
	if err != nil {
		t.Fatal(err)
	}
	return p, data
}

// samePage fails the test unless the received TIFF holds the page under
// the header line the sending fax machine prints (TSI and page number).
// Every row of the page must arrive as it was sent; below it the page may
// only be white, because a receiver may cut or pad the white end.
func samePage(t *testing.T, want *document.Page, got []byte) {
	t.Helper()
	samePages(t, []*document.Page{want}, got)
}

// samePages is samePage for every page of a fax, in order.
func samePages(t *testing.T, want []*document.Page, got []byte) {
	t.Helper()
	var pages []*document.Page
	info, err := document.ReadTIFF(got, document.ReceiveLimits, func(p *document.Page) error { pages = append(pages, p); return nil })
	if err != nil {
		t.Fatalf("the received TIFF does not read: %v", err)
	}
	if len(pages) != len(want) || info.BadRows != 0 {
		t.Fatalf("%d pages, want %d; %d bad rows", len(pages), len(want), info.BadRows)
	}
	for i := range want {
		if msg := pageDiffers(want[i], pages[i]); msg != "" {
			t.Fatalf("page %d: %s", i+1, msg)
		}
	}
}

// pageDiffers says how a received page differs from the one sent, "" when it does not.
func pageDiffers(want, p *document.Page) string {
	if p.Width != want.Width {
		return fmt.Sprintf("width %d, want %d", p.Width, want.Width)
	}
	white := func(row []byte) bool {
		for _, b := range row {
			if b != 0 {
				return false
			}
		}
		return true
	}
	// The header is a band of rows at the top; the page follows it.
	best, bestDiff := -1, -1
	for offset := 0; offset <= 80 && offset < p.Height; offset++ {
		diff := 0
		for y := 0; y < want.Height; y++ {
			if offset+y >= p.Height {
				if !white(want.Row(y)) {
					diff++
				}
				continue
			}
			if string(p.Row(offset+y)) != string(want.Row(y)) {
				diff++
			}
		}
		for y := offset + want.Height; y < p.Height; y++ {
			if !white(p.Row(y)) {
				diff++
			}
		}
		if bestDiff < 0 || diff < bestDiff {
			best, bestDiff = offset, diff
		}
	}
	if bestDiff != 0 {
		return fmt.Sprintf("%d rows of the page differ at best (header of %d rows, height %d, sent %d)", bestDiff, best, p.Height, want.Height)
	}
	header := false
	for y := 0; y < best; y++ {
		header = header || !white(p.Row(y))
	}
	if !header {
		return fmt.Sprintf("no header line above the page (offset %d)", best)
	}
	return ""
}

// faxSetup is the routing of the simulator with one DID for the fax box
// "box1", T.38 on NeoPBX's address trunk or not, and a resolver whose
// results the test reads.
func faxSetup(t38 bool, results chan engine.FaxResult, change func(r *engine.Routing)) calls.Setup {
	return calls.Setup{
		Extensions: []calls.Extension{{ID: "alice", Number: "201", Name: "Alice Example", DepartmentID: "d1",
			OutboundCallerID: carriersim.AddressDID(1), Devices: []calls.Device{{ID: "a1"}}}},
		Carrier: &carriersim.Options{},
		Routing: func(p *calls.PBX) *engine.Routing {
			r := calls.SimRouting(p, nil)
			r.DIDs[carriersim.AddressDID(5)] = engine.DID{Number: carriersim.AddressDID(5), TrunkID: calls.TrunkAddress, DepartmentID: "d1",
				Destination: engine.Ref{Kind: engine.DestinationFax, ID: "box1"}}
			if change != nil {
				change(r)
			}
			return r
		},
		Extend: func(p *calls.PBX, dests *engine.Destinations, dir engine.Directory) engine.Directory {
			dests.Register(engine.DestinationFax, engine.ResolverFunc(func(c *engine.Call, ref engine.Ref) (engine.Application, error) {
				return engine.NewFaxReceive(engine.FaxReceiveSpec{
					File:     "/var/spool/asterisk/fax-in-" + c.ID + ".tif",
					Settings: engine.FaxSettings{ECM: true, StationID: "+49 30 5550105", MaxDuration: 5 * time.Minute},
					Done:     func(r engine.FaxResult) { results <- r },
				}), nil
			}))
			return dir
		},
		Configure: func(p *calls.PBX, cfg *astconf.Config) error {
			cfg.Fax.Enabled = true
			for i := range cfg.Trunks {
				cfg.Trunks[i].T38 = t38
			}
			return nil
		},
	}
}

// faxContext is long enough for a page at the slowest speed on a busy
// machine.
func faxContext(t *testing.T) context.Context {
	ctx, cancel := context.WithTimeout(context.Background(), 4*time.Minute)
	t.Cleanup(cancel)
	return ctx
}

func waitResult(t *testing.T, ctx context.Context, results chan engine.FaxResult) engine.FaxResult {
	t.Helper()
	select {
	case r := <-results:
		return r
	case <-ctx.Done():
		t.Fatal("no fax result")
	}
	return engine.FaxResult{}
}

func receive(t *testing.T, t38 bool) {
	t.Parallel()
	results := make(chan engine.FaxResult, 1)
	pbx := calls.Start(t, faxSetup(t38, results, nil))
	ctx := faxContext(t)
	page, tiff := testPage(t)
	key, err := pbx.Carrier.SendFax(ctx, carriersim.FaxRequest{Trunk: carriersim.Address, To: carriersim.AddressDID(5),
		From: "+49305557001", Pages: tiff, AudioOnly: !t38})
	must(t, err)
	r := waitResult(t, ctx, results)
	if !r.Success || r.Pages != 1 || r.T38 != t38 || r.Error != "" {
		t.Fatalf("result %+v", r)
	}
	sent, err := pbx.Carrier.WaitRecord(ctx, func(rec carriersim.Record) bool { return rec.Key == key && rec.Fax != nil })
	must(t, err)
	if sent.Fax.Status != "SUCCESS" {
		t.Fatalf("the simulator says %+v", sent.Fax)
	}
	got, err := sandbox.ReadBinary(ctx, pbx.Asterisk, "/var/spool/asterisk/fax-in-"+r.CallID+".tif")
	must(t, err)
	samePage(t, page, got)
	rec, err := pbx.WaitEnded(ctx, r.CallID)
	must(t, err)
	last := rec.Segments[len(rec.Segments)-1]
	if rec.Outcome != engine.OutcomeAnswered || last.Kind != engine.SegmentFax || last.Result != "fax_done" {
		t.Fatalf("record %+v", rec)
	}
	pbx.AssertIdle(ctx)
}

func TestAFaxFromOutsideArrivesIntactOverT38(t *testing.T) { receive(t, true) }
func TestAFaxFromOutsideArrivesIntactAsAudio(t *testing.T) { receive(t, false) }

func send(t *testing.T, t38 bool) {
	t.Parallel()
	results := make(chan engine.FaxResult, 1)
	pbx := calls.Start(t, faxSetup(t38, results, nil))
	ctx := faxContext(t)
	page, tiff := testPage(t)
	must(t, pbx.Asterisk.Put(ctx, sandbox.Upload{Dir: "/var/lib", Files: map[string][]byte{"neopbx-fax/out.tif": tiff}}))
	to := carriersim.FaxNumber(1)
	if !t38 {
		to = carriersim.AudioFaxNumber(1)
	}
	id, err := pbx.Engine().SendFax(ctx, engine.FaxSendRequest{
		ExtensionID: "alice", Number: carriersim.National(to), File: "/var/lib/neopbx-fax/out.tif",
		Settings: engine.FaxSettings{ECM: true, StationID: "+49 30 5550101", Header: "NeoPBX call test", MaxDuration: 5 * time.Minute},
		Done:     func(r engine.FaxResult) { results <- r },
	})
	must(t, err)
	r := waitResult(t, ctx, results)
	if !r.Success || r.Pages != 1 || r.T38 != t38 || r.CallID != id || r.TrunkID != calls.TrunkAddress {
		t.Fatalf("result %+v", r)
	}
	// The simulator records the number as NeoPBX dialled it: nationally,
	// as the trunk's dial format says.
	got, err := pbx.Carrier.WaitRecord(ctx, func(rec carriersim.Record) bool { return rec.Number == carriersim.National(to) && rec.Fax != nil })
	must(t, err)
	if got.Fax.Status != "SUCCESS" || got.Fax.Pages != 1 || got.CallerNumber != carriersim.AddressDID(1) {
		t.Fatalf("the simulator received %+v", got)
	}
	if want := map[bool]string{true: "T38", false: "audio"}[t38]; got.Fax.Mode != want {
		t.Fatalf("mode %q, want %q", got.Fax.Mode, want)
	}
	data, err := pbx.Carrier.ReadFile(ctx, got.Fax.File)
	must(t, err)
	samePage(t, page, data)
	if _, err := pbx.WaitEnded(ctx, id); err != nil {
		t.Fatal(err)
	}
	pbx.AssertIdle(ctx)
}

func TestAFaxToOutsideArrivesIntactOverT38(t *testing.T) { send(t, true) }
func TestAFaxToOutsideArrivesIntactAsAudio(t *testing.T) { send(t, false) }

// One number for voice and fax: the extension rings at once, and the fax
// machine's calling tone sends the call to the fax box. A slow call test:
// TestAFaxStopsTheRingingPhoneAndLandsInTheBox proves the same on every
// pull request (#1465).
func TestFaxDetectionTakesAFaxOnAVoiceNumber(t *testing.T) {
	slowCallTests(t)
	t.Parallel()
	results := make(chan engine.FaxResult, 1)
	pbx := calls.Start(t, faxSetup(false, results, func(r *engine.Routing) {
		r.DIDs[carriersim.AddressDID(6)] = engine.DID{Number: carriersim.AddressDID(6), TrunkID: calls.TrunkAddress, DepartmentID: "d1",
			Destination: engine.Ref{Kind: engine.DestinationExtension, ID: "alice"},
			FaxDetect:   engine.Ref{Kind: engine.DestinationFax, ID: "box1"}, FaxDetectSeconds: 8}
	}))
	ctx := faxContext(t)
	page, tiff := testPage(t)
	_, err := pbx.Carrier.SendFax(ctx, carriersim.FaxRequest{Trunk: carriersim.Address, To: carriersim.AddressDID(6),
		From: "+49305557002", Pages: tiff, AudioOnly: true})
	must(t, err)
	r := waitResult(t, ctx, results)
	if !r.Success || r.Pages != 1 {
		t.Fatalf("result %+v", r)
	}
	got, err := sandbox.ReadBinary(ctx, pbx.Asterisk, "/var/spool/asterisk/fax-in-"+r.CallID+".tif")
	must(t, err)
	samePage(t, page, got)
	rec, err := pbx.WaitEnded(ctx, r.CallID)
	must(t, err)
	// Alice's phone rang at once and stopped as answered elsewhere when
	// the fax machine was heard, so it shows no missed call.
	for _, l := range rec.Legs {
		if l.DeviceID == "a1" && l.Result != engine.LegAnsweredElsewhere {
			t.Fatalf("Alice's phone ended %q for a fax: %+v", l.Result, rec.Legs)
		}
	}
	pbx.AssertIdle(ctx)
}

// lineDetect gives the address trunk fax detection for calls that match
// no DID, with Alice as its default destination: the setup of a line whose
// provider sends only the direct-dial digits (#1308).
func lineDetect(r *engine.Routing) {
	t := r.Trunks[calls.TrunkAddress]
	t.Default = engine.Ref{Kind: engine.DestinationExtension, ID: "alice"}
	t.FaxDetect = engine.Ref{Kind: engine.DestinationFax, ID: "box1"}
	t.FaxDetectSeconds = 4
	r.Trunks[calls.TrunkAddress] = t
}

// A fax to a line by its direct-dial digits matches no DID: the line's
// detection hears the calling tone and the page arrives in the box, and
// Alice, the line's default destination, stops ringing.
func TestLineDetectionTakesAFaxSentToDigitsOnly(t *testing.T) {
	t.Parallel()
	results := make(chan engine.FaxResult, 1)
	pbx := calls.Start(t, faxSetup(false, results, lineDetect))
	ctx := faxContext(t)
	page, tiff := testPage(t)
	_, err := pbx.Carrier.SendFax(ctx, carriersim.FaxRequest{Trunk: carriersim.Address, To: "417", From: "+49305557002", Pages: tiff, AudioOnly: true})
	must(t, err)
	r := waitResult(t, ctx, results)
	if !r.Success || r.Pages != 1 {
		t.Fatalf("result %+v", r)
	}
	got, err := sandbox.ReadBinary(ctx, pbx.Asterisk, "/var/spool/asterisk/fax-in-"+r.CallID+".tif")
	must(t, err)
	samePage(t, page, got)
	rec, err := pbx.WaitEnded(ctx, r.CallID)
	must(t, err)
	if rec.DID != "417" || rec.TrunkID != calls.TrunkAddress {
		t.Errorf("record %+v", rec)
	}
	// Alice's phone rang at once and stopped as answered elsewhere when
	// the fax machine was heard, so it shows no missed call.
	for _, l := range rec.Legs {
		if l.DeviceID == "a1" && l.Result != engine.LegAnsweredElsewhere {
			t.Fatalf("Alice's phone ended %q for a fax: %+v", l.Result, rec.Legs)
		}
	}
	pbx.AssertIdle(ctx)
}

// A voice call to the same line by digits only is listened to and rings
// the line's default destination at once.
func TestLineDetectionSendsAVoiceCallToDigitsOnlyToTheDefault(t *testing.T) {
	t.Parallel()
	results := make(chan engine.FaxResult, 1)
	pbx := calls.Start(t, faxSetup(false, results, lineDetect))
	ctx := faxContext(t)
	a1 := pbx.Phone("a1")
	tone := carriersim.EmergencyTone
	started := time.Now()
	key, err := pbx.Carrier.Call(ctx, carriersim.CallRequest{Trunk: carriersim.Address, To: "418",
		From: carriersim.National(carriersim.PhoneNumber(42)), Name: "Outside Caller", Tone: tone})
	must(t, err)
	in, err := a1.WaitCall(ctx)
	must(t, err)
	if waited := time.Since(started); waited >= 4*time.Second {
		t.Errorf("Alice rang after %s: the listening held the call up", waited)
	}
	must(t, in.Answer(ctx))
	must(t, in.HearsOnly(ctx, tone))
	must(t, in.Hangup(ctx))
	rec, err := pbx.Carrier.WaitRecord(ctx, func(r carriersim.Record) bool { return r.Key == key && r.Ended() })
	must(t, err)
	if !rec.Answered() {
		t.Errorf("record %+v", rec)
	}
	select {
	case r := <-results:
		t.Fatalf("a fax result for a voice call: %+v", r)
	default:
	}
	pbx.AssertIdle(ctx)
}
