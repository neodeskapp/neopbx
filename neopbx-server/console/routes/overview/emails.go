package overview

import (
	"context"

	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/people"
)

// The rows about e-mail addresses, for those who may change accounts
// (account.edit), counted in their departments. A provider links a local
// account by its address only when the address is confirmed and on no
// other local account (docs/identity.md, rule 2):
//
//   - AttentionEmailsUnconfirmed while a provider that is on has Link
//     accounts by e-mail address on and local accounts have an address
//     nobody confirmed, which links nobody (addresses from before
//     migration 0050 are such);
//   - AttentionEmailsDuplicate while local accounts share a confirmed
//     address, which links neither.
//
// Each leads to People filtered to those accounts.

// emailAttention gives the rows of the addresses in the scope.
func (h *homeHandlers) emailAttention(ctx context.Context, scope access.Scope) ([]AttentionItem, error) {
	var out []AttentionItem
	var linking int
	if err := h.d.Store.QueryRow(ctx, `SELECT COUNT(*) FROM oidc_providers WHERE enabled = 1 AND link_by_email = 1`).Scan(&linking); err != nil {
		return nil, err
	}
	for _, f := range []struct {
		filter, kind string
		on           bool
	}{
		{people.EmailUnconfirmed, AttentionEmailsUnconfirmed, linking > 0},
		{people.EmailDuplicate, AttentionEmailsDuplicate, true},
	} {
		if !f.on {
			continue
		}
		cond, _ := people.EmailFilter(f.filter)
		query, args := `SELECT COUNT(*) FROM accounts a WHERE `+cond, []any(nil)
		if !scope.All {
			sc, a := scope.SQL("m.department_id")
			query += ` AND a.id IN (SELECT m.account_id FROM memberships m WHERE ` + sc + `)`
			args = a
		}
		var n int
		if err := h.d.Store.QueryRow(ctx, query, args...).Scan(&n); err != nil {
			return nil, err
		}
		if n > 0 {
			out = append(out, AttentionItem{Kind: f.kind, Severity: SeverityWarning, Count: n,
				Href: "/admin/people?email=" + f.filter, Details: map[string]string{}})
		}
	}
	return out, nil
}
