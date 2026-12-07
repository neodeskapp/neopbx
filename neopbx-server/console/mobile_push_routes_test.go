package console

import (
	"context"
	"crypto/sha256"
	"encoding/base64"
	"encoding/json"
	"io"
	"log/slog"
	"net"
	"net/http"
	"net/http/httptest"
	"strconv"
	"strings"
	"sync/atomic"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/fake"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	intclock "github.com/neodeskapp/neopbx/neopbx-server/internal/clock"
	"github.com/neodeskapp/neopbx/neopbx-server/mobilepush"
	"github.com/neodeskapp/neopbx/relay"
	"github.com/neodeskapp/neopbx/relay/protocol"
	"github.com/neodeskapp/neopbx/relay/pushfake"
)

const pushSettingsPath = "/api/settings/push-relay"

func mobileServer(t *testing.T, db *store.DB, upstream *httptest.Server, registered func(string) bool) (*server, *mobilepush.Service) {
	t.Helper()
	var mobile *mobilepush.Service
	s := newServerWith(t, db, nil, func(o *Options) {
		o.Now = time.Now
		var err error
		mobile, err = mobilepush.New(mobilepush.Options{DB: db, Secret: o.Secret, Now: o.Now, HTTP: upstream.Client(), Registered: registered})
		if err != nil {
			t.Fatal(err)
		}
		o.MobilePush = mobile
	})
	ctx, cancel := context.WithCancel(t.Context())
	done := make(chan struct{})
	go func() { defer close(done); mobile.Run(ctx) }()
	t.Cleanup(func() { cancel(); <-done })
	return s, mobile
}

func waitMobile(t *testing.T, what string, ready func() bool) {
	t.Helper()
	deadline := time.Now().Add(5 * time.Second)
	for !ready() {
		if time.Now().After(deadline) {
			t.Fatalf("waiting for %s", what)
		}
		time.Sleep(5 * time.Millisecond)
	}
}

func mobileDevice(t *testing.T, owner *client, extension, name string) (string, string) {
	t.Helper()
	result := owner.do("POST", "/api/devices", map[string]any{"extension_id": extension, "kind": "app", "transport": "ws", "name": name}).want(t, 201, "app device").data()
	id := result["id"].(string)
	pass := owner.do("POST", "/api/devices/"+id+"/password/reveal", nil).want(t, 200, "device password").data()["sip_password"].(string)
	return id, pass
}

func pushRegistration(platform protocol.Platform, token, credential string) mobilepush.Registration {
	kind := "alert"
	if platform == protocol.IOSVoIP {
		kind = "voip"
	}
	return mobilepush.Registration{Platform: platform, Kind: kind, Token: token, AppID: "org.neopbx.app", AppVersion: "1.0.0", DeviceCredential: credential}
}

