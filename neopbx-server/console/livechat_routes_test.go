package console

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"encoding/json"
	"fmt"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/widget"
)

// The live chat widget's routes through the whole pipeline: the console's
// side, and the public side as a hostile client without a browser would
// use it.

const sitePage = "https://www.fernhill.example"

// liveChat is a server with a widget service whose inbox is in memory,
// a light proof of work and short polls.
type liveChat struct {
	*server
	inbox *widget.MemoryInbox
	svc   *widget.Service
	owner *client
	ready bool
	desk  string
}

func newLiveChat(t *testing.T, db *store.DB) *liveChat {
	t.Helper()
	lc := &liveChat{inbox: &widget.MemoryInbox{}}
	lc.server = newServerWith(t, db, nil, func(o *Options) {
		lc.svc = widget.NewService(widget.Options{DB: db, Inbox: lc.inbox, Challenge: widget.NewProofOfWork(6),
			PollWait: 300 * time.Millisecond, CallsReady: func() bool { return lc.ready }})
		o.Widgets = lc.svc
	})
	lc.owner = lc.setup()
	return lc
}

// widget makes a widget with the queue-less destination of an extension
// and returns its id and public key.
func (lc *liveChat) widget(t *testing.T, extra map[string]any) (string, string) {
	t.Helper()
	if lc.desk == "" {
		lc.desk = lc.owner.do("POST", "/api/extensions", map[string]any{"number": "201", "name": "Desk"}).want(t, 201, "extension").data()["id"].(string)
	}
	extID := lc.desk
	body := map[string]any{"name": "Website", "allowed_origins": []string{sitePage},
		"destination": map[string]any{"kind": "extension", "id": extID}}
	for k, v := range extra {
		body[k] = v
	}
	w := lc.owner.do("POST", "/api/live-chat/widgets", body).want(t, 201, "widget").data()
	return w["id"].(string), w["public_key"].(string)
}

// visitor is a client of a website: it sends the page's Origin and no
// cookies.
func (lc *liveChat) visitor(ip string) *client {
	c := lc.client(ip)
	c.noCSRF = true
	c.headers["Origin"] = sitePage
	return c
}

// plain sends a public request as the widget does: text/plain JSON.
func (c *client) plain(method, path string, body any) answer {
	c.t.Helper()
	b, _ := json.Marshal(body)
	r := httptest.NewRequest(method, path, strings.NewReader(string(b)))
	r.RemoteAddr = c.ip + ":40000"
	r.Header.Set("Content-Type", "text/plain;charset=UTF-8")
	for k, v := range c.headers {
		r.Header.Set(k, v)
	}
	for _, ck := range c.cookies {
		r.AddCookie(ck)
	}
	rec := httptest.NewRecorder()
	c.s.srv.ServeHTTP(rec, r)
	res := rec.Result()
	out := answer{status: res.StatusCode, header: res.Header, raw: rec.Body.Bytes()}
	_ = json.Unmarshal(out.raw, &out.body)
	return out
}

// session opens a session through the challenge.
func (lc *liveChat) session(t *testing.T, v *client, key string, in map[string]any) string {
	t.Helper()
	ch := v.plain("POST", "/widget/v1/w/"+key+"/challenge", map[string]any{}).want(t, 200, "challenge").data()
	if in == nil {
		in = map[string]any{}
	}
	in["challenge"] = ch["token"]
	in["answer"] = widget.SolveProofOfWork(ch["token"].(string), int(ch["bits"].(float64)))
	return v.plain("POST", "/widget/v1/w/"+key+"/sessions", in).want(t, 201, "session").data()["token"].(string)
}

