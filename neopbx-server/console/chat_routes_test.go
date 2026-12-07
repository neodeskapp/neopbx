package console

import (
	"bytes"
	"context"
	"encoding/json"
	"io"
	"mime/multipart"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// The chat routes, through the whole pipeline: one server for every part,
// so the console's package stays quick.
func TestChatRoutesThroughThePipeline(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		ls := newLiveServer(t, db)
		owner := ls.setup()
		main := defaultDepartment(t, owner)
		t.Run("sockets", func(t *testing.T) { chatMessagesReachTheSocketsOfTheConversationsReadersOnly(t, ls, db, owner, main) })
		t.Run("files", func(t *testing.T) { chatFilesAreCheckedAndServedOnlyToReadersWithSafeHeaders(t, ls, owner, main) })
		t.Run("settings", func(t *testing.T) { chatSettingsAreTheServersAndNeedASystemRoleAndAStepUp(t, ls, db, owner, main) })
		t.Run("sms", func(t *testing.T) { anSMSComesInThroughTheWebhookAndTheAnswerGoesOut(t, ls, db, owner, main) })
		t.Run("file-limit", func(t *testing.T) { aTooLargeUploadIsRefusedBeforeItIsRead(t, db, owner) })
	})
}

// countingReader counts what the server read of a request body.
type countingReader struct {
	r io.Reader
	n int64
}

func (c *countingReader) Read(p []byte) (int, error) {
	n, err := c.r.Read(p)
	c.n += int64(n)
	return n, err
}

// aTooLargeUploadIsRefusedBeforeItIsRead: the server's file limit
// (chat.max_file_bytes) holds before the upload is read into memory, not
// only the route's 100 MB ceiling (#557).
func aTooLargeUploadIsRefusedBeforeItIsRead(t *testing.T, db *store.DB, owner *client) {
	ctx := t.Context()
	if _, err := db.Exec(ctx, `INSERT INTO server_config (key, value, updated_at) VALUES ('chat.max_file_bytes', '4096', ?)
		ON CONFLICT (key) DO UPDATE SET value = excluded.value, updated_at = excluded.updated_at`, store.TimeValue(time.Now())); err != nil {
		t.Fatal(err)
	}
	defer func() { _, _ = db.Exec(ctx, `DELETE FROM server_config WHERE key = 'chat.max_file_bytes'`) }()
	var body bytes.Buffer
	mw := multipart.NewWriter(&body)
	fw, err := mw.CreateFormFile("file", "notes.txt")
	if err != nil {
		t.Fatal(err)
	}
	_, _ = fw.Write(bytes.Repeat([]byte("Order 4711 is packed.\n"), 200_000)) // 4.4 MB
	_ = mw.Close()
	size := int64(body.Len())
	cr := &countingReader{r: &body}
	r := httptest.NewRequest("POST", "/api/chat/files", cr)
	r.RemoteAddr = owner.ip + ":40000"
	r.Header.Set("Content-Type", mw.FormDataContentType())
	for _, ck := range owner.cookies {
		r.AddCookie(ck)
	}
	r.Header.Set("X-CSRF-Token", owner.token())
	rec := httptest.NewRecorder()
	owner.s.srv.ServeHTTP(rec, r)
	var out struct {
		Code string `json:"code"`
	}
	_ = json.Unmarshal(rec.Body.Bytes(), &out)
	if rec.Code != http.StatusRequestEntityTooLarge || out.Code != "chat_file_too_large" {
		t.Errorf("the upload over the limit: %d %s", rec.Code, rec.Body.Bytes())
	}
	if cr.n > 1<<20 {
		t.Errorf("the server read %d of %d bytes of an upload over a limit of 4096", cr.n, size)
	}
}

