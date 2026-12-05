package sandbox

import (
	"bytes"
	"encoding/binary"
	"math"
	"strings"
	"testing"
	"time"
)

const routesWithout = `Iface	Destination	Gateway 	Flags	RefCnt	Use	Metric	Mask		MTU	Window	IRTT
eth0	0020A8C0	00000000	0001	0	0	0	00F0FFFF	0	0	0
`

const routesWith = routesWithout + `eth0	00000000	0120A8C0	0003	0	0	0	00000000	0	0	0
`

func TestCheckNoDefaultRoute(t *testing.T) {
	if err := CheckNoDefaultRoute(routesWithout); err != nil {
		t.Errorf("a network route alone: %v", err)
	}
	if err := CheckNoDefaultRoute(routesWith); err == nil || !strings.Contains(err.Error(), "default route through eth0") {
		t.Errorf("a default route: %v", err)
	}
	if err := CheckNoDefaultRoute("garbage"); err == nil {
		t.Error("an unreadable table passed")
	}
}

func TestWritableDirsNamesOutputFolders(t *testing.T) {
	t.Setenv("GOCOVERDIR", "")
	got := writableDirs([]string{"-test.v=true", "-test.outputdir=/tmp/out", "-test.gocoverdir=/tmp/cover", "-test.outputdir=relative"})
	if strings.Join(got, ",") != "/tmp/out,/tmp/cover" {
		t.Errorf("dirs %v", got)
	}
}

func TestProblemLinesFindsWarningsAndErrors(t *testing.T) {
	log := "[t] NOTICE[1]: x\n[t] WARNING[2]: y\n[t] ERROR[3]: z\nAsterisk Ready.\n"
	if got := ProblemLines(log); len(got) != 2 || !strings.Contains(got[0], "y") || !strings.Contains(got[1], "z") {
		t.Errorf("problems %q", got)
	}
}

// Seen in a call test on a busy machine: a trunk's first request went out
// while res_pjsip_session was still loading.
func TestProblemLinesSkipStartupRaces(t *testing.T) {
	log := `[2026-12-05T04:01:52.833Z] WARNING[7]: pjproject: <?>: 	        sip_endpoint.c Warning: Module "mod-invite" registered during operation. Enable PJSIP_SAFE_MODULE to prevent race condition.` + "\n" +
		"[2026-12-05T04:01:52.900Z] WARNING[7]: res_pjsip.c: something else\n"
	if got := ProblemLines(log); len(got) != 1 || !strings.Contains(got[0], "something else") {
		t.Errorf("problems %q", got)
	}
}

func TestToneWAVHoldsTheTone(t *testing.T) {
	wav := ToneWAV([]float64{1000}, 100*time.Millisecond)
	if string(wav[:4]) != "RIFF" || string(wav[8:16]) != "WAVEfmt " || string(wav[36:40]) != "data" {
		t.Fatal("not a WAV header")
	}
	if rate := binary.LittleEndian.Uint32(wav[24:28]); rate != 8000 {
		t.Errorf("rate %d", rate)
	}
	samples := make([]int16, binary.LittleEndian.Uint32(wav[40:44])/2)
	if err := binary.Read(bytes.NewReader(wav[44:]), binary.LittleEndian, samples); err != nil {
		t.Fatal(err)
	}
	if len(samples) != 800 {
		t.Fatalf("%d samples", len(samples))
	}
	// 1000 Hz at 8 kHz: one cycle every 8 samples, peak near a quarter of
	// full scale.
	peak := 0.0
	for _, s := range samples {
		peak = math.Max(peak, math.Abs(float64(s)))
	}
	if peak < 0.24*math.MaxInt16 || peak > 0.26*math.MaxInt16 {
		t.Errorf("peak %v", peak)
	}
	if samples[0] != 0 || samples[2] <= 0 || samples[6] >= 0 || samples[8] != samples[0] {
		t.Errorf("not a 1000 Hz sine: %v", samples[:9])
	}
}
