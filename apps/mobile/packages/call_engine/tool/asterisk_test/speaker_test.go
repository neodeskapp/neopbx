package main

import (
	"context"
	"math"
	"testing"
	"time"
)

func synthBlock(freqHz, amp float64) []int16 {
	out := make([]int16, blockSamples)
	for i := range blockSamples {
		t := float64(i) / audioRate
		out[i] = int16(math.Round(amp * math.Sin(2*math.Pi*freqHz*t)))
	}
	return out
}

func TestSpeakerAnalyserToneAndSilence(t *testing.T) {
	a := newSpeakerAnalyser()
	for range stableBlocks {
		a.push(synthBlock(1550, toneAmp), time.Now())
	}

	ctx, cancel := context.WithTimeout(context.Background(), time.Second)
	defer cancel()
	if err := a.HearsOnly(ctx, 1550); err != nil {
		t.Fatalf("expected 1550 Hz: %v", err)
	}

	shortCtx, shortCancel := context.WithTimeout(context.Background(), 60*time.Millisecond)
	defer shortCancel()
	if err := a.HearsOnly(shortCtx, 1700); err == nil {
		t.Fatal("expected mismatch for 1700 Hz while playing 1550 Hz")
	}

	for range stableBlocks {
		a.push(make([]int16, blockSamples), time.Now())
	}
	if err := a.HearsSilence(ctx); err != nil {
		t.Fatalf("expected silence: %v", err)
	}
}

func TestSpeakerAnalyserToneBurstAndAudio(t *testing.T) {
	a := newSpeakerAnalyser()
	before := time.Now().Add(-time.Second)
	// Old frames of the ring-back frequency must not count.
	for range 20 {
		a.push(synthBlock(425, toneAmp), before)
	}
	since := time.Now()
	shortCtx, shortCancel := context.WithTimeout(context.Background(), 60*time.Millisecond)
	defer shortCancel()
	if err := a.HearsToneBurst(shortCtx, since, 425, 15); err == nil {
		t.Fatal("frames from before since counted as ring-back")
	}

	// A run that is too short, then silence, is no ring-back either.
	for range 10 {
		a.push(synthBlock(425, toneAmp), time.Now())
	}
	for range 5 {
		a.push(make([]int16, blockSamples), time.Now())
	}
	shortCtx2, shortCancel2 := context.WithTimeout(context.Background(), 60*time.Millisecond)
	defer shortCancel2()
	if err := a.HearsToneBurst(shortCtx2, since, 425, 15); err == nil {
		t.Fatal("a 200 ms burst counted as a 300 ms one")
	}

	// Another frequency is not ring-back but is audio.
	for range 20 {
		a.push(synthBlock(1550, toneAmp), time.Now())
	}
	shortCtx3, shortCancel3 := context.WithTimeout(context.Background(), 60*time.Millisecond)
	defer shortCancel3()
	if err := a.HearsToneBurst(shortCtx3, since, 425, 15); err == nil {
		t.Fatal("1550 Hz counted as 425 Hz ring-back")
	}
	ctx, cancel := context.WithTimeout(context.Background(), time.Second)
	defer cancel()
	if err := a.HearsAudio(ctx, since, 15); err != nil {
		t.Fatalf("expected audio: %v", err)
	}

	for range 16 {
		a.push(synthBlock(425, toneAmp), time.Now())
	}
	if err := a.HearsToneBurst(ctx, since, 425, 15); err != nil {
		t.Fatalf("expected a ring-back burst: %v", err)
	}
}

func TestToneBurstUnderOtherSound(t *testing.T) {
	a := newSpeakerAnalyser()
	since := time.Now()
	mixed := func() []int16 {
		tone := synthBlock(425, toneAmp)
		under := synthBlock(1100, toneAmp*0.8)
		out := make([]int16, len(tone))
		for i := range tone {
			out[i] = tone[i]/2 + under[i]/2
		}
		return out
	}
	for range 16 {
		a.push(mixed(), time.Now())
	}
	ctx, cancel := context.WithTimeout(context.Background(), time.Second)
	defer cancel()
	if err := a.HearsToneBurst(ctx, since, 425, 15); err != nil {
		t.Fatalf("425 Hz strongest under other sound: %v", err)
	}
	if peak, _ := peakFrequency(synthBlock(1550, toneAmp), audioRate); peak < 1530 || peak > 1570 {
		t.Fatalf("peak of 1550 Hz: %.0f", peak)
	}
}
