package discord

import (
	"math"
	"testing"
)

// toneOpus encodes n 20 ms frames of a tone the way a Discord client
// sends them: 48 kHz stereo Opus.
func toneOpus(t *testing.T, hz float64, n int) [][]byte {
	t.Helper()
	enc, err := newEncoder()
	if err != nil {
		t.Fatal(err)
	}
	pcm := make([]int16, FrameLen*2)
	var out [][]byte
	phase := 0.0
	for f := 0; f < n; f++ {
		for i := 0; i < FrameLen; i++ {
			v := int16(6000 * math.Sin(phase))
			pcm[2*i], pcm[2*i+1] = v, v
			phase += 2 * math.Pi * hz / SampleRate
		}
		b, err := enc.Encode(pcm, FrameLen)
		if err != nil {
			t.Fatal(err)
		}
		out = append(out, append([]byte(nil), b...))
	}
	return out
}

// goertzel is the share of a signal's power at hz.
func goertzel(pcm []int16, hz float64) float64 {
	w := 2 * math.Pi * hz / SampleRate
	coeff := 2 * math.Cos(w)
	var s1, s2, total float64
	for _, x := range pcm {
		f := float64(x)
		total += f * f
		s := f + coeff*s1 - s2
		s2, s1 = s1, s
	}
	if total == 0 {
		return 0
	}
	return (s1*s1 + s2*s2 - coeff*s1*s2) / (total * float64(len(pcm)) / 2)
}

// A speaker whose frames come a little after their time, as on a busy
// server or a jittery network, is played with a little more delay instead
// of being replaced by concealment: their voice stays in the mix (#1136).
func TestASpeakerWhoseFramesComeLateIsStillHeard(t *testing.T) {
	flow := newFlowStats()
	m := newMixer(flow)
	frames := toneOpus(t, 700, 200)
	// Every 200 ms three frames stall and come together with the fourth,
	// as packets do on a busy server or a jittery network.
	deliverAt := func(k int) int {
		if r := k % 10; r >= 6 && r <= 8 {
			return k - r + 9
		}
		return k
	}
	var mixed []int16
	for tick := 0; tick < 220; tick++ {
		for k := range frames {
			if deliverAt(k) == tick {
				m.push("alice", 1, uint16(k), frames[k])
			}
		}
		if pcm := m.next(); pcm != nil && tick > 60 && tick < 190 {
			mixed = append(mixed, pcm...)
		}
	}
	c := flow.counts("alice")
	if c.Late > 2 || c.Decoded < 195 {
		t.Errorf("of 200 frames %d were played and %d came too late and were dropped; %d were made up", c.Decoded, c.Late, c.Concealed)
	}
	if level := goertzel(mixed, 700); level < 0.5 {
		t.Errorf("the speaker's tone is %.3f of what the callers hear; flow %s", level, flow)
	}
}

// A frame that is lost while later ones arrived is skipped: the delay does
// not grow for a lost packet.
func TestALostFrameIsSkipped(t *testing.T) {
	flow := newFlowStats()
	m := newMixer(flow)
	frames := toneOpus(t, 700, 60)
	for i := 0; i < 4; i++ {
		m.push("alice", 1, uint16(i), frames[i])
	}
	for i := 5; i < 60; i++ {
		m.next()
		m.push("alice", 1, uint16(i), frames[i])
	}
	for i := 0; i < 10; i++ {
		m.next()
	}
	c := flow.counts("alice")
	if c.Late != 0 || c.Decoded != 59 {
		t.Errorf("one lost frame: %s", flow)
	}
}