func TestLiveChatWidgetRoutes(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		lc := newLiveChat(t, db)
		id, key := lc.widget(t, map[string]any{"allowed_origins": []string{"https://www.fernhill.example/", "HTTPS://Shop.Fernhill.Example:443"}})
		w := lc.owner.do("GET", "/api/live-chat/widgets/"+id, nil).want(t, 200, "read").data()
		if got := fmt.Sprint(w["allowed_origins"]); got != "[https://shop.fernhill.example https://www.fernhill.example]" {
			t.Errorf("origins are not normalised: %s", got)
		}
		if len(key) != 24 || w["challenge"] != "proof_of_work" || w["enabled"] != true {
			t.Errorf("a new widget: %v", w)
		}
		for _, bad := range []any{
			[]string{"http://www.fernhill.example"},
			[]string{"https://*.fernhill.example"},
			[]string{"https://www.fernhill.example/path"},
			[]string{"javascript:alert(1)"},
			[]string{"https://user@www.fernhill.example"},
		} {
			if a := lc.owner.do("PATCH", "/api/live-chat/widgets/"+id, map[string]any{"allowed_origins": bad}); a.code() != "widget_origin_invalid" {
				t.Errorf("origins %v: %d %s", bad, a.status, a.raw)
			}
		}
		lc.owner.do("PATCH", "/api/live-chat/widgets/"+id, map[string]any{"allowed_origins": []string{"http://localhost:8080"}}).want(t, 200, "localhost")
		if a := lc.owner.do("PATCH", "/api/live-chat/widgets/"+id, map[string]any{"destination": map[string]any{"kind": "trunk", "id": "1"}}); a.code() != "widget_destination_invalid" {
			t.Errorf("a trunk as destination: %d %s", a.status, a.raw)
		}
		if a := lc.owner.do("PATCH", "/api/live-chat/widgets/"+id, map[string]any{"look": map[string]any{"color": "red", "position": "end",
			"style": "bubble", "theme": "auto", "show_on_mobile": true, "agent_display": "real", "agent_name": ""}}); a.code() != "widget_look_invalid" {
			t.Errorf("a colour by name: %d %s", a.status, a.raw)
		}
		if a := lc.owner.do("PATCH", "/api/live-chat/widgets/"+id, map[string]any{"texts": map[string]any{"xx": map[string]any{"title": "Hi",
			"greeting_online": "", "greeting_offline": "", "privacy_notice": ""}}}); a.code() != "widget_texts_invalid" {
			t.Errorf("texts of an unknown language: %d %s", a.status, a.raw)
		}
		embed := lc.owner.do("GET", "/api/live-chat/widgets/"+id+"/embed", nil).want(t, 200, "embed").data()
		if !strings.Contains(embed["snippet"].(string), `data-neopbx-widget="`+key+`"`) || !strings.HasSuffix(embed["script_url"].(string), "/widget/v1/widget.js") {
			t.Errorf("embed %v", embed)
		}
		renewed := lc.owner.do("POST", "/api/live-chat/widgets/"+id+"/key", nil).want(t, 200, "new key").data()["public_key"].(string)
		if renewed == key {
			t.Error("the key did not change")
		}
		lc.visitor("198.51.100.20").do("GET", "/widget/v1/w/"+key+"/config", nil)
		if a := lc.visitor("198.51.100.20").plain("POST", "/widget/v1/w/"+key+"/challenge", map[string]any{}); a.status != 404 {
			t.Errorf("the old key still works: %d %s", a.status, a.raw)
		}
		lc.owner.do("DELETE", "/api/live-chat/widgets/"+id, nil).want(t, 200, "delete")
		if a := lc.owner.do("GET", "/api/live-chat/widgets/"+id, nil); a.status != 404 || a.code() != "widget_not_found" {
			t.Errorf("after the delete: %d %s", a.status, a.raw)
		}
		log := lc.owner.do("GET", "/api/audit-log?limit=50", nil).want(t, 200, "audit")
		for _, action := range []string{"live_chat.widget_created", "live_chat.widget_updated", "live_chat.widget_key_changed", "live_chat.widget_deleted"} {
			if !strings.Contains(string(log.raw), `"`+action+`"`) {
				t.Errorf("no audit entry %s", action)
			}
		}
	})
}

