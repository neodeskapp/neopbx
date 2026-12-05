package access

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"strconv"
	"strings"

	"github.com/neodeskapp/neopbx/neopbx-server/auth"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// ErrNoAccount is Load's error for an account that does not exist.
var ErrNoAccount = errors.New("access: no such account")

// RoleInfo is a role as the access checks see it: built-in or custom.
type RoleInfo struct {
	Key string
	// Base is the built-in role whose rank, ceiling and kind (system or
	// department) the role has: the role itself when it is built in.
	Base   auth.Role
	Custom bool
}

// System reports a system role.
func (r RoleInfo) System() bool { return r.Base.System }

// Rank is the role's rank.
func (r RoleInfo) Rank() int { return r.Base.Rank }

// FindRole reads the role of key: a built-in one, or a custom one from the
// store. ok is false for a key that names neither.
func FindRole(ctx context.Context, q store.Querier, key string) (RoleInfo, bool, error) {
	if r, ok := auth.BuiltIn(key); ok {
		return RoleInfo{Key: key, Base: r}, true, nil
	}
	var base string
	err := q.QueryRow(ctx, `SELECT base_role FROM custom_roles WHERE key = ?`, key).Scan(&base)
	if errors.Is(err, sql.ErrNoRows) {
		return RoleInfo{}, false, nil
	}
	if err != nil {
		return RoleInfo{}, false, fmt.Errorf("read role %s: %w", key, err)
	}
	b, ok := auth.BuiltIn(base)
	if !ok || b.Fixed {
		return RoleInfo{}, false, nil
	}
	return RoleInfo{Key: key, Base: b, Custom: true}, true, nil
}

// Overrides are a role's rows of role_permissions: true grants, false
// takes away.
type Overrides map[string]bool

// readOverrides reads the role_permissions rows of the roles.
func readOverrides(ctx context.Context, q store.Querier, roles []string) (map[string]Overrides, error) {
	out := map[string]Overrides{}
	if len(roles) == 0 {
		return out, nil
	}
	args := make([]any, len(roles))
	for i, r := range roles {
		args[i] = r
	}
	rows, err := q.Query(ctx, `SELECT role, permission, granted FROM role_permissions WHERE role IN (`+
		strings.TrimSuffix(strings.Repeat("?,", len(roles)), ",")+`)`, args...)
	if err != nil {
		return nil, fmt.Errorf("read role permissions: %w", err)
	}
	defer rows.Close()
	for rows.Next() {
		var role, perm string
		var granted int
		if err := rows.Scan(&role, &perm, &granted); err != nil {
			return nil, err
		}
		if out[role] == nil {
			out[role] = Overrides{}
		}
		out[role][perm] = granted == 1
	}
	return out, rows.Err()
}

// RolePermissions are the permissions of a role with its overrides: for a
// built-in role its defaults with the rows applied, for a custom role the
// rows that grant; never above the base role's ceiling, and never a system
// permission for a department role. The owner holds every permission.
func RolePermissions(r RoleInfo, o Overrides) auth.Set {
	if r.Base.Fixed {
		return auth.NewSet(r.Base.Ceiling...)
	}
	set := auth.Set{}
	if !r.Custom {
		for _, p := range r.Base.Defaults {
			set[p] = true
		}
	}
	for p, granted := range o {
		if granted {
			set[p] = true
		} else {
			delete(set, p)
		}
	}
	out := set.Intersect(auth.NewSet(r.Base.Ceiling...))
	if !r.Base.System {
		for p := range out {
			if perm, _ := auth.Lookup(p); perm.System {
				delete(out, p)
			}
		}
	}
	return out
}

