package access

import (
	"context"
	"errors"
	"slices"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/auth"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store/storetest"
)

// world is a server with three departments and accounts in them.
type world struct {
	t   *testing.T
	db  *store.DB
	ctx context.Context
	d1  int64 // the default department
	d2  int64
	d3  int64
}

func newWorld(t *testing.T, db *store.DB) *world {
	t.Helper()
	ctx := context.Background()
	if _, err := db.Migrate(ctx); err != nil {
		t.Fatal(err)
	}
	w := &world{t: t, db: db, ctx: ctx}
	var err error
	if w.d1, err = DefaultDepartment(ctx, db); err != nil {
		t.Fatal(err)
	}
	w.d2 = w.department("Sales")
	w.d3 = w.department("Support")
	return w
}

func (w *world) department(name string) int64 {
	w.t.Helper()
	var id int64
	err := w.db.InTx(w.ctx, func(tx *store.Tx) error {
		var err error
		id, err = CreateDepartment(w.ctx, tx, Department{Name: name})
		return err
	})
	if err != nil {
		w.t.Fatal(err)
	}
	return id
}

// account adds an account with a system role and memberships.
func (w *world) account(name, systemRole string, roles map[int64]string) int64 {
	w.t.Helper()
	now := store.TimeValue(time.Now())
	id, err := w.db.Insert(w.ctx, `INSERT INTO accounts (username, system_role, created_at, updated_at) VALUES (?, ?, ?, ?)`, name, systemRole, now, now)
	if err != nil {
		w.t.Fatal(err)
	}
	for d, role := range roles {
		if err := w.db.InTx(w.ctx, func(tx *store.Tx) error { return SetMembership(w.ctx, tx, id, d, role) }); err != nil {
			w.t.Fatal(err)
		}
	}
	return id
}

func (w *world) grants(id int64) *Grants {
	w.t.Helper()
	g, err := Load(w.ctx, w.db, id)
	if err != nil {
		w.t.Fatal(err)
	}
	return g
}

func (w *world) tx(fn func(tx *store.Tx) error) error { return w.db.InTx(w.ctx, fn) }

func TestScopesFollowMemberships(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		w := newWorld(t, db)
		owner := w.grants(w.account("olivia", auth.RoleOwner, nil))
		admin := w.grants(w.account("sam", auth.RoleSystemAdmin, nil))
		mgr := w.grants(w.account("mia", "", map[int64]string{w.d2: auth.RoleManager, w.d3: auth.RoleUser}))
		user := w.grants(w.account("ulf", "", map[int64]string{w.d2: auth.RoleUser}))

		if s := owner.Scope("recording.view"); !s.All {
			t.Errorf("owner: %+v", s)
		}
		if s := admin.Scope("account.view"); !s.All {
			t.Errorf("system admin: %+v", s)
		}
		if admin.Has("recording.view") || admin.Has("call.listen") {
			t.Error("system admin hears recordings by default")
		}
		if s := mgr.Scope("account.view"); s.All || !slices.Equal(s.IDs, []int64{w.d2}) {
			t.Errorf("manager of d2 sees accounts in %+v", s)
		}
		if mgr.HasIn("account.edit", w.d3) || mgr.HasIn("account.edit", w.d1) {
			t.Error("the manager acts outside its department")
		}
		if !mgr.HasIn("account.edit", w.d2) {
			t.Error("the manager cannot act in its department")
		}
		if s := mgr.Scope("presence.view"); !slices.Equal(s.IDs, []int64{w.d2, w.d3}) {
			t.Errorf("presence of the manager: %+v", s)
		}
		if s := user.Scope("account.view"); !s.None() {
			t.Errorf("a user sees accounts: %+v", s)
		}
		for _, p := range []string{"server.config", "department.create", "role.edit", "trunk.edit", "metrics.view"} {
			if mgr.Has(p) {
				t.Errorf("a department role holds the system permission %s", p)
			}
		}
		if cond, args := mgr.Scope("account.view").SQL("x.department_id"); cond != "x.department_id IN (?)" || args[0] != w.d2 {
			t.Errorf("SQL %q %v", cond, args)
		}
		if cond, _ := user.Scope("account.view").SQL("x"); cond != "1=0" {
			t.Errorf("SQL of none: %q", cond)
		}
		if cond, _ := owner.Scope("account.view").SQL("x"); cond != "1=1" {
			t.Errorf("SQL of all: %q", cond)
		}
		list, total, err := ListDepartments(w.ctx, db, mgr.Scope("department.view"), 50, 0)
		if err != nil || total != 1 || len(list) != 1 || list[0].ID != w.d2 {
			t.Errorf("departments of the manager: %d %v", total, err)
		}
		list, total, _ = ListDepartments(w.ctx, db, owner.Scope("department.view"), 50, 0)
		if total != 3 || len(list) != 3 {
			t.Errorf("departments of the owner: %d", total)
		}
	})
}

