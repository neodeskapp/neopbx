package ldap

import (
	"fmt"
	"math/rand/v2"
	"strings"
	"testing"
	"unicode"
	"unicode/utf8"

	"golang.org/x/text/unicode/norm"
)

func TestSameDNIgnoresCaseAndSpacesButNotParts(t *testing.T) {
	for _, c := range []struct {
		a, b string
		same bool
	}{
		{"uid=lea,ou=people,dc=fernhill,dc=test", "UID=Lea, OU=People, DC=fernhill, DC=test", true},
		{"uid=lea,ou=people,dc=fernhill,dc=test", "uid=lea,ou=staff,dc=fernhill,dc=test", false},
		{"uid=lea,ou=people,dc=fernhill,dc=test", "uid=lea,dc=fernhill,dc=test", false},
		{"", "", false},
		{"uid=lea,ou=people,dc=fernhill,dc=test", "", false},
		// #964: an attribute type as OID or by its long name
		{"cn=lea,dc=fernhill,dc=test", "2.5.4.3=lea,dc=fernhill,dc=test", true},
		{"uid=lea,dc=fernhill,dc=test", "0.9.2342.19200300.100.1.1=lea,0.9.2342.19200300.100.1.25=fernhill,DC=test", true},
		{"cn=lea,dc=fernhill,dc=test", "commonName=lea,domainComponent=fernhill,dc=test", true},
		{"cn=lea,dc=fernhill,dc=test", "2.5.4.4=lea,dc=fernhill,dc=test", false},
		// an escaped trailing or leading space
		{`cn=lea\20,dc=fernhill,dc=test`, "cn=lea,dc=fernhill,dc=test", true},
		{`cn=\ lea,dc=fernhill,dc=test`, "cn=lea,dc=fernhill,dc=test", true},
		{`dc=test,cn=lea\ `, "dc=test,cn=lea", true},
		{` cn=lea,dc=test `, "cn=lea,dc=test", true},
		{"cn=lea novak,dc=fernhill,dc=test", "cn=leanovak,dc=fernhill,dc=test", false},
		// the two Unicode forms of an accented letter
		{"cn=josé,dc=fernhill,dc=test", "cn=josé,dc=fernhill,dc=test", true},
		{"cn=josé,dc=fernhill,dc=test", `cn=jos\c3\a9,dc=fernhill,dc=test`, true},
		{"cn=josé,dc=fernhill,dc=test", "cn=jose,dc=fernhill,dc=test", false},
		// a multi-valued RDN in either order
		{"cn=lea+uid=lea2,dc=test", "UID=lea2+CN=Lea,dc=test", true},
		{"cn=lea+uid=lea2,dc=test", "cn=lea,uid=lea2,dc=test", false},
		// escaped separators stay values
		{`cn=a\,b,dc=test`, "cn=a,b=x,dc=test", false},
		{`cn=a\+b,dc=test`, "cn=a+b=x,dc=test", false},
		{`cn=a\,b,dc=test`, `CN=A\2cB,dc=test`, true},
	} {
		if got := SameDN(c.a, c.b); got != c.same {
			t.Errorf("SameDN(%q, %q) = %v", c.a, c.b, got)
		}
		if got := SameDN(c.b, c.a); got != c.same {
			t.Errorf("SameDN(%q, %q) = %v", c.b, c.a, got)
		}
	}
}

// A generated entry: RDNs of attributes.
type genAttr struct{ typ, value string }
type genDN [][]genAttr

// spellings of each known type: its names and OID.
var genTypes = [][]string{
	{"cn", "commonName", "2.5.4.3"},
	{"ou", "organizationalUnitName", "2.5.4.11"},
	{"o", "organizationName", "2.5.4.10"},
	{"uid", "userid", "0.9.2342.19200300.100.1.1"},
	{"dc", "domainComponent", "0.9.2342.19200300.100.1.25"},
	{"sn", "surname", "2.5.4.4"},
	{"l", "localityName", "2.5.4.7"},
}

var genRunes = []rune("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789,+\"\\<>;=#-_.@ éüøåçñÉÜØ漢字ДжΣσ")

func genValue(r *rand.Rand) string {
	var b strings.Builder
	n := 1 + r.IntN(8)
	for i := 0; i < n; i++ {
		c := genRunes[r.IntN(len(genRunes))]
		if c == ' ' && (i == 0 || i == n-1) {
			c = 'x'
		}
		b.WriteRune(c)
	}
	return norm.NFC.String(b.String())
}

func genEntry(r *rand.Rand) genDN {
	d := make(genDN, 1+r.IntN(4))
	for i := range d {
		used := map[int]bool{}
		for j := 0; j < 1+r.IntN(2); j++ {
			k := r.IntN(len(genTypes))
			if used[k] {
				continue
			}
			used[k] = true
			d[i] = append(d[i], genAttr{genTypes[k][0], genValue(r)})
		}
	}
	return d
}