func TestLiveChatRoutesKeepDepartmentsApart(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		lc := newLiveChat(t, db)
		sales := lc.department(lc.owner, "Sales")
		lc.addUser(lc.owner, "gina", sales, "group_admin")
		gina := lc.login("gina", "gina-password", "192.0.2.171")
		lc.addUser(lc.owner, "ulf", sales, "user")
		ulf := lc.login("ulf", "ulf-password", "192.0.2.172")
		id, _ := lc.widget(t, nil)
		for _, m := range []string{"GET", "PATCH", "DELETE"} {
			var body any
			if m == "PATCH" {
				body = map[string]any{"name": "Taken over"}
			}
			if a := gina.do(m, "/api/live-chat/widgets/"+id, body); a.status != 404 {
				t.Errorf("%s a widget of another department: %d %s", m, a.status, a.raw)
			}
		}
		if a := gina.do("POST", "/api/live-chat/widgets", map[string]any{"name": "Elsewhere"}); a.status != 403 {
			t.Errorf("a widget in the default department: %d %s", a.status, a.raw)
		}
		own := gina.do("POST", "/api/live-chat/widgets", map[string]any{"name": "Sales site", "department_id": sales}).want(t, 201, "own").data()
		if list := gina.do("GET", "/api/live-chat/widgets", nil).want(t, 200, "list").items(); len(list) != 1 {
			t.Errorf("gina lists %v", list)
		}
		// A user takes chats (chat.view): the visitors of the department,
		// not the widgets' settings.
		for _, m := range []string{"GET", "PATCH"} {
			var body any
			if m == "PATCH" {
				body = map[string]any{"name": "x"}
			}
			if a := ulf.do(m, "/api/live-chat/widgets/"+own["id"].(string), body); a.status != 403 {
				t.Errorf("%s a widget as a user: %d %s", m, a.status, a.raw)
			}
		}
		ulf.do("GET", "/api/live-chat/visitors", nil).want(t, 200, "a user lists the visitors of the department")
		// A visitor of the head office's widget is out of the Sales user's reach.
		_, key := lc.widget(t, nil)
		v := lc.visitor("198.51.100.15")
		lc.session(t, v, key, map[string]any{"text": "Hello"})
		head := lc.owner.do("GET", "/api/live-chat/visitors", nil).want(t, 200, "owner lists").items()
		vid := head[0].(map[string]any)["id"].(string)
		if items := ulf.do("GET", "/api/live-chat/visitors", nil).items(); len(items) != 0 {
			t.Errorf("the Sales user lists %v", items)
		}
		for _, req := range []struct{ m, p string }{{"GET", "/api/live-chat/visitors/" + vid}, {"POST", "/api/live-chat/visitors/" + vid + "/end"}} {
			if a := ulf.do(req.m, req.p, nil); a.status != 404 {
				t.Errorf("%s %s of another department: %d %s", req.m, req.p, a.status, a.raw)
			}
		}
		if a := gina.do("POST", "/api/live-chat/visitors/"+vid+"/block", map[string]any{}); a.status != 404 {
			t.Errorf("a block of another department's visitor: %d %s", a.status, a.raw)
		}
	})
}

func TestLiveChatPublicRoutesRefuseOtherOrigins(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		lc := newLiveChat(t, db)
		_, key := lc.widget(t, nil)
		v := lc.visitor("198.51.100.21")
		cfg := v.do("GET", "/widget/v1/w/"+key+"/config?lang=de", nil).want(t, 200, "config")
		if cfg.header.Get("Access-Control-Allow-Origin") != sitePage || cfg.header.Get("Cross-Origin-Resource-Policy") != "cross-origin" {
			t.Errorf("headers of the config: %v", cfg.header)
		}
		if cfg.data()["language"] != "de" || cfg.data()["online"] != true {
			t.Errorf("config %v", cfg.data())
		}
		for _, origin := range []string{"", "null", "https://evil.example", "https://www.fernhill.example.evil.example", "http://www.fernhill.example",
			"https://www.fernhill.example:8443"} {
			spoof := lc.client("198.51.100.22")
			spoof.noCSRF = true
			if origin != "" {
				spoof.headers["Origin"] = origin
			}
			a := spoof.plain("POST", "/widget/v1/w/"+key+"/challenge", map[string]any{})
			if a.status != 403 || a.code() != "widget_origin_refused" || a.header.Get("Access-Control-Allow-Origin") != "" {
				t.Errorf("origin %q: %d %s %v", origin, a.status, a.raw, a.header)
			}
		}
		if a := v.plain("POST", "/widget/v1/w/not-a-key/challenge", map[string]any{}); a.status != 404 || a.code() != "widget_not_found" {
			t.Errorf("an unknown key: %d %s", a.status, a.raw)
		}
		// The scripts load from any page, with no cookie.
		for _, path := range []string{"/widget/v1/widget.js", "/widget/v1/call.js", "/widget/v1/lang/ar.json"} {
			a := lc.client("198.51.100.23").send("GET", path, nil, "")
			if a.status != 200 || a.header.Get("Cross-Origin-Resource-Policy") != "cross-origin" || len(a.header.Values("Set-Cookie")) != 0 ||
				a.header.Get("X-Content-Type-Options") != "nosniff" {
				t.Errorf("%s: %d %v", path, a.status, a.header)
			}
			// The widget fetches its texts from the company's page.
			if strings.HasSuffix(path, ".json") && a.header.Get("Access-Control-Allow-Origin") != "*" {
				t.Errorf("%s cannot be read by another site: %v", path, a.header)
			}
		}
		if a := lc.client("198.51.100.23").send("GET", "/widget/v1/lang/../../etc.json", nil, ""); a.status == 200 {
			t.Errorf("a path out of the texts: %d", a.status)
		}
		if a := lc.client("198.51.100.23").send("GET", "/widget/v1/lang/xx.json", nil, ""); a.status != 404 {
			t.Errorf("an unknown language: %d", a.status)
		}
	})
}