func TestASystemPermissionInADepartmentRowCountsForNothing(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		w := newWorld(t, db)
		id := w.account("mia", "", map[int64]string{w.d1: auth.RoleManager})
		if _, err := db.Exec(w.ctx, `INSERT INTO role_permissions (role, permission, granted) VALUES ('manager', 'server.config', 1)`); err != nil {
			t.Fatal(err)
		}
		if w.grants(id).Has("server.config") {
			t.Error("a row gave a department role a system permission")
		}
		info, _, _ := FindRole(w.ctx, db, auth.RoleManager)
		if err := w.tx(func(tx *store.Tx) error { return SetRolePermissions(w.ctx, tx, info, []string{"server.config"}) }); !errors.Is(err, ErrAboveCeiling) {
			t.Errorf("setting it: %v", err)
		}
	})
}

func TestOverridesStayUnderTheCeiling(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		w := newWorld(t, db)
		user := w.account("ulf", "", map[int64]string{w.d1: auth.RoleUser})
		mgr := w.account("mia", "", map[int64]string{w.d1: auth.RoleManager})
		info, _, _ := FindRole(w.ctx, db, auth.RoleUser)
		if err := w.tx(func(tx *store.Tx) error {
			return SetRolePermissions(w.ctx, tx, info, []string{"presence.view", "call.view"})
		}); err != nil {
			t.Fatal(err)
		}
		g := w.grants(user)
		if !g.Has("call.view") || g.Has("phonebook.view") {
			t.Errorf("user after overrides: %v", g.Permissions())
		}
		if err := w.tx(func(tx *store.Tx) error { return SetRolePermissions(w.ctx, tx, info, []string{"account.edit"}) }); !errors.Is(err, ErrAboveCeiling) {
			t.Errorf("account.edit for users: %v", err)
		}
		minfo, _, _ := FindRole(w.ctx, db, auth.RoleManager)
		perms := RolePermissions(minfo, nil).Names()
		perms = slices.DeleteFunc(perms, func(p string) bool { return p == "extension.edit" })
		if err := w.tx(func(tx *store.Tx) error { return SetRolePermissions(w.ctx, tx, minfo, perms) }); err != nil {
			t.Fatal(err)
		}
		if w.grants(mgr).HasIn("extension.edit", w.d1) {
			t.Error("a removed default is still there")
		}
		oinfo, _, _ := FindRole(w.ctx, db, auth.RoleOwner)
		if err := w.tx(func(tx *store.Tx) error { return SetRolePermissions(w.ctx, tx, oinfo, nil) }); !errors.Is(err, ErrFixedRole) {
			t.Errorf("owner: %v", err)
		}
	})
}