func TestMobilePushThroughConsoleRelayAndProviders(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		apple, apns := pushfake.Apple(t, nil)
		google, fcm := pushfake.Google(t, nil)
		r, err := relay.New(relay.Options{MasterKey: make([]byte, 32), RegistrationKey: "example", APNS: apns, FCM: fcm, Log: slog.New(slog.NewTextHandler(io.Discard, nil))})
		if err != nil {
			t.Fatal(err)
		}
		up := httptest.NewTLSServer(r.Handler())
		t.Cleanup(up.Close)
		s, mobile := mobileServer(t, db, up, nil)
		owner := s.setup()
		department := defaultDepartment(t, owner)
		ben := s.addUser(owner, "ben", department, "user")
		phone := s.login("ben", "ben-password", "192.0.2.24")
		change := map[string]any{"mode": "own", "url": up.URL, "register": true, "registration_key": "example"}
		phone.do("GET", pushSettingsPath, nil).want(t, 403, "only admins see settings")
		owner.do("PATCH", pushSettingsPath, change).want(t, 403, "step up")
		owner.stepUp(ownerPassword)
		settings := owner.do("PATCH", pushSettingsPath, change).want(t, 200, "register relay")
		serverID := settings.data()["server_id"].(string)
		if !protocol.ValidHandle(serverID) || strings.Contains(string(settings.raw), "registration_key") || strings.Contains(string(settings.raw), "sealed_key") {
			t.Fatal("invalid or exposed relay credential")
		}
		var stored string
		if err := db.QueryRow(t.Context(), `SELECT value FROM server_config WHERE key = 'mobile_push.relay'`).Scan(&stored); err != nil || !strings.Contains(stored, "sealed_key") || strings.Contains(stored, "example") {
			t.Fatal("relay credential is not sealed")
		}
		ext := owner.do("POST", "/api/extensions", map[string]any{"number": "202", "name": "Ben", "account_id": ben}).want(t, 201, "callee").data()["id"].(string)
		online, onlinePassword := mobileDevice(t, owner, ext, "Registered phone")
		android, androidPassword := mobileDevice(t, owner, ext, "Sleeping Android")
		ios, iosPassword := mobileDevice(t, owner, ext, "Sleeping iPhone")
		var firstCredential string
		for _, p := range []struct {
			id, password string
			platforms    []protocol.Platform
		}{
			{online, onlinePassword, []protocol.Platform{protocol.Android}},
			{android, androidPassword, []protocol.Platform{protocol.Android}},
			{ios, iosPassword, []protocol.Platform{protocol.IOSVoIP, protocol.IOSAlert}},
		} {
			credential := protocol.Handle() + protocol.Handle()
			if p.id == android {
				firstCredential = credential
			}
			phone.headers["X-Neopbx-Sip-Password"] = p.password
			for _, platform := range p.platforms {
				token := strings.Repeat("a"+p.id, 32)
				if platform != protocol.Android {
					token = strings.Repeat("0a", 32)
				}
				res := phone.do("PUT", "/api/me/devices/"+p.id+"/push", pushRegistration(platform, token, credential)).want(t, 200, "register phone")
				if res.data()["server_id"] != serverID {
					t.Fatal("phone received wrong relay id")
				}
			}
		}
		if n := len(auditActions(t, owner, "mobile_push.registered")); n != 4 {
			t.Fatalf("registrations audited: %d", n)
		}
		phone.headers["X-Neopbx-Sip-Password"] = onlinePassword
		phone.do("PUT", "/api/me/devices/"+android+"/push", pushRegistration(protocol.Android, strings.Repeat("z", 64), firstCredential)).want(t, 401, "wrong SIP credential")
		owner.headers["X-Neopbx-Sip-Password"] = androidPassword
		owner.do("DELETE", "/api/me/devices/"+android+"/push", nil).want(t, 404, "another account's device")

		// Run the actual engine with one registered and two sleeping apps.
		ast := fake.New(intclock.Real(), fake.Options{})
		dir := engine.NewMemoryDirectory()
		dir.AddExtension(engine.Extension{ID: "caller", Number: "201", Name: "Caller Example", DepartmentID: department})
		dir.AddExtension(engine.Extension{ID: ext, Number: "202", Name: "Ben", DepartmentID: department})
		dir.AddDevice(engine.Device{ID: "caller", ExtensionID: "caller"})
		caller := ast.AddPhone("dev-caller", asterisk.Party{Number: "201", Name: "Caller Example"}, fake.Behaviour{})
		var present *fake.Phone
		for _, id := range []string{online, android, ios} {
			dir.AddDevice(engine.Device{ID: id, ExtensionID: ext})
			device := ast.AddPhone("dev-"+id, asterisk.Party{Number: "202"}, fake.Behaviour{})
			device.SetOnline(id == online)
			if id == online {
				present = device
			}
		}
		eng, err := engine.New(engine.Config{Asterisk: ast, Directory: dir, Journal: engine.NewMemoryJournal(), Sink: mobile, Wakeable: mobile.Wakeable})
		if err != nil {
			t.Fatal(err)
		}
		ctx, cancel := context.WithCancel(t.Context())
		done := make(chan struct{})
		go func() { defer close(done); _ = eng.Run(ctx) }()
		defer func() { cancel(); <-done }()

		caller.Dial("202")
		waitMobile(t, "ring and two mobile wakes", func() bool { return present.Ringing() && len(apple.Requests()) == 1 && len(google.Requests()) == 1 })
		device := s.client("192.0.2.25")
		device.headers["Authorization"] = "Device " + firstCredential
		var msg struct {
			Message struct {
				Data struct {
					Handle string `json:"handle"`
				} `json:"data"`
			} `json:"message"`
		}
		if err := json.Unmarshal(google.Requests()[0].Body, &msg); err != nil {
			t.Fatal(err)
		}
		handle := msg.Message.Data.Handle
		path := "/api/me/devices/" + android + "/push/pending?handle=" + handle
		items := device.do("GET", path, nil).want(t, 200, "device can fetch its call").items()
		if len(items) != 1 || items[0].(map[string]any)["from_name"] != "Caller Example" {
			t.Fatalf("pending: %v", items)
		}
		device.do("GET", "/api/me/devices/"+ios+"/push/pending", nil).want(t, 401, "credential cannot read another device")
		if !present.Answer() {
			t.Fatal("registered phone could not answer")
		}
		waitMobile(t, "ended elsewhere at both providers", func() bool { return len(apple.Requests()) >= 2 && len(google.Requests()) >= 2 })
		appleSent, googleSent := apple.Requests(), google.Requests()
		if len(appleSent) != 2 || len(googleSent) != 2 || appleSent[1].Headers.Get("apns-push-type") != "background" || !strings.Contains(string(googleSent[1].Body), "ended_elsewhere") ||
			!strings.Contains(string(googleSent[1].Body), handle) {
			t.Fatal("wake repeated or ended wake missed")
		}
		if got := device.do("GET", path, nil).want(t, 200, "answered call gone").items(); len(got) != 0 {
			t.Fatal("an answered call stays pending")
		}
		caller.HangUp()

		// There is no SIP contact at all on the next call. The engine keeps
		// it ringing for the sleeping phones and then records a missed call.
		present.SetOnline(false)
		caller.Dial("202")
		waitMobile(t, "wake without any available device", func() bool { return len(apple.Requests()) >= 3 && len(google.Requests()) >= 3 })
		caller.HangUp()
		waitMobile(t, "cancelled call ends both wakes", func() bool { return len(apple.Requests()) >= 4 && len(google.Requests()) >= 4 })
		if items := device.do("GET", "/api/me/devices/"+android+"/push/pending", nil).want(t, 200, "missed call").items(); len(items) != 1 || items[0].(map[string]any)["state"] != "missed" {
			t.Fatalf("missed items: %v", items)
		}
		chat := owner.do("POST", "/api/chat/conversations", map[string]any{"kind": "direct", "account_id": ben}).want(t, 201, "chat conversation").data()["id"].(string)
		owner.do("POST", "/api/chat/conversations/"+chat+"/messages", map[string]any{"body": "Text stays in the phone system"}).want(t, 201, "chat message")
		waitMobile(t, "chat alert", func() bool {
			requests := apple.Requests()
			return len(requests) >= 5 && strings.Contains(string(requests[4].Body), "push_message")
		})
		if body := string(apple.Requests()[4].Body); strings.Contains(body, "Text stays") {
			t.Fatal("chat metadata leaked")
		}
		box := owner.do("POST", "/api/voicemail/boxes", map[string]any{"number": "600", "name": "Shared messages", "members": []string{ext}}).want(t, 201, "shared voicemail box").data()["id"].(string)
		num, err := strconv.ParseInt(box, 10, 64)
		if err != nil {
			t.Fatal(err)
		}
		mobile.Voicemail(num, 1, time.Now())
		waitMobile(t, "voicemail alert to mailbox member", func() bool {
			requests := apple.Requests()
			return len(requests) >= 6 && strings.Contains(string(requests[5].Body), "push_voicemail")
		})
		phone.do("POST", "/api/auth/logout", nil).want(t, 200, "sign out")
		device.do("GET", path, nil).want(t, 401, "device authority ended with sign-in")
	})
}

