package console

import (
	"context"
	"encoding/json"
	"os"
	"path/filepath"
	"io"
	"log/slog"
	"strings"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/discord"
	"github.com/neodeskapp/neopbx/neopbx-server/discord/discordfake"
	"github.com/neodeskapp/neopbx/neopbx-server/discordcalls"
)

// discordServer is a console with the Discord service against a fake
// Discord.
func discordServer(t *testing.T, db *store.DB) (*server, *discordfake.Fake) {
	t.Helper()
	f, err := discordfake.New(discordfake.Options{})
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(f.Close)
	m := discord.NewManager(discord.Options{API: f.API(), Gateway: f.Gateway(), Log: slog.New(slog.NewTextHandler(io.Discard, nil))})
	t.Cleanup(m.Close)
	svc, err := discordcalls.New(discordcalls.Options{DB: db, Secret: "a-test-secret-of-length", Manager: m, API: f.API()})
	if err != nil {
		t.Fatal(err)
	}
	return newServerWith(t, db, nil, func(o *Options) { o.Discord = svc }), f
}

// connectBot saves the fake's bot and waits until it sees its server.
func connectBot(t *testing.T, owner *client) string {
	t.Helper()
	owner.stepUp(ownerPassword)
	id := owner.do("POST", "/api/discord/bots", map[string]any{"name": "Fernhill bot", "token": discordfake.Token}).
		want(t, 201, "connect").data()["id"].(string)
	deadline := time.Now().Add(10 * time.Second)
	for {
		a := owner.do("GET", "/api/discord/bots/"+id, nil).want(t, 200, "bot").data()
		if servers, _ := a["servers"].([]any); a["state"] == "connected" && len(servers) == 1 {
			return id
		}
		if time.Now().After(deadline) {
			t.Fatalf("the bot did not connect: %v", a)
		}
		time.Sleep(20 * time.Millisecond)
	}
}

func supportInput(bot, dept, number string) map[string]any {
	return map[string]any{"bot_id": bot, "guild_id": discordfake.GuildID, "channel_id": discordfake.ChannelSupport,
		"number": number, "name": "Support on Discord", "department_id": dept}
}

// The bot's token is accepted only from someone with integration.edit
// after a step-up, is never answered or written to the audit log, and is
// stored sealed. An account's token and a token Discord refuses are
// refused.
func TestADiscordBotsTokenIsWriteOnly(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s, f := discordServer(t, db)
		owner := s.setup()
		main := defaultDepartment(t, owner)
		s.addUser(owner, "mia", main, "manager")
		mia := s.login("mia", "mia-password", "192.0.2.181")
		if a := mia.do("GET", "/api/discord/bots", nil); a.status != 403 {
			t.Errorf("a manager lists the bots: %d %s", a.status, a.raw)
		}
		if a := owner.do("POST", "/api/discord/bots", map[string]any{"token": discordfake.Token}); a.status != 403 || a.code() != "step_up_required" {
			t.Fatalf("connect without a step-up: %d %s", a.status, a.raw)
		}
		owner.stepUp(ownerPassword)
		if a := owner.do("POST", "/api/discord/bots", map[string]any{"token": "mfa." + strings.Repeat("x", 80)}); a.code() != "discord_user_token" {
			t.Errorf("an account's token: %d %s", a.status, a.raw)
		}
		if a := owner.do("POST", "/api/discord/bots", map[string]any{"token": "not a token"}); a.code() != "discord_token_invalid" {
			t.Errorf("not a token: %d %s", a.status, a.raw)
		}
		f.RefuseToken(true)
		if a := owner.do("POST", "/api/discord/bots", map[string]any{"token": discordfake.Token}); a.code() != "discord_token_refused" {
			t.Errorf("a refused token: %d %s", a.status, a.raw)
		}
		f.RefuseToken(false)
		id := connectBot(t, owner)
		for _, path := range []string{"/api/discord/bots", "/api/discord/bots/" + id} {
			if raw := string(owner.do("GET", path, nil).want(t, 200, path).raw); strings.Contains(raw, discordfake.Token) || strings.Contains(raw, "token") {
				t.Errorf("%s shows the token: %s", path, raw)
			}
		}
		b := owner.do("GET", "/api/discord/bots/"+id, nil).data()
		if !strings.Contains(b["invite_url"].(string), "permissions=70255616") || b["application_id"] != discordfake.AppID {
			t.Errorf("bot %v", b)
		}
		var n int
		if err := db.QueryRow(context.Background(), `SELECT COUNT(*) FROM audit_log WHERE details LIKE ?`, "%"+discordfake.Token[:20]+"%").Scan(&n); err != nil {
			t.Fatal(err)
		}
		if n != 0 {
			t.Error("the audit log holds the token")
		}
		if err := db.QueryRow(context.Background(), `SELECT COUNT(*) FROM discord_bots WHERE token LIKE ?`, "%"+discordfake.Token[:20]+"%").Scan(&n); err != nil {
			t.Fatal(err)
		}
		if n != 0 {
			t.Error("the token is stored in plain text")
		}
		if err := db.QueryRow(context.Background(), `SELECT COUNT(*) FROM audit_log WHERE action = 'discord_bot.connected'`).Scan(&n); err != nil || n != 1 {
			t.Errorf("connected entries: %d %v", n, err)
		}
		owner.do("DELETE", "/api/discord/bots/"+id, nil).want(t, 200, "remove")
		if a := owner.do("GET", "/api/discord/bots/"+id, nil); a.status != 404 {
			t.Errorf("a removed bot: %d %s", a.status, a.raw)
		}
	})
}