// Load works out the grants of an account from the store. A disabled
// account gets no permissions (the sign-in step refuses it before this),
// but keeps its roles and ranks, so the checks of who may manage it see
// what it is.
func Load(ctx context.Context, q store.Querier, accountID int64) (*Grants, error) {
	var systemRole, status string
	err := q.QueryRow(ctx, `SELECT system_role, status FROM accounts WHERE id = ?`, accountID).Scan(&systemRole, &status)
	if errors.Is(err, sql.ErrNoRows) {
		return nil, ErrNoAccount
	}
	if err != nil {
		return nil, fmt.Errorf("read account %d: %w", accountID, err)
	}
	g := &Grants{
		AccountID: accountID, system: auth.Set{},
		departments: map[int64]auth.Set{}, roles: map[int64]string{}, ranks: map[int64]int{},
		disabled: status != StatusActive,
	}
	rows, err := q.Query(ctx, `SELECT department_id, role FROM memberships WHERE account_id = ?`, accountID)
	if err != nil {
		return nil, fmt.Errorf("read memberships: %w", err)
	}
	for rows.Next() {
		var d int64
		var role string
		if err := rows.Scan(&d, &role); err != nil {
			rows.Close()
			return nil, err
		}
		g.roles[d] = role
	}
	rows.Close()
	if err := rows.Err(); err != nil {
		return nil, err
	}

	// The roles involved, each resolved once
	keys := []string{}
	seen := map[string]bool{}
	add := func(k string) {
		if k != "" && !seen[k] {
			seen[k] = true
			keys = append(keys, k)
		}
	}
	add(systemRole)
	for _, r := range g.roles {
		add(r)
	}
	infos := map[string]RoleInfo{}
	for _, k := range keys {
		info, ok, err := FindRole(ctx, q, k)
		if err != nil {
			return nil, err
		}
		if ok {
			infos[k] = info
		}
	}
	overrides, err := readOverrides(ctx, q, keys)
	if err != nil {
		return nil, err
	}

	if info, ok := infos[systemRole]; ok && info.System() {
		g.SystemRole = systemRole
		g.SystemRank = info.Rank()
		g.Owner = info.Base.Fixed
		g.system = RolePermissions(info, overrides[systemRole])
	}
	for d, role := range g.roles {
		info, ok := infos[role]
		if !ok || info.System() {
			// A department role that names no role, or a system role in
			// a membership, gives nothing.
			g.departments[d] = auth.Set{}
			continue
		}
		g.departments[d] = RolePermissions(info, overrides[role])
		g.ranks[d] = info.Rank()
	}

	// Panel access: the role rows (the highest level of the account's
	// roles in a section counts), then the account's rows over them.
	subjects := []any{"account:" + strconv.FormatInt(accountID, 10)}
	for _, k := range keys {
		subjects = append(subjects, "role:"+k)
	}
	prows, err := q.Query(ctx, `SELECT subject, section, level FROM panel_access WHERE subject IN (`+
		strings.TrimSuffix(strings.Repeat("?,", len(subjects)), ",")+`)`, subjects...)
	if err != nil {
		return nil, fmt.Errorf("read panel access: %w", err)
	}
	defer prows.Close()
	roleLevels := map[string]map[string]Level{}
	accountLevels := map[string]Level{}
	for prows.Next() {
		var subject, sec, level string
		if err := prows.Scan(&subject, &sec, &level); err != nil {
			return nil, err
		}
		if !ValidLevel(level) || !ValidSection(sec) {
			continue
		}
		if strings.HasPrefix(subject, "account:") {
			accountLevels[sec] = Level(level)
			continue
		}
		role := strings.TrimPrefix(subject, "role:")
		if roleLevels[sec] == nil {
			roleLevels[sec] = map[string]Level{}
		}
		roleLevels[sec][role] = Level(level)
	}
	if err := prows.Err(); err != nil {
		return nil, err
	}
	if g.Owner {
		// The owner's panel is never capped: someone has to be able to
		// undo every row.
		return g, nil
	}
	g.panel = map[string]Level{}
	for sec, byRole := range roleLevels {
		// A role of the account without a row for the section does not
		// cap it, so the section is capped only when every role has one.
		if len(byRole) < len(keys) {
			continue
		}
		top := LevelNone
		for _, l := range byRole {
			if l.rank() > top.rank() {
				top = l
			}
		}
		g.panel[sec] = top
	}
	for sec, l := range accountLevels {
		g.panel[sec] = l
	}
	return g, nil
}

// The statuses of an account.
const (
	StatusActive   = "active"
	StatusDisabled = "disabled"
)