func TestCustomRoles(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		w := newWorld(t, db)
		err := w.tx(func(tx *store.Tx) error {
			return CreateCustomRole(w.ctx, tx, "night_desk", "Night desk", "", auth.RoleReceptionist, []string{"call.view", "call.control"})
		})
		if err != nil {
			t.Fatal(err)
		}
		id := w.account("nora", "", map[int64]string{w.d2: "night_desk"})
		g := w.grants(id)
		if !g.HasIn("call.control", w.d2) || g.Has("presence.view") || g.RankIn(w.d2) != 20 {
			t.Errorf("custom role: %v rank %d", g.Permissions(), g.RankIn(w.d2))
		}
		if err := w.tx(func(tx *store.Tx) error {
			return CreateCustomRole(w.ctx, tx, "night_desk", "Again", "", auth.RoleUser, nil)
		}); !errors.Is(err, ErrRoleKeyTaken) {
			t.Errorf("same key: %v", err)
		}
		if err := w.tx(func(tx *store.Tx) error {
			return CreateCustomRole(w.ctx, tx, "boss", "Boss", "", auth.RoleOwner, nil)
		}); !errors.Is(err, ErrRoleBase) {
			t.Errorf("based on owner: %v", err)
		}
		if err := w.tx(func(tx *store.Tx) error {
			return CreateCustomRole(w.ctx, tx, "sneaky", "Sneaky", "", auth.RoleUser, []string{"account.delete"})
		}); !errors.Is(err, ErrAboveCeiling) {
			t.Errorf("above the base's ceiling: %v", err)
		}
		if err := w.tx(func(tx *store.Tx) error { return DeleteCustomRole(w.ctx, tx, "night_desk") }); !errors.Is(err, ErrRoleInUse) {
			t.Errorf("deleting a role in use: %v", err)
		}
		if err := w.tx(func(tx *store.Tx) error { return DeleteCustomRole(w.ctx, tx, auth.RoleUser) }); !errors.Is(err, ErrBuiltInRole) {
			t.Errorf("deleting a built-in role: %v", err)
		}
	})
}

func TestWhoMayManageWhom(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		w := newWorld(t, db)
		owner := w.grants(w.account("olivia", auth.RoleOwner, nil))
		owner2 := w.grants(w.account("otto", auth.RoleOwner, nil))
		admin := w.grants(w.account("sam", auth.RoleSystemAdmin, nil))
		admin2 := w.grants(w.account("sara", auth.RoleSystemAdmin, nil))
		mgr := w.grants(w.account("mia", "", map[int64]string{w.d2: auth.RoleManager}))
		mgr2 := w.grants(w.account("max", "", map[int64]string{w.d2: auth.RoleManager}))
		user := w.grants(w.account("ulf", "", map[int64]string{w.d2: auth.RoleUser}))
		both := w.grants(w.account("bea", "", map[int64]string{w.d2: auth.RoleUser, w.d3: auth.RoleUser}))
		other := w.grants(w.account("oskar", "", map[int64]string{w.d3: auth.RoleUser}))
		loose := w.grants(w.account("lena", "", nil))

		cases := []struct {
			name          string
			actor, target *Grants
			want          bool
		}{
			{"owner manages a system admin", owner, admin, true},
			{"owner manages another owner", owner, owner2, true},
			{"owner manages itself", owner, owner, false},
			{"system admin manages the owner", admin, owner, false},
			{"system admin manages a system admin", admin, admin2, false},
			{"system admin manages a manager", admin, mgr, true},
			{"manager manages a user of its department", mgr, user, true},
			{"manager manages a peer manager", mgr, mgr2, false},
			{"manager manages a user also in another department", mgr, both, false},
			{"manager manages a user of another department", mgr, other, false},
			{"manager manages an account without department", mgr, loose, false},
			{"manager manages a system admin", mgr, admin, false},
			{"user manages a user", user, both, false},
		}
		for _, c := range cases {
			if got := c.actor.CanManage(c.target, "account.edit"); got != c.want {
				t.Errorf("%s: %v", c.name, got)
			}
		}
		if !mgr.CanAssign(30, w.d2) || mgr.CanAssign(40, w.d2) || mgr.CanAssign(10, w.d3) {
			t.Error("a manager gives roles up to its own rank or outside its department")
		}
		if !admin.CanAssign(40, w.d3) || admin.CanAssignSystemRole() || !owner.CanAssignSystemRole() {
			t.Error("system role assignment")
		}
	})
}