func TestLiveChatSessionsNeedTheChallengeAndKeepTheirLimits(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		lc := newLiveChat(t, db)
		_, key := lc.widget(t, map[string]any{"limits": map[string]any{"sessions_per_hour": 3, "messages_per_minute": 2,
			"calls_per_hour": 1, "calls_at_once": 1, "max_call_seconds": 600}, "prechat": map[string]any{"name": "required", "email": "optional", "phone": "off"}})
		v := lc.visitor("198.51.100.30")
		ch := v.plain("POST", "/widget/v1/w/"+key+"/challenge", map[string]any{}).want(t, 200, "challenge").data()
		tok := ch["token"].(string)
		bits := int(ch["bits"].(float64))
		answer := widget.SolveProofOfWork(tok, bits)
		wrong := "0"
		for widget.LeadingZeroBits(sha(tok+":"+wrong), bits) {
			wrong += "1"
		}
		if a := v.plain("POST", "/widget/v1/w/"+key+"/sessions", map[string]any{"challenge": tok, "answer": wrong, "name": "Pia"}); a.code() != "widget_challenge_failed" {
			t.Errorf("a wrong answer: %d %s", a.status, a.raw)
		}
		if a := v.plain("POST", "/widget/v1/w/"+key+"/sessions", map[string]any{"challenge": tok, "answer": answer}); a.code() != "widget_field_invalid" {
			t.Errorf("without the required name: %d %s", a.status, a.raw)
		}
		if a := v.plain("POST", "/widget/v1/w/"+key+"/sessions", map[string]any{"challenge": tok, "answer": answer, "name": "Pia", "phone": "+49 30 23125000"}); a.code() != "widget_field_invalid" {
			t.Errorf("a phone the widget does not ask for: %d %s", a.status, a.raw)
		}
		v.plain("POST", "/widget/v1/w/"+key+"/sessions", map[string]any{"challenge": tok, "answer": answer, "name": "Pia"}).want(t, 201, "session")
		if a := v.plain("POST", "/widget/v1/w/"+key+"/sessions", map[string]any{"challenge": tok, "answer": answer, "name": "Pia"}); a.code() != "widget_challenge_failed" {
			t.Errorf("the same answer twice: %d %s", a.status, a.raw)
		}
		// Bodies the widget never sends.
		if a := v.plain("POST", "/widget/v1/w/"+key+"/sessions", map[string]any{"challenge": tok, "answer": answer, "name": "Pia", "admin": true}); a.code() != "widget_body_invalid" {
			t.Errorf("an unknown member: %d %s", a.status, a.raw)
		}
		if a := v.plain("POST", "/widget/v1/w/"+key+"/messages", map[string]any{"token": "npv_x", "text": strings.Repeat("a", 20000)}); a.status != 413 {
			t.Errorf("a body over 16 KiB: %d %s", a.status, a.raw)
		}
		v.headers["Content-Type"] = "application/x-www-form-urlencoded"
		if a := v.plain("POST", "/widget/v1/w/"+key+"/sessions", map[string]any{"challenge": tok, "answer": answer, "name": "Pia"}); a.status != 415 {
			t.Errorf("a form body: %d %s", a.status, a.raw)
		}
		delete(v.headers, "Content-Type")
		// Two more sessions from this address, then the limit.
		lc.session(t, v, key, map[string]any{"name": "Pia"})
		lc.session(t, v, key, map[string]any{"name": "Pia"})
		ch = v.plain("POST", "/widget/v1/w/"+key+"/challenge", map[string]any{}).want(t, 200, "challenge").data()
		if a := v.plain("POST", "/widget/v1/w/"+key+"/sessions", map[string]any{"challenge": ch["token"], "name": "Pia",
			"answer": widget.SolveProofOfWork(ch["token"].(string), int(ch["bits"].(float64)))}); a.status != 429 || a.code() != "widget_rate_limited" {
			t.Errorf("a fourth session in an hour: %d %s", a.status, a.raw)
		}
		// Another address still gets one.
		w2 := lc.visitor("198.51.100.31")
		token := lc.session(t, w2, key, map[string]any{"name": "Max"})
		w2.plain("POST", "/widget/v1/w/"+key+"/messages", map[string]any{"token": token, "text": "One"}).want(t, 201, "first")
		w2.plain("POST", "/widget/v1/w/"+key+"/messages", map[string]any{"token": token, "text": "Two"}).want(t, 201, "second")
		if a := w2.plain("POST", "/widget/v1/w/"+key+"/messages", map[string]any{"token": token, "text": "Three"}); a.status != 429 {
			t.Errorf("a third message in a minute: %d %s", a.status, a.raw)
		}
	})
}

