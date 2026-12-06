package console

import (
	"crypto/ed25519"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/sysadmin"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/eventlog"
	"github.com/neodeskapp/neopbx/neopbx-server/updater"
	"github.com/neodeskapp/neopbx/neopbx-server/updater/updatertest"
)

// trustTestKey makes the routes trust the test release key.
func trustTestKey(t *testing.T) {
	t.Helper()
	old := sysadmin.ReleaseKeys
	sysadmin.ReleaseKeys = func() []ed25519.PublicKey {
		return []ed25519.PublicKey{updatertest.TestKey().Public().(ed25519.PublicKey)}
	}
	t.Cleanup(func() { sysadmin.ReleaseKeys = old })
}

func TestTheUpdatesPageFindsARequestsAndCancelsAnInstall(t *testing.T) {
	trustTestKey(t)
	src := updatertest.New(t)
	src.Add("9.10.0", "", false, updatertest.Script("9.10.0", "", 0))
	eachDB(t, func(t *testing.T, db *store.DB) {
		data := t.TempDir()
		s := newServer(t, db, map[string]string{"NEOPBX_UPDATE_SOURCE": src.URL + "/repos/neodeskapp/neopbx",
			"NEOPBX_INSTALL_KIND": "native", "NEOPBX_DATA_DIR": data})
		owner := s.setup()
		st := owner.do("GET", "/api/system/updates", nil).want(t, 200, "status").data()
		if st["version"] != "9.9.9" || st["install_kind"] != "native" || st["key_configured"] != true || st["available"] != nil ||
			st["can_install"] != false || st["checked_at"] != nil {
			t.Fatalf("status before a check: %v", st)
		}
		st = owner.do("POST", "/api/system/updates/check", nil).want(t, 200, "check").data()
		avail, _ := st["available"].(map[string]any)
		if avail["version"] != "9.10.0" || st["can_install"] != true || st["check_error"] != "" {
			t.Fatalf("status after the check: %v", st)
		}
		// One event per version, however often it is checked
		owner.do("POST", "/api/system/updates/check", nil).want(t, 200, "check again")
		events, _, err := eventlog.List(t.Context(), db, eventlog.Filter{Source: eventlog.SourceUpdates}, 10, 0)
		if err != nil || len(events) != 1 || events[0].Code != eventlog.CodeUpdateAvailable || events[0].Details["version"] != "9.10.0" {
			t.Fatalf("events %+v, %v", events, err)
		}
		if a := owner.do("POST", "/api/system/updates/install", nil); a.status != 403 || a.code() != "step_up_required" {
			t.Fatalf("install without a step-up: %d %s", a.status, a.raw)
		}
		owner.stepUp(ownerPassword)
		st = owner.do("POST", "/api/system/updates/install", nil).want(t, 202, "install").data()
		if st["state"] != "requested" || st["requested_version"] != "9.10.0" || st["can_install"] != false {
			t.Fatalf("after the request: %v", st)
		}
		if req, err := updater.ReadRequest(data); err != nil || req.Version != "9.10.0" || req.By != "olivia" {
			t.Fatalf("request %+v, %v", req, err)
		}
		if a := owner.do("POST", "/api/system/updates/install", nil); a.status != 409 || a.code() != "update_requested" {
			t.Fatalf("second install: %d %s", a.status, a.raw)
		}
		owner.do("DELETE", "/api/system/updates/request", nil).want(t, 200, "cancel")
		if _, err := updater.ReadRequest(data); err == nil {
			t.Fatal("the request stayed")
		}
		if n := auditCount(t, db, "update.requested") + auditCount(t, db, "update.request_cancelled"); n != 2 {
			t.Fatalf("audit entries: %d", n)
		}
	})
}

func TestADockerInstallNamesTheCommandAndNeverInstalls(t *testing.T) {
	trustTestKey(t)
	src := updatertest.New(t)
	src.Add("9.10.0", "", false, updatertest.Script("9.10.0", "", 0))
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, map[string]string{"NEOPBX_UPDATE_SOURCE": src.URL + "/repos/neodeskapp/neopbx", "NEOPBX_INSTALL_KIND": "docker"})
		owner := s.setup()
		st := owner.do("POST", "/api/system/updates/check", nil).want(t, 200, "check").data()
		if st["command"] != "sudo /opt/neopbx/neopbx-docker.sh update" || st["can_install"] != false || st["available"] == nil {
			t.Fatalf("docker status: %v", st)
		}
		owner.stepUp(ownerPassword)
		if a := owner.do("POST", "/api/system/updates/install", nil); a.status != 409 || a.code() != "update_by_manager" {
			t.Fatalf("docker install: %d %s", a.status, a.raw)
		}
	})
}

func TestARefusedSignatureIsAnErrorAndOnlyServerAdminsSeeUpdates(t *testing.T) {
	trustTestKey(t)
	src := updatertest.New(t)
	src.Add("9.10.0", "", false, updatertest.Script("9.10.0", "", 0))
	src.Replace("9.10.0", updater.ManifestSigName, make([]byte, ed25519.SignatureSize))
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, map[string]string{"NEOPBX_UPDATE_SOURCE": src.URL + "/repos/neodeskapp/neopbx", "NEOPBX_INSTALL_KIND": "native"})
		owner := s.setup()
		st := owner.do("POST", "/api/system/updates/check", nil).want(t, 200, "check").data()
		if st["check_error"] != "update_bad_signature" || st["available"] != nil || st["can_install"] != false {
			t.Fatalf("a bad signature: %v", st)
		}
		s.addUser(owner, "uma", defaultDepartment(t, owner), "user")
		uma := s.login("uma", "uma-password", "192.0.2.20")
		uma.do("GET", "/api/system/updates", nil).want(t, 403, "a user reads updates")
		uma.do("POST", "/api/system/updates/check", nil).want(t, 403, "a user checks")
	})
}

func TestUpdateSettingsSaveTheChannel(t *testing.T) {
	trustTestKey(t)
	src := updatertest.New(t)
	src.Add("9.10.0", "", false, updatertest.Script("9.10.0", "", 0))
	src.Add("9.11.0-rc.1", "", true, updatertest.Script("9.11.0-rc.1", "", 0))
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, map[string]string{"NEOPBX_UPDATE_SOURCE": src.URL + "/repos/neodeskapp/neopbx", "NEOPBX_INSTALL_KIND": "native"})
		owner := s.setup()
		owner.stepUp(ownerPassword)
		if a := owner.do("PUT", "/api/settings/updates", map[string]any{"channel": "nightly"}); a.status != 400 || a.code() != "update_channel_invalid" {
			t.Fatalf("bad channel: %d %s", a.status, a.raw)
		}
		got := owner.do("PUT", "/api/settings/updates", map[string]any{"channel": "prerelease", "check_enabled": false}).want(t, 200, "save").data()
		if got["channel"] != "prerelease" || got["check_enabled"] != false {
			t.Fatalf("saved %v", got)
		}
		st := owner.do("POST", "/api/system/updates/check", nil).want(t, 200, "check").data()
		if avail, _ := st["available"].(map[string]any); avail["version"] != "9.11.0-rc.1" || st["check_enabled"] != false {
			t.Fatalf("prerelease channel: %v", st)
		}
		if auditCount(t, db, "settings.updates_changed") != 1 {
			t.Fatal("no audit entry")
		}
	})
}