// spell writes the entry in one of the spellings a directory may use for
// it: any name or OID of a type in any case, values in any case and
// Unicode form, escaped in any of the allowed ways, with escaped spaces
// around them, attributes of an RDN in any order.
func spell(r *rand.Rand, d genDN) string {
	parts := make([]string, len(d))
	for i, rdn := range d {
		attrs := make([]string, len(rdn))
		for j, a := range rdn {
			attrs[j] = spellType(r, a.typ) + "=" + spellValue(r, a.value)
		}
		r.Shuffle(len(attrs), func(x, y int) { attrs[x], attrs[y] = attrs[y], attrs[x] })
		parts[i] = strings.Join(attrs, "+")
	}
	sep := ","
	if r.IntN(2) == 0 {
		sep = ", "
	}
	return strings.Join(parts, sep)
}

func spellType(r *rand.Rand, typ string) string {
	for _, names := range genTypes {
		if names[0] == typ {
			return asciiCase(r, names[r.IntN(len(names))])
		}
	}
	return typ
}

// asciiCase changes the letter case of ASCII letters only: attribute
// types are ASCII.
func asciiCase(r *rand.Rand, s string) string {
	b := []byte(s)
	for i, c := range b {
		if r.IntN(2) == 0 && ('a' <= c && c <= 'z' || 'A' <= c && c <= 'Z') {
			b[i] = c ^ 0x20
		}
	}
	return string(b)
}

func randomCase(r *rand.Rand, s string) string {
	var b strings.Builder
	for _, c := range s {
		if r.IntN(2) == 0 {
			// another member of the rune's simple fold orbit
			for k := r.IntN(3); k > 0; k-- {
				c = unicode.SimpleFold(c)
			}
		}
		b.WriteRune(c)
	}
	return b.String()
}

func spellValue(r *rand.Rand, v string) string {
	v = randomCase(r, v)
	if r.IntN(2) == 0 {
		v = norm.NFD.String(v)
	}
	var b strings.Builder
	if r.IntN(3) == 0 {
		b.WriteString(`\20`)
	}
	for i, c := range v {
		special := strings.ContainsRune(`,+"\<>;=`, c) || (i == 0 && (c == '#' || c == ' ')) || (i == len(v)-utf8.RuneLen(c) && c == ' ')
		switch {
		case special && r.IntN(2) == 0:
			b.WriteString(`\` + string(c))
		case special || (c > 127 && r.IntN(3) == 0):
			for _, by := range []byte(string(c)) {
				fmt.Fprintf(&b, `\%02x`, by)
			}
		default:
			b.WriteRune(c)
		}
	}
	if r.IntN(3) == 0 {
		b.WriteString(`\ `)
	}
	return b.String()
}

// mutate changes the entry so that a directory keeps it apart from the
// first one: another value, type, RDN order, or one RDN more or less.
func mutate(r *rand.Rand, d genDN) genDN {
	c := make(genDN, len(d))
	for i := range d {
		c[i] = append([]genAttr(nil), d[i]...)
	}
	i := r.IntN(len(c))
	j := r.IntN(len(c[i]))
	switch r.IntN(5) {
	case 0: // one more letter
		c[i][j].value += "q"
	case 1: // a letter swapped for a digit that no fold reaches
		v := []rune(c[i][j].value)
		k := r.IntN(len(v))
		if v[k] == '7' {
			v[k] = '8'
		} else {
			v[k] = '7'
		}
		c[i][j].value = string(v)
	case 2: // another type
		for _, names := range genTypes {
			if names[0] != c[i][j].typ && !hasType(c[i], names[0]) {
				c[i][j].typ = names[0]
				break
			}
		}
	case 3: // an RDN more
		c = append(genDN{{{"cn", "extra"}}}, c...)
	case 4: // an RDN less, or two RDNs swapped
		if len(c) > 1 {
			c = c[1:]
		} else {
			c = append(c, genDN{{{"dc", "test"}}}...)
		}
	}
	return c
}

func hasType(rdn []genAttr, typ string) bool {
	for _, a := range rdn {
		if a.typ == typ {
			return true
		}
	}
	return false
}

// Every spelling of a generated entry is the same entry, and an entry a
// directory keeps apart never is, whatever its spelling (#964).
func TestSameDNOfGeneratedEntries(t *testing.T) {
	for seed := uint64(0); seed < 3000; seed++ {
		r := rand.New(rand.NewPCG(seed, 964))
		d := genEntry(r)
		a, b := spell(r, d), spell(r, d)
		if !SameDN(a, b) {
			t.Fatalf("seed %d: two spellings of %v differ:\n%q\n%q", seed, d, a, b)
		}
		m := mutate(r, d)
		if fmt.Sprint(m) == fmt.Sprint(d) {
			continue
		}
		if x := spell(r, m); SameDN(a, x) {
			t.Fatalf("seed %d: another entry matched:\n%v %q\n%v %q", seed, d, a, m, x)
		}
	}
}