func sha(s string) [32]byte { return sha256.Sum256([]byte(s)) }

func TestLiveChatSessionTokensCannotBeGuessed(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		lc := newLiveChat(t, db)
		_, key := lc.widget(t, nil)
		_, other := lc.widget(t, nil)
		v := lc.visitor("198.51.100.40")
		token := lc.session(t, v, key, nil)
		if !strings.HasPrefix(token, widget.TokenPrefix) || len(token) != 47 {
			t.Fatalf("token %q", token)
		}
		for i := 0; i < 50; i++ {
			b := make([]byte, 32)
			_, _ = rand.Read(b)
			guess := widget.TokenPrefix + base64.RawURLEncoding.EncodeToString(b)
			if a := v.plain("POST", "/widget/v1/w/"+key+"/poll", map[string]any{"token": guess}); a.status != 404 || a.code() != "widget_session_not_found" {
				t.Fatalf("a guessed token: %d %s", a.status, a.raw)
			}
		}
		for _, bad := range []string{"", "npv_", token[:46], token + "A", strings.ToUpper(token), "1 OR 1=1"} {
			if a := v.plain("POST", "/widget/v1/w/"+key+"/poll", map[string]any{"token": bad}); a.status != 404 {
				t.Errorf("token %q: %d %s", bad, a.status, a.raw)
			}
		}
		// The token of one widget is nothing to another.
		if a := v.plain("POST", "/widget/v1/w/"+other+"/poll", map[string]any{"token": token}); a.status != 404 {
			t.Errorf("a token on another widget: %d %s", a.status, a.raw)
		}
		v.plain("POST", "/widget/v1/w/"+key+"/poll", map[string]any{"token": token}).want(t, 200, "own token")
		var stored int
		if err := db.QueryRow(context.Background(), `SELECT COUNT(*) FROM chat_widget_sessions WHERE token_hash = ?`, token).Scan(&stored); err != nil || stored != 0 {
			t.Errorf("the store keeps the token itself: %d %v", stored, err)
		}
	})
}

func TestLiveChatMessagesStayText(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		lc := newLiveChat(t, db)
		_, key := lc.widget(t, nil)
		v := lc.visitor("198.51.100.50")
		token := lc.session(t, v, key, map[string]any{"name": `<img src=x onerror=alert(1)>`})
		hostile := "<script>alert(document.cookie)</script>‮evil\u0000\u0007 <b>bold</b>"
		m := v.plain("POST", "/widget/v1/w/"+key+"/messages", map[string]any{"token": token, "text": hostile}).want(t, 201, "send")
		// The answer is JSON that no browser may read as a page.
		if ct := m.header.Get("Content-Type"); !strings.HasPrefix(ct, "application/json") || m.header.Get("X-Content-Type-Options") != "nosniff" {
			t.Errorf("content type %q, %v", ct, m.header)
		}
		want := "<script>alert(document.cookie)</script>evil <b>bold</b>"
		if got := m.data()["text"]; got != want {
			t.Errorf("stored %q, want %q", got, want)
		}
		got := lc.inbox.All()
		if len(got) != 1 || got[0].Text != want || got[0].VisitorName != `<img src=x onerror=alert(1)>` {
			t.Errorf("delivered %+v", got)
		}
		// The agent's answer reaches the waiting poll.
		sid := sessionID(t, db, token)
		done := make(chan answer, 1)
		go func() {
			done <- v.plain("POST", "/widget/v1/w/"+key+"/poll", map[string]any{"token": token, "after_id": m.data()["id"]})
		}()
		time.Sleep(50 * time.Millisecond)
		if err := lc.svc.Reply(context.Background(), sid, "Mira Novak", "Hello <i>there</i>", 0); err != nil {
			t.Fatal(err)
		}
		p := <-done
		msgs := p.data()["messages"].([]any)
		if len(msgs) != 1 || msgs[0].(map[string]any)["text"] != "Hello <i>there</i>" || msgs[0].(map[string]any)["author"] != "Mira Novak" {
			t.Errorf("poll %s", p.raw)
		}
	})
}

