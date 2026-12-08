package console

import (
	"context"
	"encoding/json"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/ari"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/fake"
	"github.com/neodeskapp/neopbx/neopbx-server/backup"
	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/certs"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/auditlog"
	"github.com/neodeskapp/neopbx/neopbx-server/console/config"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/overview"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	iclock "github.com/neodeskapp/neopbx/neopbx-server/internal/clock"
	"github.com/neodeskapp/neopbx/neopbx-server/live"
	"github.com/neodeskapp/neopbx/neopbx-server/pbx"
	"github.com/neodeskapp/neopbx/neopbx-server/storage"
	"github.com/neodeskapp/neopbx/neopbx-server/updater/updatertest"
	"github.com/neodeskapp/neopbx/neopbx-server/voicemail"
)

func homeAttentionMap(t *testing.T, data map[string]any) map[string]map[string]any {
	t.Helper()
	out := map[string]map[string]any{}
	list, ok := data["attention"].([]any)
	if !ok {
		t.Fatalf("attention is not an array: %#v", data["attention"])
	}
	for _, raw := range list {
		item := raw.(map[string]any)
		out[item["kind"].(string)] = item
	}
	return out
}

func homeStepMap(t *testing.T, data map[string]any) map[string]map[string]any {
	t.Helper()
	setup := data["setup"].(map[string]any)
	out := map[string]map[string]any{}
	for _, raw := range setup["steps"].([]any) {
		step := raw.(map[string]any)
		out[step["key"].(string)] = step
	}
	return out
}

func setHealthyDisks(t *testing.T) {
	t.Helper()
	old := overview.HomeDisks
	overview.HomeDisks = func(*config.Config, storage.Thresholds) []storage.Disk {
		return []storage.Disk{{Path: "/var/lib/neopbx", TotalBytes: 100 << 30, FreeBytes: 60 << 30, FreePercent: 60, State: storage.StateOK}}
	}
	t.Cleanup(func() { overview.HomeDisks = old })
}

func TestHomeSetupGuideProgressesFromServerState(t *testing.T) {
	setHealthyDisks(t)
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		schema := newSchemaCheck(t)
		owner := s.setup()
		deptID := firstDepartment(t, owner)

		// Brand-new system: 0 of 4 steps done, mode = setup.
		h := owner.do("GET", "/api/console/home", nil).want(t, 200, "fresh").data()
		schema.want(h, "ConsoleHome")
		if h["mode"] != overview.HomeModeSetup {
			t.Fatalf("fresh mode = %v, want setup", h["mode"])
		}
		setup := h["setup"].(map[string]any)
		if setup["done"] != float64(0) || setup["count"] != float64(4) {
			t.Fatalf("fresh setup = %v", setup)
		}

		// Step 1: connect an enabled line.
		trunkID := owner.do("POST", "/api/trunks", map[string]any{
			"name": "Main line", "template_id": "generic", "transport": "udp", "enabled": true,
			"settings": map[string]any{"mode": "address", "host": "192.0.2.10"},
		}).want(t, 201, "trunk").data()["id"].(string)
		h = owner.do("GET", "/api/console/home", nil).want(t, 200, "after line").data()
		if h["mode"] != overview.HomeModeSetup {
			t.Fatalf("after line mode = %v, want setup", h["mode"])
		}
		steps := homeStepMap(t, h)
		if !steps["connect_line"]["done"].(bool) || steps["add_numbers"]["done"].(bool) {
			t.Fatalf("after line steps = %v", steps)
		}

		// Step 2: add a number (DID) without a destination yet.
		didID := owner.do("POST", "/api/dids", map[string]any{
			"number": "+493023125100", "trunk_id": trunkID, "department_id": deptID, "name": "Main number",
		}).want(t, 201, "did").data()["id"].(string)
		h = owner.do("GET", "/api/console/home", nil).want(t, 200, "after did").data()
		if h["setup"].(map[string]any)["done"] != float64(2) || h["mode"] != overview.HomeModeSetup {
			t.Fatalf("after did = %v", h["setup"])
		}

		// Step 3: add a person's extension.
		extID := owner.do("POST", "/api/extensions", map[string]any{
			"number": "200", "name": "Olivia", "department_id": deptID,
		}).want(t, 201, "ext").data()["id"].(string)
		h = owner.do("GET", "/api/console/home", nil).want(t, 200, "after ext").data()
		if h["setup"].(map[string]any)["done"] != float64(3) || h["mode"] != overview.HomeModeSetup {
			t.Fatalf("after ext = %v", h["setup"])
		}

		// Step 4: decide what happens to incoming calls on the DID.
		owner.do("PATCH", "/api/dids/"+didID, map[string]any{
			"destination": map[string]any{"kind": "extension", "id": extID},
		}).want(t, 200, "route did")
		h = owner.do("GET", "/api/console/home", nil).want(t, 200, "after route").data()
		if h["setup"].(map[string]any)["done"] != float64(4) || h["mode"] != overview.HomeModeRunning {
			t.Fatalf("after route: mode=%v setup=%v", h["mode"], h["setup"])
		}
	})
}

