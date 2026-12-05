package presence

import (
	"context"
	"sort"
	"strconv"
	"strings"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/astconf"
	"github.com/neodeskapp/neopbx/neopbx-server/pbx"
)

// Part is the pbx.Part of presence. Add it after core calling's part: it
// takes the hints that part made, puts each into its extension's
// department, adds the server's own state and the custom presence, gives
// every enabled extension without a device a hint of its own, and gives
// every device the subscribe scope of its person and its message lamp.
type Part struct{ s *Service }

var _ pbx.Part = Part{}

// Part returns the service's pbx.Part.
func (s *Service) Part() Part { return Part{s: s} }

// Fill changes and adds hints, scopes and mailboxes.
func (p Part) Fill(ctx context.Context, m *pbx.Model) error {
	w, err := Load(ctx, p.s.o.DB)
	if err != nil {
		return err
	}
	var boxes map[int64]bool
	if p.s.o.Mailboxes != nil {
		if boxes, err = p.s.o.Mailboxes.Mailboxes(ctx); err != nil {
			return err
		}
	}
	apply(w, boxes, &m.Asterisk)
	return nil
}

// apply is Fill on a world.
func apply(w *World, boxes map[int64]bool, cfg *astconf.Config) {
	devHints := map[string][]string{}
	for _, h := range cfg.Hints {
		devHints[h.Extension] = h.DeviceIDs
	}
	cfg.Hints = cfg.Hints[:0]
	numbers := make([]int64, 0, len(w.Extensions))
	for id, x := range w.Extensions {
		if x.Enabled {
			numbers = append(numbers, id)
		}
	}
	sort.Slice(numbers, func(i, j int) bool { return w.Extensions[numbers[i]].Number < w.Extensions[numbers[j]].Number })
	for _, id := range numbers {
		x := w.Extensions[id]
		cfg.Hints = append(cfg.Hints, astconf.Hint{
			Extension:   x.Number,
			DeviceIDs:   devHints[x.Number],
			Presence:    true,
			CustomState: true,
			Department:  strconv.FormatInt(x.DepartmentID, 10),
		})
	}
	scopes := map[string]astconf.SubscribeScope{}
	for i := range cfg.Devices {
		d := &cfg.Devices[i]
		devID, err := strconv.ParseInt(d.ID, 10, 64)
		if err != nil {
			continue
		}
		dev, ok := w.Devices[devID]
		if !ok {
			continue
		}
		id, deps := w.scopeOf(w.SeenFrom(dev.ExtensionID))
		scopes[id] = astconf.SubscribeScope{ID: id, Departments: deps}
		d.SubscribeScope = id
		if boxes[dev.ExtensionID] {
			d.Mailbox = Mailbox(w.Extensions[dev.ExtensionID].Number)
		}
	}
	cfg.SubscribeScopes = cfg.SubscribeScopes[:0]
	for _, s := range scopes {
		cfg.SubscribeScopes = append(cfg.SubscribeScopes, s)
	}
	sort.Slice(cfg.SubscribeScopes, func(i, j int) bool { return cfg.SubscribeScopes[i].ID < cfg.SubscribeScopes[j].ID })
}

// Mailbox is the name of an extension's mailbox in Asterisk, the one its
// devices' message lamps follow.
func Mailbox(number string) string { return number + "@" + astconf.MailboxContext }

// signature says what apply would write about scopes, so the service
// notices when a change of roles or memberships changes who sees what.
func signature(w *World) string {
	var parts []string
	for id, d := range w.Devices {
		s, _ := w.scopeOf(w.SeenFrom(d.ExtensionID))
		parts = append(parts, strconv.FormatInt(id, 10)+"="+s)
	}
	sort.Strings(parts)
	return strings.Join(parts, ";")
}
