package console

import (
	"strings"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// The phonebook routes, through the whole pipeline.

func TestPhonebookRoutesKeepPersonalBooksPrivateAndCompanyBooksToTheirPermissions(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		main := defaultDepartment(t, owner)
		sales := s.department(owner, "Sales")
		s.addUser(owner, "ben", main, "user")
		s.addUser(owner, "mia", sales, "manager")
		ben := s.login("ben", "ben-password", "192.0.2.181")
		mia := s.login("mia", "mia-password", "192.0.2.182")

		// Ben's own entry: no permission needed, numbers as he dials them.
		own := ben.do("POST", "/api/phonebook", map[string]any{"scope": "personal", "first_name": "Lena", "last_name": "Vogt",
			"numbers": []any{map[string]any{"kind": "mobile", "number": "030 23125501"}}}).want(t, 201, "ben's entry").data()
		if own["display_name"] != "Lena Vogt" || own["department_id"] != nil || own["can_edit"] != true {
			t.Errorf("ben's entry %v", own)
		}
		if n := own["numbers"].([]any)[0].(map[string]any); n["number"] != "+493023125501" {
			t.Errorf("the number was stored as %v", n)
		}
		ownID := own["id"].(string)
		// A user may not write the company book.
		if a := ben.do("POST", "/api/phonebook", map[string]any{"scope": "company", "company": "Fernhill Supplies",
			"numbers": []any{map[string]any{"kind": "work", "number": "+493023125200"}}}); a.status != 403 {
			t.Errorf("ben writes the company book: %d %s", a.status, a.raw)
		}
		company := owner.do("POST", "/api/phonebook", map[string]any{"scope": "company", "department_id": main, "company": "Fernhill Supplies",
			"numbers": []any{map[string]any{"kind": "work", "number": "+493023125200"}}}).want(t, 201, "company entry").data()
		companyID := company["id"].(string)
		if a := owner.do("POST", "/api/phonebook", map[string]any{"scope": "company", "department_id": main, "company": "Copy",
			"numbers": []any{map[string]any{"kind": "work", "number": "030 23125200"}}}); a.status != 409 || a.code() != "phonebook_duplicate" {
			t.Errorf("a duplicate: %d %s", a.status, a.raw)
		}
		// Ben sees both books, can change only his own entry.
		items := ben.do("GET", "/api/phonebook", nil).want(t, 200, "ben's list").items()
		if len(items) != 2 {
			t.Fatalf("ben sees %d entries", len(items))
		}
		for _, it := range items {
			e := it.(map[string]any)
			if e["can_edit"] != (e["id"] == ownID) {
				t.Errorf("can_edit of %v", e)
			}
		}
		if a := ben.do("PATCH", "/api/phonebook/"+companyID, map[string]any{"company": "Mine now"}); a.status != 403 {
			t.Errorf("ben changes a company entry: %d %s", a.status, a.raw)
		}
		if a := ben.do("DELETE", "/api/phonebook/"+companyID, nil); a.status != 403 {
			t.Errorf("ben deletes a company entry: %d %s", a.status, a.raw)
		}
		// Mia's department is Sales: neither Ben's entry nor the head
		// office's company book exist for her.
		for _, path := range []string{"/api/phonebook/" + ownID, "/api/phonebook/" + companyID} {
			if a := mia.do("GET", path, nil); a.status != 404 || a.code() != "phonebook_entry_not_found" {
				t.Errorf("mia reads %s: %d %s", path, a.status, a.raw)
			}
		}
		if got := len(mia.do("GET", "/api/phonebook", nil).want(t, 200, "mia's list").items()); got != 0 {
			t.Errorf("mia sees %d entries", got)
		}
		// The lookup of an incoming number: the personal book wins for Ben.
		seedLookupCall(t, db, owner, main, "ben", "211", "+493023125501", time.Now())
		seedLookupCall(t, db, owner, sales, "mia", "212", "+493023125200", time.Now())
		look := ben.do("GET", "/api/phonebook/lookup?number=%2B493023125501", nil).want(t, 200, "lookup").data()
		if look["source"] != "personal" || look["name"] != "Lena Vogt" || look["kind"] != "mobile" {
			t.Errorf("lookup %v", look)
		}
		if look := mia.do("GET", "/api/phonebook/lookup?number=030%2023125200", nil).want(t, 200, "mia's lookup").data(); look["source"] != "" || look["number"] != "+493023125200" {
			t.Errorf("mia's lookup %v", look)
		}
		if a := ben.do("GET", "/api/phonebook/lookup?number=hello", nil); a.status != 400 {
			t.Errorf("lookup of no number: %d", a.status)
		}
		// Changes and the audit log.
		ben.do("PATCH", "/api/phonebook/"+ownID, map[string]any{"company": "Vogt Consulting"}).want(t, 200, "update")
		ben.do("DELETE", "/api/phonebook/"+ownID, nil).want(t, 200, "delete")
		var n int
		if err := db.QueryRow(t.Context(), `SELECT COUNT(*) FROM audit_log WHERE action IN ('phonebook.entry_created', 'phonebook.entry_updated', 'phonebook.entry_deleted')`).Scan(&n); err != nil {
			t.Fatal(err)
		}
		if n != 4 {
			t.Errorf("%d audit entries for four changes", n)
		}
	})
}