// chatMessagesReachTheSocketsOfTheConversationsReadersOnly: sockets, unread,
// edits, search and export.
func chatMessagesReachTheSocketsOfTheConversationsReadersOnly(t *testing.T, ls *liveServer, db *store.DB, owner *client, main string) {
	benID := ls.addUser(owner, "ben", main, "user")
	ls.addUser(owner, "ada", main, "user")
	ls.addUser(owner, "carl", main, "user")
	ada := ls.login("ada", "ada-password", "192.0.2.201")
	ben := ls.login("ben", "ben-password", "192.0.2.202")
	carl := ls.login("carl", "carl-password", "192.0.2.203")
	benSock, _ := ls.dial(ben)
	carlSock, _ := ls.dial(carl)

	c := ada.do("POST", "/api/chat/conversations", map[string]any{"kind": "direct", "account_id": benID}).want(t, 201, "start").data()
	id := c["id"].(string)
	if c["title"] != "ben" || c["kind"] != "direct" {
		t.Errorf("the conversation %v", c)
	}
	again := ada.do("POST", "/api/chat/conversations", map[string]any{"kind": "direct", "account_id": benID}).want(t, 200, "start again").data()
	if again["id"] != id {
		t.Errorf("a second direct conversation %v", again["id"])
	}
	m := ada.do("POST", "/api/chat/conversations/"+id+"/messages", map[string]any{"body": "Hello @ben", "client_id": "c-1"}).want(t, 201, "send").data()
	if m["body"] != "Hello @ben" || len(m["mentions"].([]any)) != 1 {
		t.Errorf("the message %v", m)
	}
	// Ben's socket gets the message; Carl's gets nothing of it.
	deadline := time.Now().Add(10 * time.Second)
	got := false
	for !got && time.Now().Before(deadline) {
		frame, closed, _ := next(t, benSock, time.Until(deadline))
		if closed {
			t.Fatal("ben's socket closed")
		}
		if strings.Contains(frame, `"chat.message"`) && strings.Contains(frame, `Hello @ben`) {
			got = true
		}
	}
	if !got {
		t.Fatal("ben's socket did not get the message")
	}
	for {
		frame, closed, _ := next(t, carlSock, 600*time.Millisecond)
		if closed || frame == "" {
			break
		}
		if strings.Contains(frame, "Hello @ben") || strings.Contains(frame, `"conversation_id":"`+id+`"`) {
			t.Fatalf("carl's socket got %s", frame)
		}
	}
	if a := carl.do("GET", "/api/chat/conversations/"+id, nil); a.status != 404 || a.code() != "chat_conversation_not_found" {
		t.Errorf("carl reads it: %d %s", a.status, a.raw)
	}
	if a := carl.do("GET", "/api/chat/conversations/"+id+"/messages", nil); a.status != 404 {
		t.Errorf("carl reads its messages: %d", a.status)
	}
	// Unread, read marks and the page of messages.
	if u := ben.do("GET", "/api/chat/unread", nil).want(t, 200, "unread").data(); u["messages"] != float64(1) {
		t.Errorf("ben's unread %v", u)
	}
	ben.do("POST", "/api/chat/conversations/"+id+"/read", map[string]any{}).want(t, 200, "read")
	if u := ben.do("GET", "/api/chat/unread", nil).want(t, 200, "unread").data(); u["messages"] != float64(0) {
		t.Errorf("ben's unread after reading %v", u)
	}
	page := ben.do("GET", "/api/chat/conversations/"+id+"/messages?limit=10", nil).want(t, 200, "messages").data()
	if page["total"] != float64(1) || page["has_more"] != false || len(page["items"].([]any)) != 1 {
		t.Errorf("the page %v", page)
	}
	ben.do("POST", "/api/chat/conversations/"+id+"/typing", nil).want(t, 200, "typing")
	if a := ada.do("PATCH", "/api/chat/messages/"+m["id"].(string), map[string]any{"body": "Hello @ben, again"}); a.status != 200 || a.data()["edited_at"] == nil {
		t.Errorf("ada edits: %d %s", a.status, a.raw)
	}
	if a := ben.do("PATCH", "/api/chat/messages/"+m["id"].(string), map[string]any{"body": "mine"}); a.status != 409 || a.code() != "chat_message_not_editable" {
		t.Errorf("ben edits ada's message: %d %s", a.status, a.raw)
	}
	// Search and export.
	if a := ben.do("GET", "/api/chat/search?q=again", nil).want(t, 200, "search"); a.data()["total"] != float64(1) {
		t.Errorf("search %s", a.raw)
	}
	ex := ben.do("GET", "/api/chat/conversations/"+id+"/export", nil).want(t, 200, "export")
	if !strings.HasPrefix(ex.header.Get("Content-Type"), "text/plain") || !strings.Contains(string(ex.raw), "ada: Hello @ben, again") {
		t.Errorf("the export %q %s", ex.header.Get("Content-Type"), ex.raw)
	}
	var n int
	if err := db.QueryRow(t.Context(), `SELECT COUNT(*) FROM audit_log WHERE action IN ('chat.conversation_created', 'chat.message_sent', 'chat.message_edited', 'chat.conversation_exported')`).Scan(&n); err != nil || n != 4 {
		t.Errorf("audit entries %d %v", n, err)
	}
}

