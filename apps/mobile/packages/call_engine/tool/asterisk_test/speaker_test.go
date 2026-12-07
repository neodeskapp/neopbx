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
