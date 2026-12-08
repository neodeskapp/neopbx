package main

import (
	"encoding/binary"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"
)

func TestAudioKeeperWritesTheBlocksAndTheirTable(t *testing.T) {
	dir := t.TempDir()
	k := &audioKeeper{dir: dir}
	start := time.Now()
	var blocks []keptBlock
	for i := range 5 {
		blocks = append(blocks, keptBlock{at: start.Add(time.Duration(i) * 20 * time.Millisecond), samples: synthBlock(1550, toneAmp)})
	}
	blocks = append(blocks, keptBlock{at: start.Add(100 * time.Millisecond), samples: make([]int16, blockSamples)})
	k.keep("two-way", false, party{name: "speaker", blocks: blocks, rate: audioRate, want: 1550})

	w, err := os.ReadFile(filepath.Join(dir, "01-two-way-speaker-failed.wav"))
	if err != nil {
		t.Fatal(err)
	}
	if string(w[:4]) != "RIFF" || binary.LittleEndian.Uint32(w[24:]) != audioRate || len(w) != 44+2*6*blockSamples {
		t.Fatalf("wav header or size wrong: %q rate %d size %d", w[:4], binary.LittleEndian.Uint32(w[24:]), len(w))
	}
	csv, err := os.ReadFile(filepath.Join(dir, "01-two-way-speaker-failed.csv"))
	if err != nil {
		t.Fatal(err)
	}
	lines := strings.Split(strings.TrimSpace(string(csv)), "\n")
	if len(lines) != 7 || lines[0] != "ms,dbfs,share_1550_hz,peak_hz,peak_share" {
		t.Fatalf("table: %q", lines)
	}
	if !strings.HasPrefix(lines[1], "0,-15.3,") || !strings.Contains(lines[1], ",1.00,1550,1.00") {
		t.Fatalf("a clean tone block reads %q", lines[1])
	}
	if !strings.HasPrefix(lines[6], "100,-96.0,0.00,") {
		t.Fatalf("a silent block reads %q", lines[6])
	}
}

func TestAudioKeeperKeepsNothingWithoutAFolder(t *testing.T) {
	var k *audioKeeper
	k.keep("two-way", true, party{name: "speaker"})
	(&audioKeeper{}).keep("two-way", true, party{name: "speaker", blocks: []keptBlock{{samples: []int16{1}}}, rate: 8000})
}