// chatFilesAreCheckedAndServedOnlyToReadersWithSafeHeaders: uploads and downloads.
func chatFilesAreCheckedAndServedOnlyToReadersWithSafeHeaders(t *testing.T, s *liveServer, owner *client, main string) {
	benID := s.addUser(owner, "ben2", main, "user")
	s.addUser(owner, "carl2", main, "user")
	ben := s.login("ben2", "ben2-password", "192.0.2.211")
	carl := s.login("carl2", "carl2-password", "192.0.2.212")
	if a := owner.uploadWith("POST", "/api/chat/files", "file", "page.html", []byte("<html><script>alert(1)</script>")); a.status != 415 || a.code() != "chat_file_type_refused" {
		t.Errorf("an HTML file: %d %s", a.status, a.raw)
	}
	f := owner.uploadWith("POST", "/api/chat/files", "file", "notes.txt", []byte("Order 4711 is packed.")).want(t, 201, "upload").data()
	c := owner.do("POST", "/api/chat/conversations", map[string]any{"kind": "direct", "account_id": benID}).want(t, 201, "start").data()
	owner.do("POST", "/api/chat/conversations/"+c["id"].(string)+"/messages", map[string]any{"file_ids": []string{f["id"].(string)}}).want(t, 201, "send")
	got := ben.do("GET", f["url"].(string), nil).want(t, 200, "download")
	if string(got.raw) != "Order 4711 is packed." || got.header.Get("X-Content-Type-Options") != "nosniff" ||
		!strings.Contains(got.header.Get("Content-Security-Policy"), "sandbox") || !strings.HasPrefix(got.header.Get("Content-Disposition"), "attachment") {
		t.Errorf("the download %v %q", got.header, got.raw)
	}
	if a := carl.do("GET", f["url"].(string), nil); a.status != 404 || a.code() != "chat_file_not_found" {
		t.Errorf("carl downloads it: %d %s", a.status, a.raw)
	}
}