// A manager of one department sets up and sees channels of that
// department only; another department's channel answers like a missing
// one, and a person without discord.edit cannot change one.
func TestDiscordChannelsStayInTheirDepartment(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s, _ := discordServer(t, db)
		owner := s.setup()
		main := defaultDepartment(t, owner)
		sales := s.department(owner, "Sales")
		bot := connectBot(t, owner)
		s.addUser(owner, "mia", sales, "manager")
		s.addUser(owner, "uma", sales, "user")
		mia := s.login("mia", "mia-password", "192.0.2.181")
		uma := s.login("uma", "uma-password", "192.0.2.182")

		if a := mia.do("POST", "/api/discord/channels", supportInput(bot, main, "850")); a.status != 403 {
			t.Errorf("a sales manager makes a channel in the main department: %d %s", a.status, a.raw)
		}
		if a := uma.do("POST", "/api/discord/channels", supportInput(bot, sales, "850")); a.status != 403 {
			t.Errorf("a user makes a channel: %d %s", a.status, a.raw)
		}
		ch := mia.do("POST", "/api/discord/channels", supportInput(bot, sales, "850")).want(t, 201, "create").data()
		if ch["channel_name"] != "Support" || ch["guild_name"] != "Fernhill IT" || ch["outside_people"] != true ||
			ch["has_pin"] != false || ch["max_minutes"] != float64(180) || ch["show_caller_name"] != false {
			t.Errorf("channel %v", ch)
		}
		id := ch["id"].(string)
		if a := owner.do("POST", "/api/discord/channels", map[string]any{"bot_id": bot, "guild_id": discordfake.GuildID,
			"channel_id": discordfake.ChannelSupport, "number": "851", "name": "Again"}); a.code() != "discord_channel_taken" {
			t.Errorf("the same Discord channel twice: %d %s", a.status, a.raw)
		}
		lounge := owner.do("POST", "/api/discord/channels", map[string]any{"bot_id": bot, "guild_id": discordfake.GuildID,
			"channel_id": discordfake.ChannelLounge, "number": "852", "name": "Lounge", "department_id": main}).want(t, 201, "lounge").data()["id"].(string)

		list := mia.do("GET", "/api/discord/channels", nil).want(t, 200, "list").data()
		if items := list["items"].([]any); len(items) != 1 || items[0].(map[string]any)["id"] != id {
			t.Errorf("the sales manager sees %v", list)
		}
		missing := mia.do("GET", "/api/discord/channels/999999", nil)
		foreign := mia.do("GET", "/api/discord/channels/"+lounge, nil)
		if missing.status != 404 || foreign.status != 404 || string(missing.raw) != string(foreign.raw) {
			t.Errorf("another department's channel: %d %s, a missing one: %d %s", foreign.status, foreign.raw, missing.status, missing.raw)
		}
		if a := mia.do("PATCH", "/api/discord/channels/"+lounge, map[string]any{"name": "Mine"}); a.status != 404 {
			t.Errorf("a change to another department's channel: %d %s", a.status, a.raw)
		}
		if a := uma.do("PATCH", "/api/discord/channels/"+id, map[string]any{"name": "Mine"}); a.status != 403 {
			t.Errorf("a user changes a channel: %d %s", a.status, a.raw)
		}
		// Who gets in: a PIN, a caller list, and the audit says who changed it.
		upd := mia.do("PATCH", "/api/discord/channels/"+id, map[string]any{"pin": "582946", "callers": []string{"+49 30 23125 123"},
			"outside_people": false}).want(t, 200, "access").data()
		if upd["has_pin"] != true || upd["outside_people"] != false || len(upd["callers"].([]any)) != 1 || upd["callers"].([]any)[0] != "+493023125123" {
			t.Errorf("after the change %v", upd)
		}
		if a := mia.do("PATCH", "/api/discord/channels/"+id, map[string]any{"pin": "1234"}); a.code() != "pin_too_simple" {
			t.Errorf("a simple PIN: %d %s", a.status, a.raw)
		}
		if a := mia.do("PATCH", "/api/discord/channels/"+id, map[string]any{"callers": []string{"call me"}}); a.code() != "discord_caller_invalid" {
			t.Errorf("a caller that is no number: %d %s", a.status, a.raw)
		}
		var n int
		if err := db.QueryRow(context.Background(), `SELECT COUNT(*) FROM audit_log WHERE action = 'discord_channel.access_changed' AND details LIKE '%582946%'`).Scan(&n); err != nil || n != 0 {
			t.Errorf("the audit log holds the PIN: %d %v", n, err)
		}
		if err := db.QueryRow(context.Background(), `SELECT COUNT(*) FROM audit_log WHERE action = 'discord_channel.access_changed'`).Scan(&n); err != nil || n != 1 {
			t.Errorf("access changes in the audit log: %d %v", n, err)
		}
		mia.do("DELETE", "/api/discord/channels/"+id, nil).want(t, 200, "delete")
		// The number is free again.
		mia.do("POST", "/api/discord/channels", supportInput(bot, sales, "850")).want(t, 201, "again")
	})
}

