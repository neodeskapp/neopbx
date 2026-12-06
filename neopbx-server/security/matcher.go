package security

import (
	"net/netip"
	"sort"
)

// The two actions of an entry.
const (
	ActionAllow = "allow"
	ActionBlock = "block"
)

// Rule is one network of the list with what it does and where it came
// from.
type Rule struct {
	Action string
	Prefix netip.Prefix
	// EntryID is the entry's id; FeedID the feed's for an address of a
	// feed (then EntryID is empty).
	EntryID string
	FeedID  string
}

// Verdict is what the list says about an address.
type Verdict struct {
	// Action is ActionAllow, ActionBlock or "" when no entry holds the
	// address.
	Action  string
	EntryID string
	FeedID  string
}

// Blocked reports whether the address is blocked.
func (v Verdict) Blocked() bool { return v.Action == ActionBlock }

// Matcher answers for an address from a set of rules. An allow entry wins
// over every block entry. It is read-only after NewMatcher and safe for
// any number of readers.
type Matcher struct {
	allowHosts map[netip.Addr]Rule
	blockHosts map[netip.Addr]Rule
	allowNets  []Rule
	blockNets  []Rule
	// rules are every rule, masked, in the order given.
	rules []Rule
}

// NewMatcher builds a matcher. Single addresses go into a map; networks
// are checked one by one, the narrowest first, so the entry named is the
// most specific one.
func NewMatcher(rules []Rule) *Matcher {
	m := &Matcher{allowHosts: map[netip.Addr]Rule{}, blockHosts: map[netip.Addr]Rule{}}
	for _, r := range rules {
		p := r.Prefix.Masked()
		r.Prefix = p
		m.rules = append(m.rules, r)
		host := p.Bits() == p.Addr().BitLen()
		switch {
		case r.Action == ActionAllow && host:
			m.allowHosts[p.Addr()] = r
		case r.Action == ActionAllow:
			m.allowNets = append(m.allowNets, r)
		case host:
			if _, ok := m.blockHosts[p.Addr()]; !ok || r.EntryID != "" {
				m.blockHosts[p.Addr()] = r
			}
		default:
			m.blockNets = append(m.blockNets, r)
		}
	}
	narrowFirst := func(l []Rule) {
		sort.SliceStable(l, func(i, j int) bool { return l[i].Prefix.Bits() > l[j].Prefix.Bits() })
	}
	narrowFirst(m.allowNets)
	narrowFirst(m.blockNets)
	return m
}

// Check says what the list does with an address.
func (m *Matcher) Check(a netip.Addr) Verdict {
	if m == nil || !a.IsValid() {
		return Verdict{}
	}
	a = a.Unmap().WithZone("")
	if r, ok := m.find(a, m.allowHosts, m.allowNets); ok {
		return Verdict{Action: ActionAllow, EntryID: r.EntryID, FeedID: r.FeedID}
	}
	if r, ok := m.find(a, m.blockHosts, m.blockNets); ok {
		return Verdict{Action: ActionBlock, EntryID: r.EntryID, FeedID: r.FeedID}
	}
	return Verdict{}
}

func (m *Matcher) find(a netip.Addr, hosts map[netip.Addr]Rule, nets []Rule) (Rule, bool) {
	if r, ok := hosts[a]; ok {
		return r, true
	}
	for _, r := range nets {
		if r.Prefix.Contains(a) {
			return r, true
		}
	}
	return Rule{}, false
}

// AllowsAll reports whether an allow entry holds the whole network p, so a
// block of p would change nothing.
func (m *Matcher) AllowsAll(p netip.Prefix) bool {
	if m == nil {
		return false
	}
	p = p.Masked()
	if p.Bits() == p.Addr().BitLen() {
		if _, ok := m.allowHosts[p.Addr()]; ok {
			return true
		}
	}
	for _, r := range m.allowNets {
		if r.Prefix.Bits() <= p.Bits() && r.Prefix.Contains(p.Addr()) {
			return true
		}
	}
	return false
}

// Lists returns the blocked and the allowed networks, each sorted and
// without duplicates, for Asterisk's ACL.
func (m *Matcher) Lists() (blocked, allowed []netip.Prefix) {
	if m == nil {
		return nil, nil
	}
	collect := func(hosts map[netip.Addr]Rule, nets []Rule) []netip.Prefix {
		seen := map[netip.Prefix]bool{}
		var out []netip.Prefix
		for _, r := range hosts {
			if !seen[r.Prefix] {
				seen[r.Prefix] = true
				out = append(out, r.Prefix)
			}
		}
		for _, r := range nets {
			if !seen[r.Prefix] {
				seen[r.Prefix] = true
				out = append(out, r.Prefix)
			}
		}
		sort.Slice(out, func(i, j int) bool {
			if c := out[i].Addr().Compare(out[j].Addr()); c != 0 {
				return c < 0
			}
			return out[i].Bits() < out[j].Bits()
		})
		return out
	}
	return collect(m.blockHosts, m.blockNets), collect(m.allowHosts, m.allowNets)
}

// Size is the number of networks in the matcher.
func (m *Matcher) Size() int {
	if m == nil {
		return 0
	}
	return len(m.allowHosts) + len(m.blockHosts) + len(m.allowNets) + len(m.blockNets)
}