func TestHomePermissionsDepartmentsAndMultiCompanyIsolation(t *testing.T) {
	setHealthyDisks(t)
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		owner.stepUp(ownerPassword)

		salesID := s.department(owner, "Sales")
		supportID := s.department(owner, "Support")

		// Accounts in two departments.
		s.addUser(owner, "sales_mgr", salesID, "manager")
		s.addUser(owner, "support_mgr", supportID, "manager")
		salesUserID := s.addUser(owner, "sales_rep", salesID, "user")
		supportUserID := s.addUser(owner, "support_rep", supportID, "user")
		s.addUser(owner, "plain_user", salesID, "user")

		// Custom role with ONLY account.view (in Admin area, cannot see lines, devices, voicemail, backups, settings, audit).
		owner.do("POST", "/api/roles", map[string]any{
			"key": "accounts_only", "name": "Accounts only", "base_role": "manager",
			"permissions": []string{"account.view"},
		}).want(t, 201, "custom role")
		s.addUser(owner, "acct_admin", salesID, "accounts_only")

		// Pure supervisor custom role (Supervisor area only, no Admin area entries).
		owner.do("POST", "/api/roles", map[string]any{
			"key": "pure_sup", "name": "Pure supervisor", "base_role": "user",
			"permissions": []string{"call.view"},
		}).want(t, 201, "sup role")
		s.addUser(owner, "sup_only", salesID, "pure_sup")

		// Sales gets a disabled trunk, an extension with no device, a DID with routing, and a full voicemail box.
		salesTrunkID := owner.do("POST", "/api/trunks", map[string]any{
			"name": "Sales line", "template_id": "generic", "transport": "udp", "enabled": false,
			"settings": map[string]any{"mode": "address", "host": "192.0.2.11"},
		}).want(t, 201, "sales trunk").data()["id"].(string)
		owner.do("PUT", "/api/trunks/"+salesTrunkID+"/departments", map[string]any{
			"departments": []map[string]any{{"department_id": salesID}},
		}).want(t, 200, "assign sales trunk")
		// Unassigned trunk (visible to department admins in single-company mode, hidden in multi-company mode).
		owner.do("POST", "/api/trunks", map[string]any{
			"name": "Shared carrier", "template_id": "generic", "transport": "udp", "enabled": false,
			"settings": map[string]any{"mode": "address", "host": "192.0.2.12"},
		}).want(t, 201, "shared trunk")

		salesExtID := owner.do("POST", "/api/extensions", map[string]any{
			"number": "401", "name": "Sales Rep", "department_id": salesID, "account_id": salesUserID,
		}).want(t, 201, "sales ext").data()["id"].(string)
		owner.do("POST", "/api/dids", map[string]any{
			"number": "+493023125401", "trunk_id": salesTrunkID, "department_id": salesID,
			"destination": map[string]any{"kind": "extension", "id": salesExtID},
		}).want(t, 201, "sales did")

		// Support gets an unreachable person (device offline) and no DID/routing yet.
		supportExtID := owner.do("POST", "/api/extensions", map[string]any{
			"number": "301", "name": "Support Rep", "department_id": supportID, "account_id": supportUserID,
		}).want(t, 201, "support ext").data()["id"].(string)
		owner.do("POST", "/api/devices", map[string]any{
			"extension_id": supportExtID, "name": "Support desk", "kind": "desk_phone",
		}).want(t, 201, "support dev")

		// Fill a voicemail box in Sales only (max_messages = 1, 1 message).
		ctx := context.Background()
		vmBox, err := voicemail.EnsureBoxes(ctx, db, voicemail.DeliveryNotify, s.clock.Now())
		if err != nil || !vmBox {
			t.Fatalf("ensure boxes: %v %v", vmBox, err)
		}
		var salesBoxID int64
		if err := db.QueryRow(ctx, `SELECT id FROM voicemail_boxes WHERE extension_id = ?`, salesExtID).Scan(&salesBoxID); err != nil {
			t.Fatal(err)
		}
		if _, err := db.Exec(ctx, `UPDATE voicemail_boxes SET max_messages = 1 WHERE id = ?`, salesBoxID); err != nil {
			t.Fatal(err)
		}
		nowVal := store.TimeValue(s.clock.Now())
		if _, err := db.Exec(ctx, `INSERT INTO voicemail_messages (box_id, call_id, caller_number, caller_name, received_at, duration_ms, size_bytes, file)
			VALUES (?, 'c-1', '+493023125999', 'Caller', ?, 10000, 1024, 'v.wav')`, salesBoxID, nowVal); err != nil {
			t.Fatal(err)
		}

		// Record a failed backup and a Sales-only audit entry.
		failedOp, _ := json.Marshal(backup.Operation{Kind: "backup", Trigger: "schedule", State: "failed", ErrorCode: "backup_upload_failed", FinishedAt: s.clock.Now()})
		if err := db.SetConfig(ctx, "backup.last_operation", string(failedOp)); err != nil {
			t.Fatal(err)
		}
		salesDeptInt := parseInt64(t, salesID)
		supportDeptInt := parseInt64(t, supportID)
		if err := auditlog.Write(ctx, db, auditlog.Actor{Name: "sales_mgr"}, auditlog.Entry{
			Action: "phonebook.created", TargetType: "phonebook", TargetID: "1", DepartmentID: salesDeptInt,
			Details: map[string]any{"name": "Sales secret contact"},
		}); err != nil {
			t.Fatal(err)
		}
		if err := auditlog.Write(ctx, db, auditlog.Actor{Name: "support_mgr"}, auditlog.Entry{
			Action: "phonebook.created", TargetType: "phonebook", TargetID: "2", DepartmentID: supportDeptInt,
			Details: map[string]any{"name": "Support secret contact"},
		}); err != nil {
			t.Fatal(err)
		}

		// Signed-out -> 401.
		s.client("192.0.2.50").do("GET", "/api/console/home", nil).want(t, 401, "signed out")

		// Plain user and pure supervisor -> 403.
		s.login("plain_user", "plain_user-password", "192.0.2.51").do("GET", "/api/console/home", nil).want(t, 403, "plain user")
		s.login("sup_only", "sup_only-password", "192.0.2.52").do("GET", "/api/console/home", nil).want(t, 403, "pure supervisor")

		// Accounts-only admin learns nothing about lines, people devices, voicemail, backups, server settings, or audit.
		acctClient := s.login("acct_admin", "acct_admin-password", "192.0.2.53")
		ah := acctClient.do("GET", "/api/console/home", nil).want(t, 200, "acct admin").data()
		if len(ah["attention"].([]any)) != 0 {
			t.Fatalf("accounts-only admin saw attention items: %v", ah["attention"])
		}
		aFigs := ah["figures"].(map[string]any)
		if aFigs["people"] != nil || aFigs["lines"] != nil || aFigs["live_calls"] != nil || aFigs["version"] != nil {
			t.Fatalf("accounts-only admin saw figures: %v", aFigs)
		}
		if ah["recent_activity"] != nil {
			t.Fatalf("accounts-only admin saw audit activity: %v", ah["recent_activity"])
		}
		aSteps := homeStepMap(t, ah)
		if len(aSteps) != 1 || aSteps["add_people"] == nil {
			t.Fatalf("accounts-only admin steps = %v", aSteps)
		}

		// Sales manager sees ONLY Sales data (never Support, never backup/server alerts).
		salesMgr := s.login("sales_mgr", "sales_mgr-password", "192.0.2.54")
		sh := salesMgr.do("GET", "/api/console/home", nil).want(t, 200, "sales mgr").data()
		sAtt := homeAttentionMap(t, sh)
		if sAtt[overview.AttentionBackupFailed] != nil || sAtt[overview.AttentionPhoneEngineOff] != nil {
			t.Fatalf("sales mgr leaked system alerts: %v", sAtt)
		}
		if sAtt[overview.AttentionVoicemailFull] == nil || sAtt[overview.AttentionPeopleUnreachable] == nil {
			t.Fatalf("sales mgr missing own alerts: %v", sAtt)
		}
		if got := sAtt[overview.AttentionPeopleUnreachable]["details"].(map[string]any); got["no_device"] != "1" || got["offline"] != "0" {
			t.Fatalf("sales mgr people alert leaked support: %v", got)
		}
		if sh["figures"].(map[string]any)["people"].(map[string]any)["count"] != float64(1) {
			t.Fatalf("sales mgr people total = %v", sh["figures"])
		}
		if sh["figures"].(map[string]any)["version"] != nil {
			t.Fatalf("sales mgr saw version figure: %v", sh["figures"])
		}
		// Single-company mode: Sales sees Sales line + unassigned Shared carrier (2 trunks).
		if sh["figures"].(map[string]any)["lines"].(map[string]any)["count"] != float64(2) {
			t.Fatalf("single-company sales lines = %v", sh["figures"].(map[string]any)["lines"])
		}
		for _, raw := range sh["recent_activity"].([]any) {
			if raw.(map[string]any)["summary"] == "Support secret contact" {
				t.Fatalf("sales mgr leaked support audit entry: %v", raw)
			}
		}

		// Support manager sees ONLY Support data (never Sales voicemail full, never Sales line, never Sales audit).
		supportMgr := s.login("support_mgr", "support_mgr-password", "192.0.2.55")
		suph := supportMgr.do("GET", "/api/console/home", nil).want(t, 200, "support mgr").data()
		supAtt := homeAttentionMap(t, suph)
		if supAtt[overview.AttentionVoicemailFull] != nil {
			t.Fatalf("support mgr leaked sales voicemail alert: %v", supAtt)
		}
		if got := supAtt[overview.AttentionPeopleUnreachable]["details"].(map[string]any); got["offline"] != "1" || got["no_device"] != "0" {
			t.Fatalf("support mgr people alert leaked sales: %v", got)
		}
		if suph["mode"] != overview.HomeModeSetup {
			t.Fatalf("support mgr should see setup mode (no DID/routing in Support), got %v", suph["mode"])
		}
		for _, raw := range suph["recent_activity"].([]any) {
			if raw.(map[string]any)["summary"] == "Sales secret contact" {
				t.Fatalf("support mgr leaked sales audit entry: %v", raw)
			}
		}

		// Switch on multi-company mode: unassigned trunk disappears from both companies!
		if err := db.SetConfig(ctx, access.MultiCompanyKey, "1"); err != nil {
			t.Fatal(err)
		}
		schema := newSchemaCheck(t)
		shMulti := salesMgr.do("GET", "/api/console/home", nil).want(t, 200, "sales multi").data()
		schema.want(shMulti, "ConsoleHome")
		if shMulti["figures"].(map[string]any)["lines"].(map[string]any)["count"] != float64(1) {
			t.Fatalf("multi-company sales saw unassigned trunk: %v", shMulti["figures"].(map[string]any)["lines"])
		}
		supMulti := supportMgr.do("GET", "/api/console/home", nil).want(t, 200, "support multi").data()
		if supMulti["figures"].(map[string]any)["lines"].(map[string]any)["count"] != float64(0) {
			t.Fatalf("multi-company support saw unassigned/sales trunk: %v", supMulti["figures"].(map[string]any)["lines"])
		}
		supMultiAtt := homeAttentionMap(t, supMulti)
		if supMultiAtt[overview.AttentionLinesOff] != nil {
			t.Fatalf("multi-company support saw lines_off for another company's trunk: %v", supMultiAtt)
		}
	})
}