func TestMobilePushNotifierDiscardsOnlyGoneTokensAndReportsErrors(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		serverID := protocol.Handle()
		key := base64.RawURLEncoding.EncodeToString(make([]byte, sha256.Size))
		var requests atomic.Int32
		up := httptest.NewTLSServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			if r.URL.Path == protocol.RegisterPath {
				w.WriteHeader(201)
				_ = json.NewEncoder(w).Encode(protocol.Credential{ServerID: serverID, Key: key})
				return
			}
			body, _ := io.ReadAll(r.Body)
			var wake protocol.Wake
			if r.URL.Path != protocol.WakePath || protocol.Decode(strings.NewReader(string(body)), &wake) != nil || !wake.Valid() ||
				r.Header.Get("X-Neopbx-Signature") != protocol.Signature(key, serverID, r.Header.Get("X-Neopbx-Timestamp"), r.Header.Get("X-Neopbx-Nonce"), r.Header.Get("X-Neopbx-Epoch"), body) {
				http.Error(w, "bad wake request", 400)
				return
			}
			result := protocol.Gone
			if requests.Add(1) == 1 {
				result = protocol.Unavailable
				w.WriteHeader(503)
			}
			_ = json.NewEncoder(w).Encode(protocol.Answer{Result: result})
		}))
		t.Cleanup(up.Close)
		s, mobile := mobileServer(t, db, up, nil)
		owner := s.setup()
		owner.stepUp(ownerPassword)
		owner.do("PATCH", pushSettingsPath, map[string]any{"mode": "own", "url": up.URL, "register": true}).want(t, 200, "enrol relay")
		department := defaultDepartment(t, owner)
		person := s.addUser(owner, "kit", department, "user")
		client := s.login("kit", "kit-password", "192.0.2.27")
		ext := owner.do("POST", "/api/extensions", map[string]any{"number": "203", "name": "Kit", "account_id": person}).want(t, 201, "extension").data()["id"].(string)
		id, password := mobileDevice(t, owner, ext, "Phone")
		client.headers["X-Neopbx-Sip-Password"] = password
		client.do("PUT", "/api/me/devices/"+id+"/push", pushRegistration(protocol.Android, strings.Repeat("x", 64), protocol.Handle()+protocol.Handle())).want(t, 200, "Android registration")
		var account int64
		if err := db.QueryRow(t.Context(), `SELECT account_id FROM extensions WHERE number = '203'`).Scan(&account); err != nil {
			t.Fatal(err)
		}
		mobile.Message([]int64{account}, "conversation-id", time.Now())
		waitMobile(t, "failure status", func() bool { return mobile.Status().Failed == 1 })
		if !mobile.Wakeable(id) {
			t.Fatal("temporary error removed the token")
		}
		mobile.Message([]int64{account}, "conversation-id", time.Now())
		waitMobile(t, "token removal", func() bool { return mobile.Status().Expired == 1 && !mobile.Wakeable(id) })
		st := owner.do("GET", pushSettingsPath, nil).want(t, 200, "failure in status").data()["delivery"].(map[string]any)
		if st["failed"] != float64(1) || st["last_failure_at"] == nil {
			t.Fatal("missing delivery diagnostics")
		}
	})
}