func TestPanelAccessLowersNeverRaises(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		w := newWorld(t, db)
		mgr := w.account("mia", "", map[int64]string{w.d1: auth.RoleManager})
		user := w.account("ulf", "", map[int64]string{w.d1: auth.RoleUser})
		owner := w.account("olivia", auth.RoleOwner, nil)
		set := func(subject string, levels map[string]string) {
			t.Helper()
			if err := w.tx(func(tx *store.Tx) error { return SetPanelRows(w.ctx, tx, subject, levels) }); err != nil {
				t.Fatal(err)
			}
		}
		set(RoleSubject(auth.RoleManager), map[string]string{"users": "read", "recordings": "none"})
		g := w.grants(mgr)
		if !g.Has("account.view") || g.Has("account.edit") || g.Has("account.create") || g.Has("recording.view") {
			t.Errorf("manager with users read: %v", g.Permissions())
		}
		if g.PanelLevel("users") != LevelRead || g.PanelLevel("recordings") != LevelNone || g.PanelLevel("extensions") != LevelWrite {
			t.Errorf("levels %s %s %s", g.PanelLevel("users"), g.PanelLevel("recordings"), g.PanelLevel("extensions"))
		}
		set(AccountSubject(mgr), map[string]string{"users": "write"})
		if g := w.grants(mgr); !g.Has("account.edit") {
			t.Error("the account's row does not win over the role's")
		}
		set(AccountSubject(user), map[string]string{"users": "write"})
		if g := w.grants(user); g.Has("account.edit") || g.PanelLevel("users") != LevelNone {
			t.Error("panel access raised a user")
		}
		set(RoleSubject(auth.RoleOwner), map[string]string{"settings": "none"})
		set(AccountSubject(owner), map[string]string{"settings": "none"})
		if !w.grants(owner).Has("server.config") {
			t.Error("panel access capped the owner")
		}
		if err := w.tx(func(tx *store.Tx) error { return SetPanelRows(w.ctx, tx, "role:x", map[string]string{"nope": "read"}) }); !errors.Is(err, ErrUnknownSection) {
			t.Errorf("unknown section: %v", err)
		}
	})
}

func TestTokenLimitsAndDisabledAccounts(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		w := newWorld(t, db)
		id := w.account("mia", "", map[int64]string{w.d1: auth.RoleManager})
		g := w.grants(id)
		g.Restrict([]string{"account.view", "server.config"}, true)
		if !g.Has("account.view") || g.Has("account.edit") || g.Has("server.config") || !g.ReadOnly {
			t.Errorf("token-limited grants: %v", g.Permissions())
		}
		if _, err := db.Exec(w.ctx, `UPDATE accounts SET status = 'disabled' WHERE id = ?`, id); err != nil {
			t.Fatal(err)
		}
		if p := w.grants(id).Permissions(); len(p) != 0 {
			t.Errorf("a disabled account holds %v", p)
		}
		if _, err := Load(w.ctx, db, 9999); !errors.Is(err, ErrNoAccount) {
			t.Errorf("no account: %v", err)
		}
	})
}