func TestPhonebookImportSkipsWhatDoesNotCheckOutAndExportsWhatItHas(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		csv := "FirstName;LastName;Company;Mobile;Business\nAda;Lang;;030 23125501;\n;;;;\nBen;Kohl;;not a number;\n;;Fernhill Supplies;;030 23125200\nCopy;Of Ada;;+493023125501;\n"
		ans := owner.uploadWith("POST", "/api/phonebook/import?scope=company", "file", "contacts.csv", []byte(csv)).want(t, 200, "import").data()
		if ans["format"] != "csv" || ans["read"] != float64(4) || ans["created"] != float64(2) {
			t.Errorf("import %v", ans)
		}
		skipped := ans["skipped"].([]any)
		if len(skipped) != 2 || skipped[0].(map[string]any)["line"] != float64(4) || skipped[0].(map[string]any)["code"] != "phonebook_number_invalid" ||
			skipped[1].(map[string]any)["code"] != "phonebook_duplicate" || skipped[1].(map[string]any)["message"] == "" {
			t.Errorf("skipped %v", skipped)
		}
		if a := owner.uploadWith("POST", "/api/phonebook/import?scope=company", "file", "x.csv", []byte("colour\nred\n")); a.status != 400 || a.code() != "phonebook_import_invalid" {
			t.Errorf("a file without known columns: %d %s", a.status, a.raw)
		}
		vcf := owner.send("GET", "/api/phonebook/export?scope=company&format=vcard", nil, "")
		if vcf.status != 200 || !strings.HasPrefix(vcf.header.Get("Content-Type"), "text/vcard") ||
			strings.Count(string(vcf.raw), "BEGIN:VCARD") != 2 || !strings.Contains(string(vcf.raw), "TEL;TYPE=CELL,VOICE:+493023125501") {
			t.Errorf("vCard export %d %s: %s", vcf.status, vcf.header.Get("Content-Type"), vcf.raw)
		}
		// What went out comes back in, all of it a duplicate now.
		again := owner.uploadWith("POST", "/api/phonebook/import?scope=company", "file", "back.vcf", vcf.raw).want(t, 200, "import the export").data()
		if again["format"] != "vcard" || again["created"] != float64(0) || len(again["skipped"].([]any)) != 2 {
			t.Errorf("the export imported again: %v", again)
		}
		if a := owner.send("GET", "/api/phonebook/export?format=pdf", nil, ""); a.status != 400 || a.code() != "phonebook_format_invalid" {
			t.Errorf("export as pdf: %d %s", a.status, a.raw)
		}
	})
}