func sessionID(t *testing.T, db *store.DB, token string) int64 {
	t.Helper()
	var id int64
	if err := db.QueryRow(context.Background(), `SELECT id FROM chat_widget_sessions WHERE token_hash = ?`, widget.HashToken(token)).Scan(&id); err != nil {
		t.Fatal(err)
	}
	return id
}

func TestLiveChatWritesWithoutCookiesPassAndWithACookieNeedTheToken(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		lc := newLiveChat(t, db)
		_, key := lc.widget(t, nil)
		// An agent's browser with its console session on the same page.
		agent := lc.owner
		agent.headers["Origin"] = sitePage
		if a := agent.plain("POST", "/widget/v1/w/"+key+"/challenge", map[string]any{}); a.status != 403 {
			t.Errorf("a write with the session cookie and no CSRF token: %d %s", a.status, a.raw)
		}
		delete(agent.headers, "Origin")
		a := lc.visitor("198.51.100.60").plain("POST", "/widget/v1/w/"+key+"/challenge", map[string]any{})
		if a.status != 200 || len(a.header.Values("Set-Cookie")) != 0 {
			t.Errorf("a visitor's write: %d %v", a.status, a.header)
		}
	})
}

func TestLiveChatOfflineFormAndHours(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		lc := newLiveChat(t, db)
		_, key := lc.widget(t, map[string]any{"destination": nil, "offline_mail_to": "office@fernhill.example"})
		v := lc.visitor("198.51.100.70")
		if cfg := v.do("GET", "/widget/v1/w/"+key+"/config", nil).want(t, 200, "config").data(); cfg["online"] != false {
			t.Errorf("a widget without destination is online: %v", cfg)
		}
		if a := v.plain("POST", "/widget/v1/w/"+key+"/sessions", map[string]any{"text": "Hi"}); a.code() != "widget_challenge_failed" {
			t.Errorf("without the challenge: %d %s", a.status, a.raw)
		}
		ch := v.plain("POST", "/widget/v1/w/"+key+"/challenge", map[string]any{}).data()
		ans := widget.SolveProofOfWork(ch["token"].(string), int(ch["bits"].(float64)))
		if a := v.plain("POST", "/widget/v1/w/"+key+"/sessions", map[string]any{"challenge": ch["token"], "answer": ans, "text": "Hi"}); a.code() != "widget_offline" {
			t.Errorf("a chat while offline: %d %s", a.status, a.raw)
		}
		ch = v.plain("POST", "/widget/v1/w/"+key+"/challenge", map[string]any{}).data()
		ans = widget.SolveProofOfWork(ch["token"].(string), int(ch["bits"].(float64)))
		if a := v.plain("POST", "/widget/v1/w/"+key+"/offline", map[string]any{"challenge": ch["token"], "answer": ans, "name": "Pia", "email": "not-an-address", "text": "Call me"}); a.code() != "widget_field_invalid" {
			t.Errorf("an offline message without a mail address: %d %s", a.status, a.raw)
		}
		v.plain("POST", "/widget/v1/w/"+key+"/offline", map[string]any{"challenge": ch["token"], "answer": ans, "name": "Pia Krause",
			"email": "pia@fernhill.example", "text": "Please call me back."}).want(t, 201, "offline")
		got := lc.inbox.All()
		if len(got) != 1 || !got[0].Offline || got[0].Text != "Please call me back." {
			t.Errorf("delivered %+v", got)
		}
	})
}

