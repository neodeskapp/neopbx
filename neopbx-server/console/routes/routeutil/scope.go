package routeutil

import (
	"context"

	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// Reaches reports whether the permission reaches the account: its scope
// covers every department (a system role holds it) or one the account is
// a member of. An account without a department is reached only by a
// scope of all.
func Reaches(ctx context.Context, q store.Querier, g *access.Grants, permission string, accountID int64) (bool, error) {
	scope := g.Scope(permission)
	if scope.All {
		return true, nil
	}
	if scope.None() {
		return false, nil
	}
	cond, args := scope.SQL("department_id")
	var n int
	err := q.QueryRow(ctx, `SELECT COUNT(*) FROM memberships WHERE account_id = ? AND `+cond, append([]any{accountID}, args...)...).Scan(&n)
	return n > 0, err
}