func TestMobilePushPendingAuthSettingsValidationAndDeviceRemoval(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		serverID := protocol.Handle()
		key := base64.RawURLEncoding.EncodeToString(make([]byte, sha256.Size))
		up := httptest.NewTLSServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			if r.URL.Path == protocol.RegisterPath {
				w.WriteHeader(201)
				_ = json.NewEncoder(w).Encode(protocol.Credential{ServerID: serverID, Key: key})
				return
			}
			_ = json.NewEncoder(w).Encode(protocol.Answer{Result: protocol.Sent})
		}))
		t.Cleanup(up.Close)
		s, mobile := mobileServer(t, db, up, nil)
		owner := s.setup()
		owner.stepUp(ownerPassword)

		// Invalid relay settings are rejected with 400.
		for _, bad := range []map[string]any{
			{"mode": "own", "url": "http://relay.example.com"},
			{"mode": "own", "url": ""},
			{"mode": "own", "url": "https://relay.example.com/subpath"},
			{"mode": "off", "register": true},
			{"mode": "own", "url": up.URL, "registration_key": "secret-without-register"},
		} {
			owner.do("PATCH", pushSettingsPath, bad).want(t, 400, "invalid relay settings")
		}
		owner.do("PATCH", pushSettingsPath, map[string]any{"mode": "own", "url": up.URL, "register": true}).want(t, 200, "register relay")

		department := defaultDepartment(t, owner)
		person := s.addUser(owner, "nora", department, "user")
		phone := s.login("nora", "nora-password", "192.0.2.28")
		ext := owner.do("POST", "/api/extensions", map[string]any{"number": "204", "name": "Nora", "account_id": person}).want(t, 201, "extension").data()["id"].(string)
		id, password := mobileDevice(t, owner, ext, "Nora phone")
		cred := protocol.Handle() + protocol.Handle()
		phone.headers["X-Neopbx-Sip-Password"] = password
		phone.do("PUT", "/api/me/devices/"+id+"/push", pushRegistration(protocol.Android, strings.Repeat("n", 64), cred)).want(t, 200, "register")
		if !mobile.Wakeable(id) {
			t.Fatal("registered device is not wakeable")
		}

		// The pending route rejects signed-out callers, browser sessions without a device
		// credential, and Bearer tokens.
		pendingPath := "/api/me/devices/" + id + "/push/pending"
		anon := s.client("192.0.2.29")
		if a := anon.do("GET", pendingPath, nil).want(t, 401, "signed out"); a.code() != "mobile_push_credential_invalid" {
			t.Fatalf("signed out code %q", a.code())
		}
		if a := phone.do("GET", pendingPath, nil).want(t, 401, "session without device credential"); a.code() != "mobile_push_credential_invalid" {
			t.Fatalf("session code %q", a.code())
		}
		bearer := s.client("192.0.2.30")
		bearer.headers["Authorization"] = "Bearer " + cred
		if a := bearer.do("GET", pendingPath, nil).want(t, 401, "bearer scheme rejected"); a.code() != "mobile_push_credential_invalid" {
			t.Fatalf("bearer code %q", a.code())
		}
		bare := s.client("192.0.2.30")
		bare.headers["Authorization"] = cred
		if a := bare.do("GET", pendingPath, nil).want(t, 401, "missing Device scheme rejected"); a.code() != "mobile_push_credential_invalid" {
			t.Fatalf("bare credential code %q", a.code())
		}

		device := s.client("192.0.2.31")
		device.headers["Authorization"] = "Device " + cred
		device.do("GET", pendingPath, nil).want(t, 200, "device credential accepted")

		// Deleting the device cascades to push registrations and pending items and
		// refreshes the wakeable set immediately through calling.Store.OnChange.
		owner.do("DELETE", "/api/devices/"+id, nil).want(t, 200, "delete device")
		waitMobile(t, "deleted device leaves wakeable set", func() bool { return !mobile.Wakeable(id) })
		device.do("GET", pendingPath, nil).want(t, 401, "deleted device loses pending access")
		var rows int
		if err := db.QueryRow(t.Context(), `SELECT COUNT(*) FROM mobile_push_tokens WHERE device_id = ?`, id).Scan(&rows); err != nil || rows != 0 {
			t.Fatalf("tokens left after device delete: %d (%v)", rows, err)
		}
	})
}

