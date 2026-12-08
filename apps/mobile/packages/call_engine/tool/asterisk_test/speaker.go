package main

import (
	"context"
	"encoding/binary"
	"fmt"
	"io"
	"math"
	"strings"
	"sync"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/phonefarm"
)

const (
	audioRate      = 48000
	blockSamples   = audioRate / 50 // 20 ms = 960 samples
	silenceRMS     = 150.0
	onlyShare      = 0.70
	otherShare     = 0.08
	keepFrames     = 250
	stableBlocks   = 10 // 200 ms continuous stability
	toneAmp        = 8000.0
	burstShare     = 0.25
	minTargetShare = 0.10
	maxBurstGaps   = 2
)

type pcmFrame struct {
	at      time.Time
	samples []int16
	level   float64
}

// speakerAnalyser continuously ingests 48 kHz mono s16le PCM from PulseAudio's
// virtual speaker sink monitor and checks received tones or silence with the
// Goertzel algorithm.
type speakerAnalyser struct {
	rate   float64
	block  int
	window int

	mu      sync.Mutex
	changed chan struct{}
	frames  []pcmFrame
	known   []float64
}

func newSpeakerAnalyser() *speakerAnalyser {
	return &speakerAnalyser{
		rate:    audioRate,
		block:   blockSamples,
		window:  stableBlocks,
		changed: make(chan struct{}),
		known:   phonefarm.Tones,
	}
}

func (a *speakerAnalyser) readFrom(ctx context.Context, r io.Reader) {
	buf := make([]byte, a.block*2)
	for {
		if ctx.Err() != nil {
			return
		}
		if _, err := io.ReadFull(r, buf); err != nil {
			return
		}
		samples := make([]int16, a.block)
		for i := range a.block {
			samples[i] = int16(binary.LittleEndian.Uint16(buf[i*2:]))
		}
		a.push(samples, time.Now())
	}
}

func (a *speakerAnalyser) push(samples []int16, at time.Time) {
	a.mu.Lock()
	defer a.mu.Unlock()
	f := pcmFrame{at: at, samples: samples, level: blockRMS(samples)}
	a.frames = append(a.frames, f)
	if len(a.frames) > keepFrames {
		a.frames = a.frames[len(a.frames)-keepFrames:]
	}
	close(a.changed)
	a.changed = make(chan struct{})
}

// HearsOnly waits until the last stable window contains only targetHz (and no
// other table tone).
func (a *speakerAnalyser) HearsOnly(ctx context.Context, targetHz float64) error {
	return a.wait(ctx, fmt.Sprintf("speaker hears only %.0f Hz", targetHz), func(frames []pcmFrame) bool {
		if len(frames) < a.window {
			return false
		}
		recent := frames[len(frames)-a.window:]
		for _, f := range recent {
			if f.level < silenceRMS {
				return false
			}
			if toneShare(f.samples, a.rate, targetHz) < onlyShare {
				return false
			}
			for _, other := range a.known {
				if math.Abs(other-targetHz) < 1 {
					continue
				}
				if toneShare(f.samples, a.rate, other) > otherShare {
					return false
				}
			}
		}
		return true
	})
}

// HearsSilence waits until the last stable window is below silenceRMS.
func (a *speakerAnalyser) HearsSilence(ctx context.Context) error {
	return a.wait(ctx, "speaker hears silence", func(frames []pcmFrame) bool {
		if len(frames) < a.window {
			return false
		}
		recent := frames[len(frames)-a.window:]
		for _, f := range recent {
			if f.level >= silenceRMS {
				return false
			}
		}
		return true
	})
}

func (a *speakerAnalyser) wait(ctx context.Context, what string, check func([]pcmFrame) bool) error {
	tick := time.NewTicker(20 * time.Millisecond)
	defer tick.Stop()
	for {
		a.mu.Lock()
		frames := append([]pcmFrame(nil), a.frames...)
		ch := a.changed
		ok := check(frames)
		var desc string
		if !ok && ctx.Err() != nil {
			desc = a.describe(frames)
		}
		a.mu.Unlock()
		if ok {
			return nil
		}
		if desc != "" {
			return fmt.Errorf("%s: %w; %s", what, ctx.Err(), desc)
		}
		select {
		case <-ch:
		case <-tick.C:
		case <-ctx.Done():
		}
	}
}

func (a *speakerAnalyser) describe(frames []pcmFrame) string {
	if len(frames) == 0 {
		return "no speaker PCM frames captured"
	}
	last := frames[len(frames)-1]
	maxLevel := 0.0
	for _, f := range frames {
		if f.level > maxLevel {
			maxLevel = f.level
		}
	}
	var parts []string
	for _, hz := range a.known {
		sh := toneShare(last.samples, a.rate, hz)
		if sh >= 0.05 {
			parts = append(parts, fmt.Sprintf("%.0fHz=%.2f", hz, sh))
		}
	}
	if len(parts) == 0 {
		peak, share := peakFrequency(last.samples, a.rate)
		return fmt.Sprintf("frames=%d last_rms=%.1f max_rms=%.1f (no table tone; strongest %.0fHz=%.2f; 425Hz=%.2f; recent %s)",
			len(frames), last.level, maxLevel, peak, share, toneShare(last.samples, a.rate, 425), recentPeaks(frames, a.rate))
	}
	return fmt.Sprintf("frames=%d last_rms=%.1f max_rms=%.1f tones=[%s]", len(frames), last.level, maxLevel, strings.Join(parts, " "))
}