// chatSettingsAreTheServersAndNeedASystemRoleAndAStepUp: the settings and the provider.
func chatSettingsAreTheServersAndNeedASystemRoleAndAStepUp(t *testing.T, s *liveServer, db *store.DB, owner *client, main string) {
	s.addUser(owner, "mia", main, "manager")
	mia := s.login("mia", "mia-password", "192.0.2.221")
	if st := mia.do("GET", "/api/chat/settings", nil).want(t, 200, "mia reads").data(); st["can_edit"] != false || st["edit_minutes"] != float64(60) {
		t.Errorf("mia's view %v", st)
	}
	mia.stepUp("mia-password")
	if a := mia.do("PATCH", "/api/chat/settings", map[string]any{"retention_days": 30}); a.status != 403 {
		t.Errorf("a manager changes the server's settings: %d %s", a.status, a.raw)
	}
	if a := owner.do("PATCH", "/api/chat/settings", map[string]any{"retention_days": 30}); a.status != 403 || a.code() != "step_up_required" {
		t.Errorf("the owner without a step-up: %d %s", a.status, a.raw)
	}
	owner.stepUp(ownerPassword)
	if a := owner.do("PATCH", "/api/chat/settings", map[string]any{"retention_days": -1}); a.status != 400 || a.code() != "chat_settings_invalid" {
		t.Errorf("a negative retention: %d %s", a.status, a.raw)
	}
	if st := owner.do("PATCH", "/api/chat/settings", map[string]any{"retention_days": 30, "digest_minutes": 60}).want(t, 200, "save").data(); st["retention_days"] != float64(30) || st["can_edit"] != true {
		t.Errorf("saved %v", st)
	}
	// The test provider is for test stacks only.
	if a := owner.do("PATCH", "/api/chat/sms", map[string]any{"provider": "test"}); a.status != 400 || a.code() != "chat_sms_settings_invalid" {
		t.Errorf("the test provider on a real server: %d %s", a.status, a.raw)
	}
	st := owner.do("PATCH", "/api/chat/sms", map[string]any{"provider": "seven", "api_key": "a-seven-key"}).want(t, 200, "sms").data()
	if st["provider"] != "seven" || st["api_key_set"] != true || strings.Contains(string(mustJSON(t, st)), "a-seven-key") {
		t.Errorf("the SMS settings %v", st)
	}
	var details string
	if err := db.QueryRow(t.Context(), `SELECT details FROM audit_log WHERE action = 'chat.sms_settings_changed'`).Scan(&details); err != nil || strings.Contains(details, "a-seven-key") {
		t.Errorf("the audit entry %q %v", details, err)
	}
	// The webhook's token is the server's: a department's manager does not
	// learn it.
	token := strings.TrimPrefix(st["webhook_path"].(string), "/api/chat/sms/webhook/")
	if len(token) < 32 {
		t.Fatalf("the owner's webhook path %v", st["webhook_path"])
	}
	if a := mia.do("GET", "/api/chat/sms", nil).want(t, 200, "mia reads sms"); strings.Contains(string(a.raw), token) {
		t.Errorf("a manager reads the webhook's token: %s", a.raw)
	}
}