func TestMobilePushDefaultClientGuardsRelayConnectionsWithSSRFGuard(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		ln, err := net.Listen("tcp", "127.0.0.1:0")
		if err != nil {
			t.Fatal(err)
		}
		t.Cleanup(func() { _ = ln.Close() })
		var hit atomic.Bool
		go func() {
			for {
				conn, err := ln.Accept()
				if err != nil {
					return
				}
				hit.Store(true)
				_ = conn.Close()
			}
		}()

		s := newServer(t, db, nil)
		owner := s.setup()
		owner.stepUp(ownerPassword)

		// Without an overridden test HTTP client, the server's default relay client must go
		// through console/ssrfguard and refuse loopback, private and metadata addresses before connect.
		for _, blockedURL := range []string{"https://" + ln.Addr().String(), "https://169.254.169.254"} {
			a := owner.do("PATCH", pushSettingsPath, map[string]any{"mode": "own", "url": blockedURL, "register": true}).want(t, 502, "ssrfguard blocks private/metadata relay")
			if a.code() != "mobile_push_register_failed" {
				t.Fatalf("unexpected error code for %s: %q", blockedURL, a.code())
			}
		}
		if hit.Load() {
			t.Fatal("default push relay client connected to a loopback address past ssrfguard")
		}
	})
}