func TestDirectoryAndMultiCompany(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		w := newWorld(t, db)
		if _, err := db.Exec(w.ctx, `UPDATE departments SET published = 1 WHERE id = ?`, w.d3); err != nil {
			t.Fatal(err)
		}
		uid := w.account("ulf", "", map[int64]string{w.d2: auth.RoleUser})
		g := w.grants(uid)
		pub, _ := PublishedDepartments(w.ctx, db)
		if s := g.Directory(pub, false); !slices.Equal(s.IDs, []int64{w.d2, w.d3}) {
			t.Errorf("single company: %+v", s)
		}
		if s := g.Directory(pub, true); !slices.Equal(s.IDs, []int64{w.d2}) {
			t.Errorf("multi-company sees a published company: %+v", s)
		}

		// Two departments for one account block the switch
		w.account("bea", "", map[int64]string{w.d2: auth.RoleUser, w.d3: auth.RoleUser})
		if err := w.tx(func(tx *store.Tx) error { return SetMultiCompany(w.ctx, tx, true) }); !errors.Is(err, ErrManyMemberships) {
			t.Errorf("switch with two memberships: %v", err)
		}
		if _, err := db.Exec(w.ctx, `DELETE FROM memberships WHERE department_id = ?`, w.d3); err != nil {
			t.Fatal(err)
		}
		if err := w.tx(func(tx *store.Tx) error { return SetMultiCompany(w.ctx, tx, true) }); err != nil {
			t.Fatal(err)
		}
		if on, _ := MultiCompany(w.ctx, db); !on {
			t.Fatal("not on")
		}
		if err := w.tx(func(tx *store.Tx) error { return SetMembership(w.ctx, tx, uid, w.d3, auth.RoleUser) }); !errors.Is(err, ErrOneDepartment) {
			t.Errorf("second department in multi-company mode: %v", err)
		}
		if err := w.tx(func(tx *store.Tx) error { return SetMembership(w.ctx, tx, uid, w.d2, auth.RoleReceptionist) }); err != nil {
			t.Errorf("changing the role in the one department: %v", err)
		}

		// Number ranges may not overlap in multi-company mode
		save := func(id int64, start, end string) error {
			d, _, _ := GetDepartment(w.ctx, db, id)
			d.NumberRangeStart, d.NumberRangeEnd = start, end
			return w.tx(func(tx *store.Tx) error { return UpdateDepartment(w.ctx, tx, d) })
		}
		if err := save(w.d2, "200", "299"); err != nil {
			t.Fatal(err)
		}
		if err := save(w.d3, "250", "350"); !errors.Is(err, ErrRangesOverlap) {
			t.Errorf("overlap: %v", err)
		}
		if err := save(w.d3, "300", "399"); err != nil {
			t.Errorf("next range: %v", err)
		}
		if err := save(w.d3, "399", "300"); !errors.Is(err, ErrNumberRange) {
			t.Errorf("reversed: %v", err)
		}
	})
}

func TestDepartmentRules(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		w := newWorld(t, db)
		if err := w.tx(func(tx *store.Tx) error { _, err := CreateDepartment(w.ctx, tx, Department{Name: "sales"}); return err }); !errors.Is(err, ErrDepartmentNameTaken) {
			t.Errorf("same name in other case: %v", err)
		}
		if err := w.tx(func(tx *store.Tx) error { return DeleteDepartment(w.ctx, tx, w.d1) }); !errors.Is(err, ErrDefaultDepartment) {
			t.Errorf("deleting the default: %v", err)
		}
		w.account("ulf", "", map[int64]string{w.d2: auth.RoleUser})
		if err := w.tx(func(tx *store.Tx) error { return DeleteDepartment(w.ctx, tx, w.d2) }); !errors.Is(err, ErrDepartmentNotEmpty) {
			t.Errorf("deleting with members: %v", err)
		}
		if err := w.tx(func(tx *store.Tx) error { return DeleteDepartment(w.ctx, tx, w.d3) }); err != nil {
			t.Errorf("deleting an empty one: %v", err)
		}
	})
}