// anSMSComesInThroughTheWebhookAndTheAnswerGoesOut: the webhook, the outbox, STOP.
func anSMSComesInThroughTheWebhookAndTheAnswerGoesOut(t *testing.T, ls *liveServer, db *store.DB, owner *client, main string) {
	benID := ls.addUser(owner, "ben4", main, "user")
	ben := ls.login("ben4", "ben4-password", "192.0.2.231")
	ctx := t.Context()
	if err := db.SetConfig(ctx, "devseed_test_stack", "1"); err != nil {
		t.Fatal(err)
	}
	now := store.TimeValue(time.Now())
	var did, ext int64
	if err := db.InTx(ctx, func(tx *store.Tx) error {
		trunk, err := tx.Insert(ctx, `INSERT INTO trunks (name, created_at, updated_at) VALUES ('Test line', ?, ?)`, now, now)
		if err != nil {
			return err
		}
		if did, err = tx.Insert(ctx, `INSERT INTO dids (number, trunk_id, department_id, created_at, updated_at) VALUES ('+493023125005', ?, ?, ?, ?)`, trunk, main, now, now); err != nil {
			return err
		}
		ext, err = tx.Insert(ctx, `INSERT INTO extensions (number, department_id, account_id, name, created_at, updated_at) VALUES ('201', ?, ?, 'Ben', ?, ?)`, main, benID, now, now)
		return err
	}); err != nil {
		t.Fatal(err)
	}
	owner.stepUp(ownerPassword)
	sms := owner.do("PATCH", "/api/chat/sms", map[string]any{"provider": "test"}).want(t, 200, "provider").data()
	hook := sms["webhook_path"].(string)
	owner.do("POST", "/api/chat/sms/numbers", map[string]any{"did_id": idOf(did), "destination": map[string]any{"kind": "extension", "id": idOf(ext)}}).want(t, 201, "number")
	anon := ls.client("192.0.2.239")
	anon.noCSRF = true
	if a := anon.do("POST", "/api/chat/sms/webhook/"+strings.Repeat("0", 48), map[string]any{"event": "inbound"}); a.status != 404 || a.code() != "chat_webhook_unknown" {
		t.Errorf("a wrong token: %d %s", a.status, a.raw)
	}
	// A write with cookies still needs the CSRF token, also here.
	browser := ls.client("192.0.2.238")
	browser.noCSRF = true
	browser.cookies["neopbx.sid"] = &http.Cookie{Name: "neopbx.sid", Value: strings.Repeat("a", 64)}
	if a := browser.do("POST", hook, map[string]any{"event": "inbound", "from": "+493023125839", "to": "+493023125005", "text": "x"}); a.status != 403 || a.code() != "csrf_invalid" {
		t.Errorf("a webhook call with a cookie and no token: %d %s", a.status, a.raw)
	}
	anon.do("POST", hook, map[string]any{"event": "inbound", "from": "493023125831", "to": "+493023125005", "text": "Is my order ready?"}).want(t, 200, "inbound")
	list := ben.do("GET", "/api/chat/conversations?show=mine", nil).want(t, 200, "ben's list").items()
	if len(list) != 1 {
		t.Fatalf("ben's conversations %v", list)
	}
	conv := list[0].(map[string]any)
	id := conv["id"].(string)
	if conv["title"] != "+493023125831" || conv["state"] != "active" || conv["unread_count"] != float64(1) {
		t.Errorf("the conversation %v", conv)
	}
	ben.do("POST", "/api/chat/conversations/"+id+"/messages", map[string]any{"body": "Yes, come by."}).want(t, 201, "answer")
	// The outbox hands it to the provider.
	var pid string
	for deadline := time.Now().Add(10 * time.Second); time.Now().Before(deadline); time.Sleep(50 * time.Millisecond) {
		items := ben.do("GET", "/api/chat/conversations/"+id+"/messages", nil).want(t, 200, "messages").items()
		last := items[len(items)-1].(map[string]any)
		if last["delivery"] == "sent" {
			if err := db.QueryRow(ctx, `SELECT provider_id FROM chat_messages WHERE id = ?`, last["id"]).Scan(&pid); err != nil {
				t.Fatal(err)
			}
			break
		}
	}
	if pid == "" {
		t.Fatal("the answer did not go out")
	}
	anon.do("POST", hook, map[string]any{"event": "status", "id": pid, "state": "delivered"}).want(t, 200, "report")
	items := ben.do("GET", "/api/chat/conversations/"+id+"/messages", nil).want(t, 200, "messages").items()
	if last := items[len(items)-1].(map[string]any); last["delivery"] != "delivered" {
		t.Errorf("after the report %v", last)
	}
	anon.do("POST", hook, map[string]any{"event": "inbound", "from": "+493023125831", "to": "+493023125005", "text": "STOP"}).want(t, 200, "stop")
	if a := ben.do("POST", "/api/chat/conversations/"+id+"/messages", map[string]any{"body": "Sure?"}); a.status != 409 || a.code() != "chat_contact_opted_out" {
		t.Errorf("an answer after STOP: %d %s", a.status, a.raw)
	}
}

func idOf(n int64) string {
	b, _ := json.Marshal(n)
	return string(b)
}