// In multi-company mode a channel lets in people of its own company only.
func TestADiscordChannelKeepsToItsCompany(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s, _ := discordServer(t, db)
		owner := s.setup()
		main := defaultDepartment(t, owner)
		other := s.department(owner, "Other company")
		bot := connectBot(t, owner)
		if _, err := db.Exec(context.Background(), `INSERT INTO server_config (key, value, updated_at) VALUES (?, '1', ?)`,
			access.MultiCompanyKey, store.TimeValue(time.Now())); err != nil {
			t.Fatal(err)
		}
		in := supportInput(bot, main, "850")
		in["inside_everyone"] = true
		if a := owner.do("POST", "/api/discord/channels", in); a.code() != "discord_departments_invalid" {
			t.Errorf("everyone in multi-company mode: %d %s", a.status, a.raw)
		}
		in = supportInput(bot, main, "850")
		in["inside_department_ids"] = []string{other}
		if a := owner.do("POST", "/api/discord/channels", in); a.code() != "discord_departments_invalid" {
			t.Errorf("another company's department: %d %s", a.status, a.raw)
		}
		in["inside_department_ids"] = []string{main}
		owner.do("POST", "/api/discord/channels", in).want(t, 201, "own company")
	})
}

// Every refusal of the Discord routes has a text in every language.
func TestEveryDiscordRefusalHasAText(t *testing.T) {
	files, err := filepath.Glob(filepath.Join("static", "files", "lang", "*.json"))
	if err != nil || len(files) != 26 {
		t.Fatalf("%d language files: %v", len(files), err)
	}
	for _, f := range files {
		raw, err := os.ReadFile(f)
		if err != nil {
			t.Fatal(err)
		}
		var texts struct {
			APIErrors map[string]string `json:"api_errors"`
		}
		if err := json.Unmarshal(raw, &texts); err != nil {
			t.Fatal(err)
		}
		for _, e := range discordcalls.Refusals {
			p, ok := calling.AsProblem(e)
			if !ok {
				t.Fatalf("%v is no problem", e)
			}
			if texts.APIErrors[p.Code] == "" {
				t.Errorf("%s has no text for %s", filepath.Base(f), p.Code)
			}
		}
	}
}
