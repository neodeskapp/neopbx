package console

import (
	"context"
	"strings"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/alerts"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/eventlog"
)

func TestSystemNotificationsMailEachTopicOncePerInterval(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s, fake := mailServer(t, db)
		owner := s.setup()
		configureMail(t, owner, fake)
		// Only the extra address: the owner has none
		got := owner.do("PUT", "/api/settings/alerts", map[string]any{"addresses": []string{"oncall@fernhill-it.example"},
			"interval_minutes": 30, "topics": map[string]any{"certificate": false}}).want(t, 200, "save").data()
		if got["mail_ready"] != true || got["admin_recipients"].(float64) != 0 || got["interval_minutes"].(float64) != 30 {
			t.Fatalf("saved %v", got)
		}
		ctx := context.Background()
		clock := time.Date(2026, 12, 6, 9, 0, 0, 0, time.UTC)
		n := &alerts.Notifier{DB: db, Mail: s.srv.Deps().Mail, I18n: s.srv.Deps().I18n, DefaultLanguage: func() string { return "de" },
			Now: func() time.Time { return clock }}
		write := func(code string, details map[string]string) {
			t.Helper()
			if err := eventlog.Write(ctx, db, code, details, clock); err != nil {
				t.Fatal(err)
			}
		}
		run := func() int {
			t.Helper()
			sent, err := n.RunOnce(ctx)
			if err != nil {
				t.Fatal(err)
			}
			return sent
		}
		write(eventlog.CodeTrunkDown, map[string]string{"name": "Before the first run"})
		if got := run(); got != 0 {
			t.Fatalf("the first run mailed %d old events", got)
		}
		write(eventlog.CodeTrunkDown, map[string]string{"name": "Plusnet", "registration": "rejected"})
		write(eventlog.CodeTrunkDown, map[string]string{"name": "Plusnet", "registration": "rejected"})
		write(eventlog.CodeCertificateWarning, map[string]string{"host": "pbx.fernhill-it.example"})
		write(eventlog.CodeServerStarted, map[string]string{"version": "9.9.9"})
		if got := run(); got != 1 {
			t.Fatalf("mails %d, want 1: one trunk mail, the second within the interval, the certificate off, a start no topic", got)
		}
		clock = clock.Add(31 * time.Minute)
		write(eventlog.CodeTrunkDown, map[string]string{"name": "Plusnet", "registration": "timeout"})
		write(eventlog.CodeStorageFull, map[string]string{"path": "/var/lib/neopbx", "free_percent": "3"})
		if got := run(); got != 2 {
			t.Fatalf("after the interval: %d mails, want 2", got)
		}
		s.deliver()
		mails := fake.Wait(t, 3, 5*time.Second)
		first := readMail(t, mails[0])
		if first.to != "oncall@fernhill-it.example" || first.lang != "de" || !strings.Contains(first.subject, "Plusnet") {
			t.Fatalf("first alert: %+v", first)
		}
		// Switched off, nothing goes
		owner.do("PUT", "/api/settings/alerts", map[string]any{"topics": map[string]any{"disk": false}}).want(t, 200, "disk off")
		clock = clock.Add(2 * time.Hour)
		write(eventlog.CodeStorageLow, map[string]string{"path": "/var/lib/neopbx", "free_percent": "10"})
		if got := run(); got != 0 {
			t.Fatalf("a topic that is off mailed %d", got)
		}
		if auditCount(t, db, "settings.alerts_changed") != 2 {
			t.Fatal("audit entries missing")
		}
	})
}

func TestAlertSettingsRefuseWhatDoesNotCheckAndSendATest(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s, fake := mailServer(t, db)
		owner := s.setup()
		if a := owner.do("POST", "/api/settings/alerts/test", nil); a.status != 409 || a.code() != "mail_not_configured" {
			t.Fatalf("test without mail: %d %s", a.status, a.raw)
		}
		configureMail(t, owner, fake)
		if a := owner.do("POST", "/api/settings/alerts/test", nil); a.status != 409 || a.code() != "alerts_no_recipients" {
			t.Fatalf("test without recipients: %d %s", a.status, a.raw)
		}
		for body, code := range map[string]map[string]any{
			"alerts_addresses_invalid":        {"addresses": []string{"not an address"}},
			"alerts_interval_minutes_invalid": {"interval_minutes": 1},
			"alerts_topics_invalid":           {"topics": map[string]any{"weather": true}},
		} {
			if a := owner.do("PUT", "/api/settings/alerts", code); a.status != 400 || a.code() != body {
				t.Errorf("%v: %d %s", code, a.status, a.raw)
			}
		}
		owner.do("PUT", "/api/settings/alerts", map[string]any{"addresses": []string{"oncall@fernhill-it.example"}}).want(t, 200, "save")
		if got := owner.do("POST", "/api/settings/alerts/test", nil).want(t, 200, "test").data(); got["sent"].(float64) != 1 {
			t.Fatalf("test %v", got)
		}
		s.deliver()
		if m := readMail(t, fake.Wait(t, 1, 5*time.Second)[0]); m.to != "oncall@fernhill-it.example" {
			t.Fatalf("test mail to %s", m.to)
		}
	})
}

func TestStorageShowsTheAreasAndSavesTheThresholds(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		got := owner.do("GET", "/api/system/storage", nil).want(t, 200, "storage").data()
		areas := got["areas"].([]any)
		keys := []string{}
		for _, a := range areas {
			keys = append(keys, a.(map[string]any)["key"].(string))
		}
		if strings.Join(keys, ",") != "database,recordings,voicemail,fax,backups,prompts,call_journal,event_log" {
			t.Fatalf("areas %v", keys)
		}
		if len(got["disks"].([]any)) == 0 {
			t.Fatal("no disk")
		}
		rec := areas[1].(map[string]any)
		if rec["retention_days"].(float64) != 90 || rec["settings_path"] != "/settings?tab=recordings#recording-retention" || rec["retention_count"] != nil {
			t.Fatalf("recordings %v", rec)
		}
		if p := areas[5].(map[string]any); p["retention_days"] != nil {
			t.Fatalf("prompts %v", p)
		}
		if a := owner.do("PUT", "/api/settings/storage", map[string]any{"low_free_percent": 10, "full_free_percent": 20}); a.status != 403 {
			t.Fatalf("save without a step-up: %d", a.status)
		}
		owner.stepUp(ownerPassword)
		if a := owner.do("PUT", "/api/settings/storage", map[string]any{"low_free_percent": 10, "full_free_percent": 20}); a.status != 400 || a.code() != "storage_thresholds_invalid" {
			t.Fatalf("full above low: %d %s", a.status, a.raw)
		}
		saved := owner.do("PUT", "/api/settings/storage", map[string]any{"low_free_percent": 25}).want(t, 200, "save").data()
		if saved["low_free_percent"].(float64) != 25 || saved["full_free_percent"].(float64) != 5 {
			t.Fatalf("saved %v", saved)
		}
		if th := owner.do("POST", "/api/system/storage/measure", nil).want(t, 200, "measure").data()["thresholds"].(map[string]any); th["low_free_percent"].(float64) != 25 {
			t.Fatalf("thresholds %v", th)
		}
	})
}
