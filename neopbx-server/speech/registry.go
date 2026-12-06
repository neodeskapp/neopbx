package speech

import (
	"fmt"
	"sort"
	"strings"
	"sync"
	"unicode"
)

// Factory makes an engine for a role from the settings. It returns
// ErrNotReady when the engine is chosen but cannot run.
type Factory func(set Settings, role Role) (Engine, error)

// Registry holds the engines by name.
type Registry struct {
	mu        sync.RWMutex
	factories map[string]Factory
}

// NewRegistry makes an empty registry.
func NewRegistry() *Registry {
	return &Registry{factories: map[string]Factory{}}
}

// Add puts an engine's factory into the registry under its name.
func (r *Registry) Add(name string, f Factory) {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.factories[name] = f
}

// Names lists the engines, sorted.
func (r *Registry) Names() []string {
	r.mu.RLock()
	defer r.mu.RUnlock()
	out := make([]string, 0, len(r.factories))
	for n := range r.factories {
		out = append(out, n)
	}
	sort.Strings(out)
	return out
}

// Engine makes the engine the settings chose for a role. A role set to
// off answers ErrOff and never calls a factory, so with every role off
// no engine exists and nothing can be sent.
func (r *Registry) Engine(set Settings, role Role) (Engine, error) {
	name := set.EngineFor(role)
	if name == "" || name == EngineOff {
		return Engine{}, ErrOff
	}
	r.mu.RLock()
	f := r.factories[name]
	r.mu.RUnlock()
	if f == nil {
		return Engine{}, fmt.Errorf("%w: no engine %q", ErrNotReady, name)
	}
	e, err := f(set, role)
	if err != nil {
		return Engine{}, err
	}
	if e.For(role) == nil {
		return Engine{}, ErrUnsupported
	}
	return e, nil
}

// MergeChannels joins the transcripts of a recording's channels into one,
// its segments in the order they were spoken.
func MergeChannels(parts map[int]Transcript) Transcript {
	var out Transcript
	keys := make([]int, 0, len(parts))
	for k := range parts {
		keys = append(keys, k)
	}
	sort.Ints(keys)
	for _, k := range keys {
		t := parts[k]
		if out.Language == "" {
			out.Language = t.Language
		}
		for _, s := range t.Segments {
			s.Channel = k
			out.Segments = append(out.Segments, s)
		}
	}
	sort.SliceStable(out.Segments, func(i, j int) bool {
		if out.Segments[i].StartMS != out.Segments[j].StartMS {
			return out.Segments[i].StartMS < out.Segments[j].StartMS
		}
		return out.Segments[i].Channel < out.Segments[j].Channel
	})
	if out.Segments == nil {
		out.Segments = []Segment{}
	}
	return out
}

// Words splits a text into lower-case words without punctuation, for
// comparing texts.
func Words(text string) []string {
	return strings.FieldsFunc(strings.ToLower(text), func(r rune) bool {
		return !unicode.IsLetter(r) && !unicode.IsDigit(r)
	})
}

// WordErrorRate is the word error rate of hyp against ref: the least
// number of words to insert, delete or replace to turn hyp into ref,
// divided by the number of words of ref.
func WordErrorRate(ref, hyp string) float64 {
	r, h := Words(ref), Words(hyp)
	if len(r) == 0 {
		if len(h) == 0 {
			return 0
		}
		return 1
	}
	prev := make([]int, len(h)+1)
	cur := make([]int, len(h)+1)
	for j := range prev {
		prev[j] = j
	}
	for i := 1; i <= len(r); i++ {
		cur[0] = i
		for j := 1; j <= len(h); j++ {
			cost := 1
			if r[i-1] == h[j-1] {
				cost = 0
			}
			cur[j] = min(prev[j]+1, cur[j-1]+1, prev[j-1]+cost)
		}
		prev, cur = cur, prev
	}
	return float64(prev[len(h)]) / float64(len(r))
}
