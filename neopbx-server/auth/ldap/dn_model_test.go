package ldap

import (
	"fmt"
	"math/rand"
	"strings"
	"testing"

	"golang.org/x/text/unicode/norm"
)

// A second property test of SameDN, written apart from
// TestSameDNOfGeneratedEntries:
// entries come from a small space of values with separators in them, and
// a third of the pairs differ from each other in one small way (a piece
// of a value added or dropped, another type, two RDNs joined or split). Each
// is written in a random spelling (type by name, alias or OID in any case,
// values in any case and Unicode form, characters escaped as \c or \hh,
// spaces around values and parts, RDN attributes in any order). SameDN of
// the two spellings must be exactly the model's equality.

type modelAttr struct {
	typ   int // index into modelTypes
	value string
}

var modelTypes = [][]string{
	{"cn", "commonName", "2.5.4.3", "OID.2.5.4.3"},
	{"ou", "organizationalUnitName", "2.5.4.11"},
	{"uid", "userid", "0.9.2342.19200300.100.1.1"},
	{"dc", "domainComponent", "0.9.2342.19200300.100.1.25"},
	{"o", "organizationName", "2.5.4.10"},
}

// Pieces of values: letters, an accented letter, separators that must be
// escaped, and a space.
var modelPieces = []string{"a", "b", "L", "e", "é", " ", ",", "+", "=", "\\", "\"", ";", "<", ">", "#", ",cn=a", "+ou=b"}

func modelEntry(r *rand.Rand) [][]modelAttr {
	n := 1 + r.Intn(3)
	out := make([][]modelAttr, n)
	for i := range out {
		k := 1 + r.Intn(2)
		for j := 0; j < k; j++ {
			var b strings.Builder
			for l := 1 + r.Intn(3); l > 0; l-- {
				b.WriteString(modelPieces[r.Intn(len(modelPieces))])
			}
			v := strings.Trim(b.String(), " ")
			if v == "" {
				v = "a"
			}
			out[i] = append(out[i], modelAttr{typ: r.Intn(len(modelTypes)), value: v})
		}
	}
	return out
}

// modelKey is the entry as a directory compares it.
func modelKey(e [][]modelAttr) string {
	parts := make([]string, len(e))
	for i, rdn := range e {
		attrs := make([]string, len(rdn))
		for j, a := range rdn {
			v := strings.ToLower(norm.NFC.String(strings.Trim(a.value, " ")))
			attrs[j] = fmt.Sprintf("%d=%q", a.typ, v)
		}
		// order of attributes inside an RDN does not count
		for x := range attrs {
			for y := x + 1; y < len(attrs); y++ {
				if attrs[y] < attrs[x] {
					attrs[x], attrs[y] = attrs[y], attrs[x]
				}
			}
		}
		parts[i] = strings.Join(attrs, "+")
	}
	return strings.Join(parts, "|")
}

func modelSpellValue(r *rand.Rand, v string) string {
	if r.Intn(2) == 0 {
		v = norm.NFD.String(v)
	} else {
		v = norm.NFC.String(v)
	}
	var b strings.Builder
	runes := []rune(v)
	for i, c := range runes {
		s := string(c)
		switch r.Intn(3) {
		case 0:
			s = strings.ToUpper(s)
		case 1:
			s = strings.ToLower(s)
		}
		special := strings.ContainsRune(",+\"\\<>;=", c) || (i == 0 && (c == '#' || c == ' ')) || (i == len(runes)-1 && c == ' ')
		switch {
		case r.Intn(4) == 0:
			for _, by := range []byte(s) {
				fmt.Fprintf(&b, "\\%02x", by)
			}
		case special:
			b.WriteString("\\" + s)
		default:
			b.WriteString(s)
		}
	}
	out := b.String()
	if r.Intn(3) == 0 {
		out = []string{"\\ ", "\\20"}[r.Intn(2)] + out
	}
	if r.Intn(3) == 0 {
		out += []string{"\\ ", "\\20"}[r.Intn(2)]
	}
	return out
}

func modelSpell(r *rand.Rand, e [][]modelAttr) string {
	parts := make([]string, len(e))
	for i, rdn := range e {
		idx := r.Perm(len(rdn))
		attrs := make([]string, len(rdn))
		for j, k := range idx {
			a := rdn[k]
			names := modelTypes[a.typ]
			t := names[r.Intn(len(names))]
			if r.Intn(2) == 0 {
				t = strings.ToUpper(t)
			}
			attrs[j] = t + "=" + modelSpellValue(r, a.value)
		}
		parts[i] = strings.Join(attrs, "+")
	}
	sep := []string{",", ", ", " , "}
	var b strings.Builder
	for i, p := range parts {
		if i > 0 {
			b.WriteString(sep[r.Intn(len(sep))])
		}
		b.WriteString(p)
	}
	return b.String()
}

func TestSameDNMatchesAModelOfTheDirectory(t *testing.T) {
	r := rand.New(rand.NewSource(964))
	same, differ := 0, 0
	for i := 0; i < 50000; i++ {
		a := modelEntry(r)
		b := a
		switch r.Intn(3) {
		case 0:
			b = modelEntry(r)
		case 1:
			b = modelMutate(r, a)
		}
		sa, sb := modelSpell(r, a), modelSpell(r, b)
		want := modelKey(a) == modelKey(b)
		if got := SameDN(sa, sb); got != want {
			t.Fatalf("SameDN(%q, %q) = %v, want %v (model %q vs %q)", sa, sb, got, want, modelKey(a), modelKey(b))
		}
		if want {
			same++
		} else {
			differ++
		}
	}
	t.Logf("%d equal pairs, %d different pairs", same, differ)
}

// modelMutate changes an entry in one small way: one piece of one value
// added or dropped, one type changed, two RDNs joined into one
// multi-valued RDN, or one multi-valued RDN split in two.
func modelMutate(r *rand.Rand, e [][]modelAttr) [][]modelAttr {
	out := make([][]modelAttr, len(e))
	for i := range e {
		out[i] = append([]modelAttr(nil), e[i]...)
	}
	i := r.Intn(len(out))
	j := r.Intn(len(out[i]))
	switch r.Intn(5) {
	case 0:
		out[i][j].value += modelPieces[r.Intn(len(modelPieces))]
	case 1:
		v := []rune(out[i][j].value)
		if len(v) > 1 {
			k := r.Intn(len(v))
			out[i][j].value = string(append(v[:k:k], v[k+1:]...))
		}
	case 2:
		out[i][j].typ = (out[i][j].typ + 1 + r.Intn(len(modelTypes)-1)) % len(modelTypes)
	case 3:
		if i+1 < len(out) {
			out[i] = append(out[i], out[i+1]...)
			out = append(out[:i+1], out[i+2:]...)
		}
	case 4:
		if len(out[i]) > 1 {
			rest := append([]modelAttr(nil), out[i][1:]...)
			out[i] = out[i][:1]
			out = append(out[:i+1], append([][]modelAttr{rest}, out[i+1:]...)...)
		}
	}
	for k := range out {
		for m := range out[k] {
			out[k][m].value = strings.Trim(out[k][m].value, " ")
			if out[k][m].value == "" {
				out[k][m].value = "a"
			}
		}
	}
	return out
}