// A server without the chat that carries visitors' conversations shows
// the offline form, refuses a chat before it keeps a session, and still
// takes the message of the form.
func TestLiveChatWithoutTheChatOffersTheOfflineForm(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		lc := &liveChat{}
		lc.server = newServerWith(t, db, nil, func(o *Options) {
			lc.svc = widget.NewService(widget.Options{DB: db, Challenge: widget.NewProofOfWork(6), PollWait: 300 * time.Millisecond})
			o.Widgets = lc.svc
		})
		lc.owner = lc.setup()
		_, key := lc.widget(t, nil)
		v := lc.visitor("198.51.100.75")
		if cfg := v.do("GET", "/widget/v1/w/"+key+"/config", nil).want(t, 200, "config").data(); cfg["online"] != false {
			t.Errorf("a server without the chat offers a chat: %v", cfg)
		}
		ch := v.plain("POST", "/widget/v1/w/"+key+"/challenge", map[string]any{}).data()
		ans := widget.SolveProofOfWork(ch["token"].(string), int(ch["bits"].(float64)))
		if a := v.plain("POST", "/widget/v1/w/"+key+"/sessions", map[string]any{"challenge": ch["token"], "answer": ans, "text": "Hi"}); a.code() != "widget_offline" {
			t.Errorf("a chat without the chat: %d %s", a.status, a.raw)
		}
		var n int
		if err := db.QueryRow(context.Background(), `SELECT COUNT(*) FROM chat_widget_sessions`).Scan(&n); err != nil || n != 0 {
			t.Errorf("a refused chat left %d sessions (%v)", n, err)
		}
		ch = v.plain("POST", "/widget/v1/w/"+key+"/challenge", map[string]any{}).data()
		ans = widget.SolveProofOfWork(ch["token"].(string), int(ch["bits"].(float64)))
		v.plain("POST", "/widget/v1/w/"+key+"/offline", map[string]any{"challenge": ch["token"], "answer": ans, "name": "Pia Krause",
			"email": "pia@fernhill.example", "text": "Please call me back."}).want(t, 201, "offline")
	})
}

func TestLiveChatBlocksAVisitorThroughTheAddressList(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		lc := newLiveChat(t, db)
		_, key := lc.widget(t, nil)
		v := lc.visitor("198.51.100.80")
		token := lc.session(t, v, key, map[string]any{"text": "spam"})
		visitors := lc.owner.do("GET", "/api/live-chat/visitors", nil).want(t, 200, "visitors").items()
		if len(visitors) != 1 {
			t.Fatalf("visitors %v", visitors)
		}
		vis := visitors[0].(map[string]any)
		if vis["address"] != "198.51.100.80" || vis["page_on_site"] != false || vis["widget_name"] != "Website" {
			t.Errorf("visitor %v", vis)
		}
		lc.owner.stepUp(ownerPassword)
		blocked := lc.owner.do("POST", "/api/live-chat/visitors/"+vis["id"].(string)+"/block", map[string]any{"hours": 2, "reason": "spam"}).want(t, 200, "block").data()
		if blocked["address"] != "198.51.100.80" {
			t.Errorf("block %v", blocked)
		}
		if a := v.plain("POST", "/widget/v1/w/"+key+"/poll", map[string]any{"token": token}); a.status != 403 {
			t.Errorf("the blocked visitor still polls: %d %s", a.status, a.raw)
		}
		if a := lc.client("198.51.100.80").send("GET", "/api/auth/state", nil, ""); a.status != 403 {
			t.Errorf("the blocked address reaches the console: %d", a.status)
		}
		// The agent's own address is refused.
		self := lc.visitor("192.0.2.10")
		lc.session(t, self, key, map[string]any{"text": "me"})
		visitors = lc.owner.do("GET", "/api/live-chat/visitors?limit=1", nil).want(t, 200, "visitors").items()
		if a := lc.owner.do("POST", "/api/live-chat/visitors/"+visitors[0].(map[string]any)["id"].(string)+"/block", map[string]any{}); a.code() != "security_locks_you_out" {
			t.Errorf("blocking one's own address: %d %s", a.status, a.raw)
		}
		log := lc.owner.do("GET", "/api/audit-log?limit=50", nil).want(t, 200, "audit")
		if !strings.Contains(string(log.raw), `"live_chat.visitor_blocked"`) {
			t.Error("no audit entry for the block")
		}
	})
}

