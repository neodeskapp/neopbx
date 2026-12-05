package auditlog

import (
	"context"
	"strings"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store/storetest"
)

func TestSecretsNeverReachTheLog(t *testing.T) {
	db := storetest.Migrated(t)
	ctx := context.Background()
	err := Write(ctx, db, Actor{ID: 0, Name: "", Via: ViaSession, IP: "192.0.2.1"}, Entry{
		Action: "account.updated", TargetType: "account", TargetID: "7", DepartmentID: 1,
		Details: map[string]any{"new_password": "hunter2hunter2", "nested": map[string]any{"api_token": "npt_x", "name": "Mia"}, "role": "user"},
	})
	if err != nil {
		t.Fatal(err)
	}
	rows, total, err := List(ctx, db, Filter{Action: "account."}, 10, 0)
	if err != nil || total != 1 {
		t.Fatalf("%d %v", total, err)
	}
	var raw string
	_ = db.QueryRow(ctx, `SELECT details FROM audit_log`).Scan(&raw)
	if strings.Contains(raw, "hunter2") || strings.Contains(raw, "npt_x") || !strings.Contains(raw, "Mia") {
		t.Errorf("stored details %s", raw)
	}
	if rows[0].DepartmentID == nil || *rows[0].DepartmentID != "1" || rows[0].ActorID != nil {
		t.Errorf("row %+v", rows[0])
	}
	if _, total, _ := List(ctx, db, Filter{Action: "account"}, 10, 0); total != 0 {
		t.Error("an action without its dot matched a prefix")
	}
	if _, total, _ := List(ctx, db, Filter{ScopeSQL: "department_id IN (?)", ScopeArgs: []any{2}}, 10, 0); total != 0 {
		t.Error("the scope let another department's entry through")
	}
}