func TestNavShowsWhatTheAccountMaySee(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		w := newWorld(t, db)
		t1 := func(k string) string { return k }
		areaIDs := func(g *Grants) []string {
			var out []string
			for _, a := range Nav(g, t1) {
				out = append(out, a.ID)
			}
			return out
		}
		entryIDs := func(g *Grants, area string) []string {
			var out []string
			for _, a := range Nav(g, t1) {
				if a.ID != area {
					continue
				}
				for _, e := range a.Entries {
					out = append(out, e.ID)
				}
			}
			return out
		}
		tabIDs := func(g *Grants, area, entry string) []string {
			var out []string
			for _, a := range Nav(g, t1) {
				if a.ID != area {
					continue
				}
				for _, e := range a.Entries {
					if e.ID != entry {
						continue
					}
					for _, tab := range e.Tabs {
						out = append(out, tab.ID)
					}
				}
			}
			return out
		}

		// 1. Plain user: sees only the Phone area (no rail), with every personal page reachable.
		user := w.grants(w.account("ulf", "", map[int64]string{w.d1: auth.RoleUser}))
		if got := areaIDs(user); !slices.Equal(got, []string{"phone"}) {
			t.Errorf("plain user areas: %v, want [phone]", got)
		}
		for _, want := range []string{"phone-caller", "phone-chat", "phone-meetings", "phone-queues", "phone-status", "phone-voicemail", "phone-fax", "phone-recordings", "phone-transcripts", "phone-calls", "phone-click-to-call"} {
			if !slices.Contains(entryIDs(user, "phone"), want) {
				t.Errorf("plain user lacks phone entry %s", want)
			}
		}

		// 2. Department supervisor (one department): Phone and Supervisor only, no Admin.
		if err := w.tx(func(tx *store.Tx) error {
			return CreateCustomRole(w.ctx, tx, "dept_supervisor", "Department supervisor", "", auth.RoleManager, []string{
				"call.view", "call.control", "call.listen",
				"queue.view", "queue.agents", "parking.view",
				"presence.view", "status.edit",
				"recording.view", "fax.view", "report.view",
			})
		}); err != nil {
			t.Fatal(err)
		}
		sup := w.grants(w.account("sven", "", map[int64]string{w.d2: "dept_supervisor"}))
		if got := areaIDs(sup); !slices.Equal(got, []string{"phone", "supervisor"}) {
			t.Errorf("department supervisor areas: %v, want [phone supervisor]", got)
		}
		if got := entryIDs(sup, "supervisor"); !slices.Equal(got, []string{"live", "wallboard", "calls", "reports"}) {
			t.Errorf("department supervisor entries: %v", got)
		}
		if got := tabIDs(sup, "supervisor", "live"); !slices.Equal(got, []string{"live-calls", "queue-monitor", "statuses", "switchboard", "parking"}) {
			t.Errorf("department supervisor live tabs: %v", got)
		}
		if got := tabIDs(sup, "supervisor", "calls"); !slices.Equal(got, []string{"call-log", "recordings", "transcripts", "faxes"}) {
			t.Errorf("department supervisor calls tabs: %v", got)
		}
		if sup.Has("account.view") || sup.Has("server.config") || sup.HasIn("call.view", w.d3) {
			t.Error("department supervisor escaped its role or department")
		}

		// 3. Owner: sees all three areas and all entries and tabs.
		owner := w.grants(w.account("olivia", auth.RoleOwner, nil))
		if got := areaIDs(owner); !slices.Equal(got, []string{"phone", "supervisor", "admin"}) {
			t.Errorf("owner areas: %v", got)
		}
		if got := entryIDs(owner, "admin"); !slices.Equal(got, []string{"admin-home", "people", "incoming-calls", "lines", "devices", "messaging", "settings"}) {
			t.Errorf("owner admin entries: %v", got)
		}
		if got := tabIDs(owner, "admin", "settings"); len(got) != 8 {
			t.Errorf("owner settings sections: %d (%v), want 8", len(got), got)
		}

		// 4. Panel access none removes the tab and updates the entry's landing href.
		mid := w.account("mia", "", map[int64]string{w.d1: auth.RoleManager})
		if !slices.Contains(tabIDs(w.grants(mid), "admin", "people"), "users") {
			t.Error("a manager lacks users")
		}
		if err := w.tx(func(tx *store.Tx) error {
			return SetPanelRows(w.ctx, tx, AccountSubject(mid), map[string]string{"users": "none"})
		}); err != nil {
			t.Fatal(err)
		}
		mg := w.grants(mid)
		if slices.Contains(tabIDs(mg, "admin", "people"), "users") {
			t.Error("panel access none still shows users")
		}
		for _, a := range Nav(mg, t1) {
			if a.ID == "admin" {
				for _, e := range a.Entries {
					if e.ID == "people" && e.Href != "/admin/people/extensions" {
						t.Errorf("people href with users hidden: %s, want /admin/people/extensions", e.Href)
					}
				}
			}
		}

		// No area or entry is ever empty.
		for _, g := range []*Grants{user, sup, owner, mg} {
			for _, a := range Nav(g, t1) {
				if len(a.Entries) == 0 {
					t.Errorf("empty area %s", a.ID)
				}
			}
		}
	})
}