func TestLiveChatCallGrantsReachOnlyTheDestination(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		lc := newLiveChat(t, db)
		ext := lc.owner.do("POST", "/api/extensions", map[string]any{"number": "301", "name": "Support desk"}).want(t, 201, "extension").data()["id"].(string)
		_, key := lc.widget(t, map[string]any{"call_enabled": true, "call_destination": map[string]any{"kind": "extension", "id": ext},
			"limits": map[string]any{"sessions_per_hour": 10, "messages_per_minute": 10, "calls_per_hour": 5, "calls_at_once": 1, "max_call_seconds": 600}})
		v := lc.visitor("198.51.100.90")
		token := lc.session(t, v, key, map[string]any{"name": "Pia \"<sip:evil>\""})
		if a := v.plain("POST", "/widget/v1/w/"+key+"/call", map[string]any{"token": token}); a.code() != "widget_calls_off" {
			t.Errorf("a call without Asterisk: %d %s", a.status, a.raw)
		}
		lc.ready = true
		g := v.plain("POST", "/widget/v1/w/"+key+"/call", map[string]any{"token": token}).want(t, 201, "grant").data()
		if g["target"] != "call" || g["socket_path"] != "/ws/widget-sip" || !strings.HasPrefix(g["user"].(string), engine.GuestEndpointPrefix) {
			t.Errorf("grant %v", g)
		}
		other := lc.visitor("198.51.100.91")
		second := lc.session(t, other, key, nil)
		if a := other.plain("POST", "/widget/v1/w/"+key+"/call", map[string]any{"token": second}); a.code() != "widget_busy" {
			t.Errorf("a second call with one slot: %d %s", a.status, a.raw)
		}
		user := g["user"].(string)
		if _, ok := lc.svc.ClaimGuest(context.Background(), user); ok {
			t.Error("the engine admits a guest whose socket is not open")
		}
		if _, err := lc.svc.OpenGrant(g["token"].(string), "https://evil.example"); err == nil {
			t.Error("a grant opens from another origin")
		}
		call, err := lc.svc.OpenGrant(g["token"].(string), sitePage)
		if err != nil {
			t.Fatal(err)
		}
		if _, err := lc.svc.OpenGrant(g["token"].(string), sitePage); err == nil {
			t.Error("a grant opens twice")
		}
		guest, ok := lc.svc.ClaimGuest(context.Background(), user)
		if !ok || guest.Destination != (engine.Ref{Kind: "extension", ID: ext}) || guest.MaxDuration != 10*time.Minute {
			t.Errorf("claim %+v %v", guest, ok)
		}
		if strings.ContainsAny(guest.Name, `"<>`) {
			t.Errorf("the caller name carries SIP syntax: %q", guest.Name)
		}
		if _, ok := lc.svc.ClaimGuest(context.Background(), user); ok {
			t.Error("one grant makes two calls")
		}
		lc.svc.GuestEnded(user)
		select {
		case <-call.Ended():
		case <-time.After(5 * time.Second):
			t.Fatal("the grant did not end with the call")
		}
		waitFor(t, func() bool { return lc.svc.ActiveCalls() == 0 })
		other.plain("POST", "/widget/v1/w/"+key+"/call", map[string]any{"token": second}).want(t, 201, "the slot is free again")
	})
}

func waitFor(t *testing.T, cond func() bool) {
	t.Helper()
	deadline := time.Now().Add(10 * time.Second)
	for !cond() {
		if time.Now().After(deadline) {
			t.Fatal("condition not met in time")
		}
		time.Sleep(10 * time.Millisecond)
	}
}

func TestEveryLiveChatRefusalHasAText(t *testing.T) {
	bundle := consoleLanguages(t)
	for _, err := range widget.Refusals {
		p, _ := widget.AsProblem(err)
		if got := bundle.T("en", "api_errors."+p.Code, nil); got == "api_errors."+p.Code || got == "" {
			t.Errorf("api_errors.%s has no English text", p.Code)
		}
		if p.Status < 400 || p.Status >= 600 || p.Status == http.StatusInternalServerError {
			t.Errorf("%s answers %d", p.Code, p.Status)
		}
	}
}