// #689: GET /api/chat/conversations/{id}/messages accepts before_id for
// stable upward cursor pagination without leaking conversations across
// departments.
func TestChatMessagesBeforeIDCursorPagination(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		support := s.department(owner, "Support")
		sales := s.department(owner, "Sales")
		owner.do("PATCH", "/api/departments/"+support, map[string]any{"published": false}).want(t, 200, "unpublish support")
		owner.do("PATCH", "/api/departments/"+sales, map[string]any{"published": false}).want(t, 200, "unpublish sales")

		s.addUser(owner, "alice", support, "user")
		carolID := s.addUser(owner, "carol", support, "user")
		s.addUser(owner, "bob", sales, "user")

		alice := s.login("alice", "alice-password", "192.0.2.51")
		carol := s.login("carol", "carol-password", "192.0.2.52")
		bob := s.login("bob", "bob-password", "192.0.2.53")

		conv := alice.do("POST", "/api/chat/conversations", map[string]any{"kind": "direct", "account_id": carolID}).want(t, 201, "direct").data()["id"].(string)
		ids := make([]string, 0, 5)
		for _, body := range []string{"m1", "m2", "m3", "m4", "m5"} {
			m := alice.do("POST", "/api/chat/conversations/"+conv+"/messages", map[string]any{"body": body}).want(t, 201, body).data()
			ids = append(ids, m["id"].(string))
		}

		// Newest page: [m4, m5] with has_more = true.
		p1 := alice.do("GET", "/api/chat/conversations/"+conv+"/messages?limit=2", nil).want(t, 200, "page 1").data()
		items1 := p1["items"].([]any)
		if len(items1) != 2 || items1[0].(map[string]any)["body"] != "m4" || items1[1].(map[string]any)["body"] != "m5" || p1["has_more"] != true {
			t.Fatalf("page 1: %v", p1)
		}

		// Carol sends m6 while Alice pages upwards: before_id=m4 must not shift or repeat m4.
		carol.do("POST", "/api/chat/conversations/"+conv+"/messages", map[string]any{"body": "m6"}).want(t, 201, "m6")
		p2 := alice.do("GET", "/api/chat/conversations/"+conv+"/messages?limit=2&before_id="+ids[3], nil).want(t, 200, "page 2").data()
		items2 := p2["items"].([]any)
		if len(items2) != 2 || items2[0].(map[string]any)["body"] != "m2" || items2[1].(map[string]any)["body"] != "m3" || p2["has_more"] != true {
			t.Fatalf("page 2: %v", p2)
		}
		if p2["total"] != float64(6) {
			t.Errorf("total %v, want 6", p2["total"])
		}

		// Oldest page: [m1] with has_more = false.
		p3 := alice.do("GET", "/api/chat/conversations/"+conv+"/messages?limit=2&before_id="+ids[1], nil).want(t, 200, "page 3").data()
		items3 := p3["items"].([]any)
		if len(items3) != 1 || items3[0].(map[string]any)["body"] != "m1" || p3["has_more"] != false {
			t.Fatalf("page 3: %v", p3)
		}

		// Validation errors.
		if a := alice.do("GET", "/api/chat/conversations/"+conv+"/messages?before_id=nope", nil); a.status != 400 {
			t.Errorf("bad before_id: %d %s", a.status, a.raw)
		}
		if a := alice.do("GET", "/api/chat/conversations/"+conv+"/messages?before_id="+ids[3]+"&after_id="+ids[0], nil); a.status != 400 || a.code() != "filter_invalid" {
			t.Errorf("before_id and after_id together: %d %s", a.status, a.raw)
		}

		// Bob in another department (non-member) receives 404 even with before_id.
		if a := bob.do("GET", "/api/chat/conversations/"+conv+"/messages?before_id="+ids[3], nil); a.status != 404 || a.code() != "chat_conversation_not_found" {
			t.Errorf("bob reading alice/carol chat: %d %s", a.status, a.raw)
		}
	})
}