func TestHomeDetectsAllNineAttentionConditionsAndClearsThem(t *testing.T) {
	trustTestKey(t)
	src := updatertest.New(t)
	src.Add("9.10.0", "", false, updatertest.Script("9.10.0", "", 0))

	eachDB(t, func(t *testing.T, db *store.DB) {
		ctx := context.Background()
		diskState := storage.StateLow
		diskFree := 10
		oldDisks := overview.HomeDisks
		overview.HomeDisks = func(*config.Config, storage.Thresholds) []storage.Disk {
			return []storage.Disk{{Path: "/var/lib/neopbx", TotalBytes: 100 << 30, FreeBytes: int64(diskFree) << 30, FreePercent: diskFree, State: diskState}}
		}
		t.Cleanup(func() { overview.HomeDisks = oldDisks })

		// Build server with a real live.Hub and disconnected pbx.Service so we can test phone engine down and trunk down.
		var hub *live.Hub
		var certMgr *certs.Manager
		schema := newSchemaCheck(t)
		s := newServerWith(t, db, map[string]string{
			"NEOPBX_UPDATE_SOURCE": src.URL + "/repos/neodeskapp/neopbx",
			"NEOPBX_INSTALL_KIND":  "native",
		}, func(o *Options) {
			hub = live.NewHub(live.Options{Bus: o.Bus, Now: o.Now})
			hubCtx, cancelHub := context.WithCancel(context.Background())
			go hub.Run(hubCtx)
			t.Cleanup(cancelHub)
			o.Live = hub
			svc, err := pbx.New(pbx.Options{
				ConfigDir: t.TempDir(),
				Source:    emptyPBXSource{},
				Control:   &pbxControl{down: true},
				Link:      &disconnectedPBXLink{Fake: fake.New(iclock.Real(), fake.Options{}), out: make(chan asterisk.Event, 4)},
			})
			if err != nil {
				t.Fatal(err)
			}
			svc.Start(context.Background())
			t.Cleanup(svc.Stop)
			o.PBX = svc
			m, err := certs.NewManager(certs.Options{
				DataDir: o.Config.DataDir,
				Clock:   testClock{Clock: iclock.Real(), c: o.Now},
				Load:    func(context.Context) (certs.Settings, error) { return o.Config.CertSettings(), nil },
			})
			if err != nil {
				t.Fatal(err)
			}
			if err := m.Load(context.Background()); err != nil {
				t.Fatal(err)
			}
			certMgr = m
			o.Certs = m
		})
		_ = certMgr
		owner := s.setup()
		owner.stepUp(ownerPassword)
		deptID := firstDepartment(t, owner)

		// 1. Trigger update_ready via /api/system/updates/check.
		owner.do("POST", "/api/system/updates/check", nil).want(t, 200, "check updates")

		// 2. Enabled trunk that reports down on live hub + disabled trunk.
		upTrunkID := owner.do("POST", "/api/trunks", map[string]any{
			"name": "Primary carrier", "template_id": "generic", "transport": "udp", "enabled": true,
			"settings": map[string]any{"mode": "address", "host": "192.0.2.20"},
		}).want(t, 201, "primary trunk").data()["id"].(string)
		owner.do("POST", "/api/trunks", map[string]any{
			"name": "Backup carrier", "template_id": "generic", "transport": "udp", "enabled": false,
			"settings": map[string]any{"mode": "address", "host": "192.0.2.21"},
		}).want(t, 201, "backup trunk")
		hub.TrunksRegistered(map[string]live.Registration{
			"trk-" + upTrunkID: {Status: "Rejected"},
		})
		if err := hub.Sync(ctx); err != nil {
			t.Fatal(err)
		}

		// 3. People unreachable: one with no device, one with offline device.
		u1 := s.addUser(owner, "alice", deptID, "user")
		u2 := s.addUser(owner, "bob", deptID, "user")
		owner.do("POST", "/api/extensions", map[string]any{
			"number": "201", "name": "Alice", "department_id": deptID, "account_id": u1,
		}).want(t, 201, "alice ext")
		ext2 := owner.do("POST", "/api/extensions", map[string]any{
			"number": "202", "name": "Bob", "department_id": deptID, "account_id": u2,
		}).want(t, 201, "bob ext").data()["id"].(string)
		owner.do("POST", "/api/devices", map[string]any{
			"extension_id": ext2, "name": "Bob phone", "kind": "desk_phone",
		}).want(t, 201, "bob dev")

		// 4. Voicemail nearly full (4 of 5 = 80%).
		if _, err := voicemail.EnsureBoxes(ctx, db, voicemail.DeliveryNotify, s.clock.Now()); err != nil {
			t.Fatal(err)
		}
		var bobBoxID int64
		if err := db.QueryRow(ctx, `SELECT id FROM voicemail_boxes WHERE extension_id = ?`, ext2).Scan(&bobBoxID); err != nil {
			t.Fatal(err)
		}
		if _, err := db.Exec(ctx, `UPDATE voicemail_boxes SET max_messages = 5 WHERE id = ?`, bobBoxID); err != nil {
			t.Fatal(err)
		}
		nowVal := store.TimeValue(s.clock.Now())
		for i := 0; i < 4; i++ {
			if _, err := db.Exec(ctx, `INSERT INTO voicemail_messages (box_id, call_id, caller_number, caller_name, received_at, duration_ms, size_bytes, file)
				VALUES (?, ?, '+493023125999', 'Caller', ?, 5000, 512, 'm.wav')`, bobBoxID, "vm-"+string(rune('a'+i)), nowVal); err != nil {
				t.Fatal(err)
			}
		}

		// 5. Overdue daily backup schedule (updated 30 hours ago, no recent backup).
		sch, _ := json.Marshal(backup.Schedule{Enabled: true, Frequency: backup.Daily, Time: "02:30", KeepCount: 7, KeepDays: 30})
		oldTime := store.TimeValue(s.clock.Now().Add(-30 * time.Hour))
		if _, err := db.Exec(ctx, `INSERT INTO server_config (key, value, updated_at) VALUES ('backup.schedule', ?, ?)`, string(sch), oldTime); err != nil {
			t.Fatal(err)
		}

		// 6. Mail failing in outbox.
		if _, err := db.Exec(ctx, `INSERT INTO mail_queue (kind, recipient, subject, status, attempts, next_attempt_at, last_error, created_at, updated_at)
			VALUES ('test', 'owner@example.com', 'Test', 'failed', 8, ?, 'connection refused', ?, ?)`, nowVal, nowVal, nowVal); err != nil {
			t.Fatal(err)
		}

		// 7. Certificate expiring soon (advance clock to 10 days before NotAfter; sign in again as the clock moved past session lifetime).
		certStatus := certMgr.Status()
		if certStatus.Active == nil {
			t.Fatal("expected active self-signed cert")
		}
		s.clock.Add(certStatus.Active.NotAfter.Sub(s.clock.Now()) - 10*24*time.Hour)
		owner = s.login("olivia", ownerPassword, "192.0.2.10")
		// Refresh mail failure updated_at so it's still within 7 days of moved clock.
		freshVal := store.TimeValue(s.clock.Now().Add(-1 * time.Hour))
		if _, err := db.Exec(ctx, `UPDATE mail_queue SET updated_at = ?`, freshVal); err != nil {
			t.Fatal(err)
		}

		h := owner.do("GET", "/api/console/home", nil).want(t, 200, "all alerts").data()
		schema.want(h, "ConsoleHome")
		att := homeAttentionMap(t, h)
		for _, wantKind := range []string{
			overview.AttentionPhoneEngineDown,
			overview.AttentionLinesDown,
			overview.AttentionLinesOff,
			overview.AttentionPeopleUnreachable,
			overview.AttentionVoicemailFull,
			overview.AttentionBackupOverdue,
			overview.AttentionUpdateReady,
			overview.AttentionCertificateExpiring,
			overview.AttentionDiskLow,
			overview.AttentionMailFailing,
		} {
			if att[wantKind] == nil {
				t.Errorf("missing attention item %q; got %v", wantKind, att)
			}
		}
		if att[overview.AttentionPhoneEngineDown]["severity"] != overview.SeverityCritical {
			t.Errorf("phone engine down severity = %v", att[overview.AttentionPhoneEngineDown])
		}
		if att[overview.AttentionVoicemailFull]["severity"] != overview.SeverityWarning {
			t.Errorf("nearly full voicemail severity = %v", att[overview.AttentionVoicemailFull])
		}
		if h["figures"].(map[string]any)["version"].(map[string]any)["available"] != "9.10.0" {
			t.Errorf("version available = %v", h["figures"].(map[string]any)["version"])
		}

		// Escalate disk to full, certificate to expired, backup to failed, and clear mail by recording a newer sent mail.
		diskState, diskFree = storage.StateFull, 2
		s.clock.Add(15 * 24 * time.Hour)
		owner = s.login("olivia", ownerPassword, "192.0.2.10")
		failedOp, _ := json.Marshal(backup.Operation{Kind: "backup", Trigger: "schedule", State: "failed", ErrorCode: "backup_upload_failed", FinishedAt: s.clock.Now()})
		if err := db.SetConfig(ctx, "backup.last_operation", string(failedOp)); err != nil {
			t.Fatal(err)
		}
		sentAt := store.TimeValue(s.clock.Now())
		if _, err := db.Exec(ctx, `INSERT INTO mail_queue (kind, recipient, subject, status, attempts, next_attempt_at, last_error, created_at, sent_at, updated_at)
			VALUES ('test', 'owner@example.com', 'Recovered', 'sent', 1, ?, '', ?, ?, ?)`, sentAt, sentAt, sentAt, sentAt); err != nil {
			t.Fatal(err)
		}

		h2 := owner.do("GET", "/api/console/home", nil).want(t, 200, "escalated").data()
		schema.want(h2, "ConsoleHome")
		att2 := homeAttentionMap(t, h2)
		if att2[overview.AttentionDiskFull] == nil || att2[overview.AttentionDiskLow] != nil {
			t.Errorf("expected disk_full, got %v", att2)
		}
		if att2[overview.AttentionCertificateExpired] == nil || att2[overview.AttentionCertificateExpiring] != nil {
			t.Errorf("expected certificate_expired, got %v", att2)
		}
		if att2[overview.AttentionBackupFailed] == nil || att2[overview.AttentionBackupOverdue] != nil {
			t.Errorf("expected backup_failed replacing overdue, got %v", att2)
		}
		if att2[overview.AttentionMailFailing] != nil {
			t.Errorf("mail_failing should clear after newer sent mail, got %v", att2[overview.AttentionMailFailing])
		}
	})
}

func firstDepartment(t *testing.T, owner *client) string {
	t.Helper()
	items := owner.do("GET", "/api/departments", nil).want(t, 200, "depts").items()
	return items[0].(map[string]any)["id"].(string)
}

func parseInt64(t *testing.T, s string) int64 {
	t.Helper()
	var n int64
	for _, c := range s {
		n = n*10 + int64(c-'0')
	}
	return n
}

type testClock struct {
	iclock.Clock
	c func() time.Time
}

func (tc testClock) Now() time.Time { return tc.c() }

type emptyPBXSource struct{}

func (emptyPBXSource) Model(context.Context) (pbx.Model, error) {
	return pbx.Model{}, nil
}

type disconnectedPBXLink struct {
	*fake.Fake
	out chan asterisk.Event
}

func (l *disconnectedPBXLink) Events() <-chan asterisk.Event { return l.out }
func (l *disconnectedPBXLink) Run(ctx context.Context) error { <-ctx.Done(); return nil }
func (l *disconnectedPBXLink) Info(context.Context) (ari.Info, error) {
	return ari.Info{}, nil
}

var _ calling.Extension