// writeToneStream writes a continuous 48 kHz mono s16le sine wave at freqHz to w
// paced in 20 ms chunks until ctx is cancelled or writing fails.
func writeToneStream(ctx context.Context, w io.Writer, freqHz float64) {
	buf := make([]byte, blockSamples*2)
	phase := 0.0
	tick := time.NewTicker(20 * time.Millisecond)
	defer tick.Stop()
	for {
		for i := range blockSamples {
			t := (phase + float64(i)) / audioRate
			sample := int16(math.Round(toneAmp * math.Sin(2*math.Pi*freqHz*t)))
			binary.LittleEndian.PutUint16(buf[i*2:], uint16(sample))
		}
		phase += blockSamples
		if phase >= audioRate*60 {
			phase -= audioRate * 60
		}
		if _, err := w.Write(buf); err != nil {
			return
		}
		select {
		case <-ctx.Done():
			return
		case <-tick.C:
		}
	}
}

func goertzelPower(samples []int16, rate, freq float64) float64 {
	w := 2 * math.Pi * freq / rate
	coeff := 2 * math.Cos(w)
	var s1, s2 float64
	for _, x := range samples {
		s0 := float64(x) + coeff*s1 - s2
		s2 = s1
		s1 = s0
	}
	return s1*s1 + s2*s2 - coeff*s1*s2
}

func blockEnergy(samples []int16) float64 {
	var e float64
	for _, x := range samples {
		v := float64(x)
		e += v * v
	}
	return e
}

func toneShare(samples []int16, rate, freq float64) float64 {
	e := blockEnergy(samples)
	if e == 0 || len(samples) == 0 {
		return 0
	}
	return 2 * goertzelPower(samples, rate, freq) / (float64(len(samples)) * e)
}

func blockRMS(samples []int16) float64 {
	if len(samples) == 0 {
		return 0
	}
	return math.Sqrt(blockEnergy(samples) / float64(len(samples)))
}

// HearsToneBurst waits until, among the frames captured since since, there
// is a run of at least minBlocks loud frames whose strongest frequency
// (scanned from 200 Hz to 3.4 kHz) lies within 20 Hz of freqHz, carries at
// least burstShare of the frame's energy, and leaves at least minTargetShare
// at freqHz itself (allowing up to maxBurstGaps isolated single-frame
// dropouts inside the burst). Ring-back has a cadence of 1 s on and 4 s off,
// so 15 blocks (300 ms) proves it plays while rejecting silence, clicks,
// broadband noise and neighbouring 50 Hz DFT bins such as 400 Hz or 450 Hz.
func (a *speakerAnalyser) HearsToneBurst(ctx context.Context, since time.Time, freqHz float64, minBlocks int) error {
	what := fmt.Sprintf("speaker hears a burst of %.0f Hz", freqHz)
	return a.wait(ctx, what, func(frames []pcmFrame) bool {
		run := 0
		totalGaps := 0
		inGap := false
		for _, f := range frames {
			if f.at.Before(since) {
				continue
			}
			peak, share := peakFrequency(f.samples, a.rate)
			targetShare := toneShare(f.samples, a.rate, freqHz)
			if f.level >= silenceRMS && math.Abs(peak-freqHz) <= 20 && share >= burstShare && targetShare >= minTargetShare {
				run++
				inGap = false
				if run >= minBlocks {
					return true
				}
			} else if run > 0 && !inGap && totalGaps < maxBurstGaps {
				inGap = true
				totalGaps++
			} else {
				run = 0
				totalGaps = 0
				inGap = false
			}
		}
		return false
	})
}

// peakFrequency scans 200 Hz to 3.4 kHz in 5 Hz steps and returns the
// strongest frequency and its share of the frame's energy.
func peakFrequency(samples []int16, rate float64) (float64, float64) {
	best, bestShare := 0.0, 0.0
	for hz := 200.0; hz <= 3400; hz += 5 {
		if sh := toneShare(samples, rate, hz); sh > bestShare {
			best, bestShare = hz, sh
		}
	}
	return best, bestShare
}

// HearsAudio waits until, among the frames captured since since, there is a
// run of at least minBlocks frames above the silence level, whatever their
// frequency: a ring tone the phone picks has no frequency to check.
func (a *speakerAnalyser) HearsAudio(ctx context.Context, since time.Time, minBlocks int) error {
	return a.wait(ctx, "speaker hears audio", func(frames []pcmFrame) bool {
		run := 0
		for _, f := range frames {
			if f.at.Before(since) {
				continue
			}
			if f.level >= silenceRMS {
				run++
				if run >= minBlocks {
					return true
				}
			} else {
				run = 0
			}
		}
		return false
	})
}

// recentPeaks samples across the retained 5-second buffer so a check that
// fails during the 4-second silent phase of ring-back still reports any burst.
func recentPeaks(frames []pcmFrame, rate float64) string {
	step := max(1, len(frames)/12)
	var parts []string
	for i := len(frames) - 1; i >= 0 && len(parts) < 12; i -= step {
		f := frames[i]
		if f.level < silenceRMS {
			parts = append(parts, "silent")
			continue
		}
		peak, share := peakFrequency(f.samples, rate)
		parts = append(parts, fmt.Sprintf("%.0fHz/%.2f@%.0f", peak, share, f.level))
	}
	return strings.Join(parts, " ")
}