// #724: POST /api/chat/conversations/{id}/messages deduplicates non-empty
// client_id per (conversation, author) and refuses non-members with 404.
func TestChatSendDeduplicatesByClientID(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		support := s.department(owner, "Support")
		sales := s.department(owner, "Sales")
		owner.do("PATCH", "/api/departments/"+support, map[string]any{"published": false}).want(t, 200, "unpublish support")
		owner.do("PATCH", "/api/departments/"+sales, map[string]any{"published": false}).want(t, 200, "unpublish sales")

		s.addUser(owner, "alice", support, "user")
		carolID := s.addUser(owner, "carol", support, "user")
		s.addUser(owner, "bob", sales, "user")

		alice := s.login("alice", "alice-password", "192.0.2.61")
		carol := s.login("carol", "carol-password", "192.0.2.62")
		bob := s.login("bob", "bob-password", "192.0.2.63")

		conv := alice.do("POST", "/api/chat/conversations", map[string]any{"kind": "direct", "account_id": carolID}).want(t, 201, "direct").data()["id"].(string)

		// First send creates the message.
		first := alice.do("POST", "/api/chat/conversations/"+conv+"/messages", map[string]any{
			"body": "Order 4711", "client_id": "retry-key-1",
		}).want(t, 201, "first").data()
		// Retry with same client_id returns the exact existing message without inserting a second row.
		retry := alice.do("POST", "/api/chat/conversations/"+conv+"/messages", map[string]any{
			"body": "Order 4711", "client_id": "retry-key-1",
		}).want(t, 201, "retry").data()
		if retry["id"] != first["id"] || retry["body"] != "Order 4711" {
			t.Fatalf("retry returned %v, want same id as %v", retry, first)
		}
		var rows int
		if err := db.QueryRow(context.Background(), `SELECT COUNT(*) FROM chat_messages WHERE conversation_id = ? AND client_id = 'retry-key-1'`, conv).Scan(&rows); err != nil {
			t.Fatal(err)
		}
		if rows != 1 {
			t.Fatalf("rows with client_id retry-key-1 = %d, want 1", rows)
		}
		var audits int
		if err := db.QueryRow(context.Background(), `SELECT COUNT(*) FROM audit_log WHERE action = 'chat.message_sent' AND target_id = ?`, first["id"]).Scan(&audits); err != nil {
			t.Fatal(err)
		}
		if audits != 1 {
			t.Errorf("audit rows = %d, want 1", audits)
		}

		// Carol (different author, same conversation) using the same client_id makes her own message.
		carolMsg := carol.do("POST", "/api/chat/conversations/"+conv+"/messages", map[string]any{
			"body": "Got it", "client_id": "retry-key-1",
		}).want(t, 201, "carol same client_id").data()
		if carolMsg["id"] == first["id"] {
			t.Fatalf("carol collided with alice's message: %v", carolMsg)
		}

		// Empty client_id is not deduplicated.
		e1 := alice.do("POST", "/api/chat/conversations/"+conv+"/messages", map[string]any{"body": "empty-1"}).want(t, 201, "empty 1").data()
		e2 := alice.do("POST", "/api/chat/conversations/"+conv+"/messages", map[string]any{"body": "empty-2"}).want(t, 201, "empty 2").data()
		if e1["id"] == e2["id"] {
			t.Fatalf("empty client_id deduplicated: %v vs %v", e1, e2)
		}

		// Bob in another department (non-member) receives 404 even when supplying Alice's client_id.
		if a := bob.do("POST", "/api/chat/conversations/"+conv+"/messages", map[string]any{
			"body": "Order 4711", "client_id": "retry-key-1",
		}); a.status != 404 || a.code() != "chat_conversation_not_found" {
			t.Errorf("bob sending to alice/carol chat: %d %s", a.status, a.raw)
		}
	})
}
