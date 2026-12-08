package overview

import (
	"context"
	"database/sql"
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"slices"
	"sort"
	"strconv"
	"strings"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/backup"
	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/auditlog"
	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/console/config"
	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/kit"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/routeutil"
	"github.com/neodeskapp/neopbx/neopbx-server/console/serversettings"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/live"
	"github.com/neodeskapp/neopbx/neopbx-server/storage"
	"github.com/neodeskapp/neopbx/neopbx-server/updater"
	"github.com/neodeskapp/neopbx/neopbx-server/voicemail"
)

// HomeDisks lets tests replace storage.Disks when checking disk alerts.
var HomeDisks func(*config.Config, storage.Thresholds) []storage.Disk

// HomeDeps holds the services Admin Home reads alongside kit.Deps.
type HomeDeps struct {
	Backups *backup.Service
	Updates *updater.Service
	Now     func() time.Time
}

type homeHandlers struct {
	d       *kit.Deps
	backups *backup.Service
	updates *updater.Service
	now     func() time.Time
}

// RegisterHome adds GET /api/console/home for Admin > Home.
func RegisterHome(d *kit.Deps, deps HomeDeps) {
	if d.Store == nil {
		return
	}
	now := deps.Now
	if now == nil {
		now = time.Now
	}
	h := &homeHandlers{d: d, backups: deps.Backups, updates: deps.Updates, now: now}
	d.Router.Get("/api/console/home", h.get, d.RequireAuth)
}

// Home modes.
const (
	HomeModeRunning = "running"
	HomeModeSetup   = "setup"
)

// Attention severities.
const (
	SeverityCritical = "critical"
	SeverityWarning  = "warning"
)

// Attention item kinds.
const (
	AttentionPhoneEngineDown     = "phone_engine_down"
	AttentionPhoneEngineOff      = "phone_engine_off"
	AttentionLinesDown           = "lines_down"
	AttentionLinesOff            = "lines_off"
	AttentionPeopleUnreachable   = "people_unreachable"
	AttentionVoicemailFull       = "voicemail_full"
	AttentionBackupFailed        = "backup_failed"
	AttentionBackupOverdue       = "backup_overdue"
	AttentionDiskFull            = "disk_full"
	AttentionDiskLow             = "disk_low"
	AttentionCertificateExpired  = "certificate_expired"
	AttentionCertificateExpiring = "certificate_expiring"
	AttentionMailFailing         = "mail_failing"
	AttentionUpdateReady         = "update_ready"
)

// Setup step keys.
const (
	StepConnectLine = "connect_line"
	StepAddNumbers  = "add_numbers"
	StepAddPeople   = "add_people"
	StepRouteCalls  = "route_calls"
)

// HomeAnswer is the payload of GET /api/console/home.
type HomeAnswer struct {
	Mode           string          `json:"mode"`
	ServerName     string          `json:"server_name"`
	Attention      []AttentionItem `json:"attention"`
	Figures        HomeFigures     `json:"figures"`
	RecentActivity *[]ActivityItem `json:"recent_activity"`
	Setup          SetupGuide      `json:"setup"`
}

// AttentionItem is one problem that needs an admin's attention now, with one
// action leading to the page that fixes it.
type AttentionItem struct {
	Kind     string            `json:"kind"`
	Severity string            `json:"severity"`
	Count    int               `json:"count"`
	Href     string            `json:"href"`
	Details  map[string]string `json:"details"`
}

// HomeFigures holds the summary figures the signed-in admin may see. Any
// figure outside the admin's permissions is null.
type HomeFigures struct {
	People    *PeopleFigure    `json:"people"`
	Lines     *LinesFigure     `json:"lines"`
	LiveCalls *LiveCallsFigure `json:"live_calls"`
	Version   *VersionFigure   `json:"version"`
}

type PeopleFigure struct {
	Reachable int    `json:"reachable"`
	Count     int    `json:"count"`
	Href      string `json:"href"`
}

type LinesFigure struct {
	Registered int    `json:"registered"`
	Count      int    `json:"count"`
	Href       string `json:"href"`
}

type LiveCallsFigure struct {
	Count int    `json:"count"`
	Href  string `json:"href"`
}

type VersionFigure struct {
	Current   string  `json:"current"`
	Available *string `json:"available"`
	Href      string  `json:"href"`
}

// ActivityItem is one recent administrative change from the audit log.
type ActivityItem struct {
	ID         string     `json:"id"`
	At         httpx.Time `json:"at"`
	ActorName  string     `json:"actor_name"`
	Action     string     `json:"action"`
	TargetType string     `json:"target_type"`
	TargetID   string     `json:"target_id"`
	Summary    string     `json:"summary"`
}

// SetupGuide is the server-evaluated setup progress for a new system.
type SetupGuide struct {
	Done  int         `json:"done"`
	Count int         `json:"count"`
	Steps []SetupStep `json:"steps"`
}

// SetupStep is one step of the setup guide.
type SetupStep struct {
	Key     string `json:"key"`
	Done    bool   `json:"done"`
	Href    string `json:"href"`
	Summary string `json:"summary"`
}

func hasAdminArea(g *access.Grants) bool {
	for _, area := range access.Nav(g, func(string) string { return "" }) {
		if area.ID == "admin" {
			return true
		}
	}
	return false
}

// intersectScope returns the departments present in both a and b.
func intersectScope(a, b access.Scope) access.Scope {
	if a.None() || b.None() {
		return access.Scope{}
	}
	if a.All {
		return b
	}
	if b.All {
		return a
	}
	var ids []int64
	for _, id := range a.IDs {
		if slices.Contains(b.IDs, id) {
			ids = append(ids, id)
		}
	}
	return access.Scope{IDs: ids}
}

func joinTop(names []string, limit int) string {
	if len(names) == 0 {
		return ""
	}
	if len(names) <= limit {
		return strings.Join(names, ", ")
	}
	return fmt.Sprintf("%s (+%d)", strings.Join(names[:limit], ", "), len(names)-limit)
}

func (h *homeHandlers) get(w http.ResponseWriter, r *http.Request) {
	g := authn.Grants(r)
	if !hasAdminArea(g) {
		routeutil.Fail(w, r, http.StatusForbidden, "api_errors.admin_area_required", "permission_denied")
		return
	}
	ctx := r.Context()
	now := h.now().UTC()

	gen, err := serversettings.Read(ctx, h.d.Store)
	if err != nil {
		routeutil.Internal(w, r, "home settings", err)
		return
	}
	serverName := strings.TrimSpace(gen.ServerName)
	if serverName == "" {
		serverName = "NeoPBX"
	}

	out := HomeAnswer{
		Mode:       HomeModeRunning,
		ServerName: serverName,
		Attention:  []AttentionItem{},
		Setup:      SetupGuide{Steps: []SetupStep{}},
	}

	var attention []AttentionItem

	// 1. Server-level checks (server.config)
	if g.Has("server.config") {
		if h.d.PBX == nil {
			attention = append(attention, AttentionItem{
				Kind: AttentionPhoneEngineOff, Severity: SeverityWarning, Count: 1,
				Href: "/admin/settings/network/phone-engine", Details: map[string]string{},
			})
		} else if !h.d.PBX.Connected() {
			attention = append(attention, AttentionItem{
				Kind: AttentionPhoneEngineDown, Severity: SeverityCritical, Count: 1,
				Href: "/admin/settings/network/phone-engine", Details: map[string]string{},
			})
		}

		if item, ok := h.diskAttention(ctx); ok {
			attention = append(attention, item)
		}
		if item, ok := h.certificateAttention(now); ok {
			attention = append(attention, item)
		}
		if item, ok, err := h.mailAttention(ctx, now); err != nil {
			routeutil.Internal(w, r, "home mail", err)
			return
		} else if ok {
			attention = append(attention, item)
		}

		var avail *string
		if h.updates != nil {
			if st := h.updates.Status(); st.Available != nil && st.Available.Version != "" {
				v := st.Available.Version
				avail = &v
				attention = append(attention, AttentionItem{
					Kind: AttentionUpdateReady, Severity: SeverityWarning, Count: 1,
					Href:    "/admin/settings/backup/system",
					Details: map[string]string{"current": h.d.Version, "available": v},
				})
			}
		}
		out.Figures.Version = &VersionFigure{
			Current:   h.d.Version,
			Available: avail,
			Href:      "/admin/settings/backup/system",
		}
	}

	// 2. Backups (backup.view)
	if g.Has("backup.view") {
		if item, ok, err := h.backupAttention(ctx, now); err != nil {
			routeutil.Internal(w, r, "home backups", err)
			return
		} else if ok {
			attention = append(attention, item)
		}
	}

	// 3. Lines / trunks (trunk.view)
	trunkCount := 0
	if trunkScope := g.Scope("trunk.view"); !trunkScope.None() {
		trunks, _, err := calling.ListTrunks(ctx, h.d.Store, trunkScope, MaxDevices, 0)
		if err != nil {
			routeutil.Internal(w, r, "home trunks", err)
			return
		}
		trunkCount = len(trunks)
		var downIDs, offIDs []int64
		var downNames, offNames []string
		registeredCount := 0
		enabledCount := 0
		firstEnabledID := int64(0)
		firstEnabledName := ""
		firstUpName := ""
		for _, t := range trunks {
			id := idText(t.ID)
			if !t.Enabled {
				offIDs = append(offIDs, t.ID)
				offNames = append(offNames, t.Name)
				continue
			}
			enabledCount++
			if firstEnabledID == 0 {
				firstEnabledID = t.ID
				firstEnabledName = t.Name
			}
			if st, ok := h.d.Live.TrunkOf(id); ok {
				switch st.State {
				case live.TrunkUp:
					registeredCount++
					if firstUpName == "" {
						firstUpName = t.Name
					}
				case live.TrunkDown:
					downIDs = append(downIDs, t.ID)
					downNames = append(downNames, t.Name)
				}
			}
		}
		out.Figures.Lines = &LinesFigure{
			Registered: registeredCount,
			Count:      len(trunks),
			Href:       "/admin/lines",
		}
		if len(downIDs) > 0 {
			href := "/admin/lines"
			if len(downIDs) == 1 {
				href = "/admin/lines/providers/" + idText(downIDs[0])
			}
			details := map[string]string{"names": joinTop(downNames, 3)}
			if len(downNames) == 1 {
				details["name"] = downNames[0]
			}
			attention = append(attention, AttentionItem{
				Kind: AttentionLinesDown, Severity: SeverityCritical, Count: len(downIDs),
				Href: href, Details: details,
			})
		}
		if len(offIDs) > 0 {
			href := "/admin/lines"
			if len(offIDs) == 1 {
				href = "/admin/lines/providers/" + idText(offIDs[0])
			}
			details := map[string]string{"names": joinTop(offNames, 3)}
			if len(offNames) == 1 {
				details["name"] = offNames[0]
			}
			attention = append(attention, AttentionItem{
				Kind: AttentionLinesOff, Severity: SeverityWarning, Count: len(offIDs),
				Href: href, Details: details,
			})
		}
		lineSummary := firstUpName
		if lineSummary == "" {
			lineSummary = firstEnabledName
		}
		lineHref := "/admin/lines"
		if enabledCount == 1 && firstEnabledID != 0 {
			lineHref = "/admin/lines/providers/" + idText(firstEnabledID)
		}
		out.Setup.Steps = append(out.Setup.Steps, SetupStep{
			Key: StepConnectLine, Done: enabledCount > 0, Href: lineHref, Summary: lineSummary,
		})
	}

	// 4. Numbers / DIDs (number.view)
	didStepDone := false
	if numScope := g.Scope("number.view"); !numScope.None() {
		cond, args := numScope.SQL("department_id")
		var didCount int
		if err := h.d.Store.QueryRow(ctx, `SELECT COUNT(*) FROM dids WHERE `+cond, args...).Scan(&didCount); err != nil {
			routeutil.Internal(w, r, "home dids", err)
			return
		}
		didStepDone = didCount > 0
		summary := ""
		if didCount > 0 {
			summary = strconv.Itoa(didCount)
		}
		out.Setup.Steps = append(out.Setup.Steps, SetupStep{
			Key: StepAddNumbers, Done: didStepDone, Href: "/admin/incoming-calls", Summary: summary,
		})
	}

	// 5. People reachability & Add people step
	extScope := g.Scope("extension.view")
	devScope := g.Scope("device.view")
	acctScope := g.Scope("account.view")
	peopleHref := "/admin/people"
	if acctScope.None() {
		peopleHref = "/admin/people/extensions"
	}
	if peopleScope := intersectScope(extScope, devScope); !peopleScope.None() {
		fig, item, err := h.peopleReachability(ctx, peopleScope, peopleHref)
		if err != nil {
			routeutil.Internal(w, r, "home people", err)
			return
		}
		out.Figures.People = &fig
		if item != nil {
			attention = append(attention, *item)
		}
	}

	peopleStepDone := false
	enabledExtCount := 0
	if !extScope.None() {
		cond, args := extScope.SQL("department_id")
		if err := h.d.Store.QueryRow(ctx, `SELECT COUNT(*) FROM extensions WHERE enabled = 1 AND `+cond, args...).Scan(&enabledExtCount); err != nil {
			routeutil.Internal(w, r, "home extensions", err)
			return
		}
		peopleStepDone = enabledExtCount > 0
		summary := ""
		if enabledExtCount > 0 {
			summary = strconv.Itoa(enabledExtCount)
		}
		out.Setup.Steps = append(out.Setup.Steps, SetupStep{
			Key: StepAddPeople, Done: peopleStepDone, Href: peopleHref, Summary: summary,
		})
	} else if !acctScope.None() {
		acctCount, err := h.activeAccountCount(ctx, acctScope)
		if err != nil {
			routeutil.Internal(w, r, "home accounts", err)
			return
		}
		peopleStepDone = acctCount > 1
		summary := ""
		if acctCount > 1 {
			summary = strconv.Itoa(acctCount)
		}
		out.Setup.Steps = append(out.Setup.Steps, SetupStep{
			Key: StepAddPeople, Done: peopleStepDone, Href: "/admin/people", Summary: summary,
		})
	}

	// 6. Incoming call routing step (number/officehours/ringgroup/queue/ivr/callflow view)
	routeStepDone := false
	if routeHref, hasRoutePerm := firstRoutingHref(g); hasRoutePerm {
		var err error
		routeStepDone, err = h.hasIncomingRouting(ctx, g)
		if err != nil {
			routeutil.Internal(w, r, "home routing", err)
			return
		}
		out.Setup.Steps = append(out.Setup.Steps, SetupStep{
			Key: StepRouteCalls, Done: routeStepDone, Href: routeHref, Summary: "",
		})
	}

	// 7. Voicemail capacity (voicemail.view)
	if vmScope := g.Scope("voicemail.view"); !vmScope.None() {
		if item, ok, err := h.voicemailAttention(ctx, vmScope); err != nil {
			routeutil.Internal(w, r, "home voicemail", err)
			return
		} else if ok {
			attention = append(attention, item)
		}
	}

	// 8. Live calls figure (call.view)
	hasCalls := false
	if callScope := g.Scope("call.view"); !callScope.None() {
		liveCount := 0
		if h.d.PBX != nil {
			calls, err := h.d.PBX.Calls(ctx)
			if err != nil && !errors.Is(err, engine.ErrStopped) {
				routeutil.Internal(w, r, "home live calls", err)
				return
			}
			for _, c := range calls {
				lc := live.CallOf(c, nil)
				if g.HasIn("call.view", lc.Department()) {
					liveCount++
				}
			}
		}
		out.Figures.LiveCalls = &LiveCallsFigure{Count: liveCount, Href: "/supervisor/live"}
		if enabledExtCount > 0 {
			cond, args := callScope.SQL("department_id")
			var n int
			if err := h.d.Store.QueryRow(ctx, `SELECT COUNT(*) FROM calls WHERE `+cond, args...).Scan(&n); err != nil {
				routeutil.Internal(w, r, "home calls", err)
				return
			}
			hasCalls = n > 0
		}
	}

	// 9. Recent activity (audit.view)
	if auditScope := g.Scope("audit.view"); !auditScope.None() {
		items, err := h.recentActivity(ctx, auditScope)
		if err != nil {
			routeutil.Internal(w, r, "home activity", err)
			return
		}
		out.RecentActivity = &items
	}

	// Order attention: critical items first, preserving check priority within each severity.
	sort.SliceStable(attention, func(i, j int) bool {
		return severityRank(attention[i].Severity) < severityRank(attention[j].Severity)
	})
	if attention != nil {
		out.Attention = attention
	}

	// Compute setup progress and whether the system is new (setup) or running.
	out.Setup.Count = len(out.Setup.Steps)
	for _, s := range out.Setup.Steps {
		if s.Done {
			out.Setup.Done++
		}
	}
	hasRunningActivity := (enabledExtCount > 0 && hasCalls) ||
		(trunkCount > 0 && didStepDone && peopleStepDone && routeStepDone)
	if out.Setup.Count > 0 && out.Setup.Done < out.Setup.Count && !hasRunningActivity {
		out.Mode = HomeModeSetup
	} else {
		out.Mode = HomeModeRunning
	}

	kit.OK(w, r, out)
}

func severityRank(s string) int {
	if s == SeverityCritical {
		return 0
	}
	return 1
}

func (h *homeHandlers) diskAttention(ctx context.Context) (AttentionItem, bool) {
	if h.d.Config == nil {
		return AttentionItem{}, false
	}
	fn := HomeDisks
	if fn == nil {
		fn = storage.Disks
	}
	disks := fn(h.d.Config, storage.ReadThresholds(ctx, h.d.Store))
	var worst *storage.Disk
	affected := 0
	for i := range disks {
		d := &disks[i]
		if d.State != storage.StateLow && d.State != storage.StateFull {
			continue
		}
		affected++
		if worst == nil ||
			(d.State == storage.StateFull && worst.State != storage.StateFull) ||
			(d.State == worst.State && d.FreePercent < worst.FreePercent) {
			worst = d
		}
	}
	if worst == nil {
		return AttentionItem{}, false
	}
	kind, sev := AttentionDiskLow, SeverityWarning
	if worst.State == storage.StateFull {
		kind, sev = AttentionDiskFull, SeverityCritical
	}
	return AttentionItem{
		Kind: kind, Severity: sev, Count: affected,
		Href: "/admin/settings/backup/system",
		Details: map[string]string{
			"free_percent": strconv.Itoa(worst.FreePercent),
			"path":         worst.Path,
		},
	}, true
}

func (h *homeHandlers) certificateAttention(now time.Time) (AttentionItem, bool) {
	if h.d.Certs == nil {
		return AttentionItem{}, false
	}
	st := h.d.Certs.Status()
	if st.Active == nil || st.Active.NotAfter.IsZero() {
		return AttentionItem{}, false
	}
	if now.After(st.Active.NotAfter) {
		return AttentionItem{
			Kind: AttentionCertificateExpired, Severity: SeverityCritical, Count: 1,
			Href:    "/admin/settings/network/certificates",
			Details: map[string]string{"host": st.PublicHost},
		}, true
	}
	if st.WarnDays > 0 && st.Active.NotAfter.Sub(now) <= time.Duration(st.WarnDays)*24*time.Hour {
		days := int(st.Active.NotAfter.Sub(now).Hours() / 24)
		if days < 0 {
			days = 0
		}
		return AttentionItem{
			Kind: AttentionCertificateExpiring, Severity: SeverityWarning, Count: 1,
			Href: "/admin/settings/network/certificates",
			Details: map[string]string{
				"days": strconv.Itoa(days),
				"host": st.PublicHost,
			},
		}, true
	}
	return AttentionItem{}, false
}

func (h *homeHandlers) mailAttention(ctx context.Context, now time.Time) (AttentionItem, bool, error) {
	if h.d.Mail == nil {
		return AttentionItem{}, false, nil
	}
	var lastSent httpx.Time
	if err := h.d.Store.QueryRow(ctx, `SELECT MAX(sent_at) FROM mail_queue WHERE status = 'sent'`).Scan(&lastSent); err != nil {
		return AttentionItem{}, false, err
	}
	since := now.Add(-7 * 24 * time.Hour)
	if !lastSent.IsZero() && lastSent.After(since) {
		since = lastSent.Time
	}
	rows, err := h.d.Store.Query(ctx, `SELECT status FROM mail_queue
		WHERE updated_at > ? AND (status = 'failed' OR (status = 'pending' AND attempts > 0 AND last_error <> ''))`,
		store.TimeValue(since))
	if err != nil {
		return AttentionItem{}, false, err
	}
	defer rows.Close()
	failed, retrying := 0, 0
	for rows.Next() {
		var status string
		if err := rows.Scan(&status); err != nil {
			return AttentionItem{}, false, err
		}
		if status == "failed" {
			failed++
		} else {
			retrying++
		}
	}
	if err := rows.Err(); err != nil {
		return AttentionItem{}, false, err
	}
	total := failed + retrying
	if total == 0 {
		return AttentionItem{}, false, nil
	}
	sev := SeverityWarning
	if failed > 0 {
		sev = SeverityCritical
	}
	return AttentionItem{
		Kind: AttentionMailFailing, Severity: sev, Count: total,
		Href: "/admin/settings/mail",
		Details: map[string]string{
			"failed":   strconv.Itoa(failed),
			"retrying": strconv.Itoa(retrying),
		},
	}, true, nil
}

func (h *homeHandlers) backupAttention(ctx context.Context, now time.Time) (AttentionItem, bool, error) {
	var running, last *backup.Operation
	if h.backups != nil {
		running, last, _ = h.backups.Status()
	}
	if last == nil {
		if raw, ok, err := h.d.Store.GetConfig(ctx, "backup.last_operation"); err != nil {
			return AttentionItem{}, false, err
		} else if ok {
			var op backup.Operation
			if json.Unmarshal([]byte(raw), &op) == nil {
				last = &op
			}
		}
	}
	if last != nil && last.Kind == "backup" {
		uploadTarget := ""
		uploadFailed := false
		for _, u := range last.Uploads {
			if !u.OK {
				uploadFailed = true
				if uploadTarget == "" {
					uploadTarget = u.TargetName
				}
			}
		}
		if last.State == "failed" || uploadFailed {
			details := map[string]string{}
			if last.ErrorCode != "" {
				details["error_code"] = last.ErrorCode
			}
			if uploadTarget != "" {
				details["target"] = uploadTarget
			}
			return AttentionItem{
				Kind: AttentionBackupFailed, Severity: SeverityCritical, Count: 1,
				Href: "/admin/settings/backup", Details: details,
			}, true, nil
		}
	}

	// Check whether an enabled schedule is overdue.
	var schRaw string
	var schUpdated httpx.Time
	err := h.d.Store.QueryRow(ctx, `SELECT value, updated_at FROM server_config WHERE key = 'backup.schedule'`).Scan(&schRaw, &schUpdated)
	if errors.Is(err, sql.ErrNoRows) {
		return AttentionItem{}, false, nil
	}
	if err != nil {
		return AttentionItem{}, false, err
	}
	var sch backup.Schedule
	if json.Unmarshal([]byte(schRaw), &sch) != nil || !sch.Enabled {
		return AttentionItem{}, false, nil
	}
	if running != nil && running.Kind == "backup" {
		return AttentionItem{}, false, nil
	}
	var latestOK time.Time
	if last != nil && last.Kind == "backup" && last.State == "succeeded" && !last.FinishedAt.IsZero() {
		latestOK = last.FinishedAt
	}
	if h.d.Config != nil && h.d.Config.BackupDir != "" {
		if list, err := backup.List(h.d.Config.BackupDir); err == nil && len(list) > 0 {
			if list[0].Manifest.CreatedAt.After(latestOK) {
				latestOK = list[0].Manifest.CreatedAt
			}
		}
	}
	threshold := backupOverdueAfter(sch.Frequency)
	overdue := false
	if !latestOK.IsZero() {
		overdue = now.Sub(latestOK) > threshold
	} else if !schUpdated.IsZero() {
		overdue = now.Sub(schUpdated.Time) > threshold
	}
	if !overdue {
		return AttentionItem{}, false, nil
	}
	return AttentionItem{
		Kind: AttentionBackupOverdue, Severity: SeverityWarning, Count: 1,
		Href:    "/admin/settings/backup",
		Details: map[string]string{"frequency": sch.Frequency},
	}, true, nil
}

func backupOverdueAfter(frequency string) time.Duration {
	switch frequency {
	case backup.Hourly:
		return 2 * time.Hour
	case backup.Weekly:
		return 8 * 24 * time.Hour
	default:
		return 26 * time.Hour
	}
}

func (h *homeHandlers) peopleReachability(ctx context.Context, scope access.Scope, href string) (PeopleFigure, *AttentionItem, error) {
	cond, args := scope.SQL("e.department_id")
	rows, err := h.d.Store.Query(ctx, `SELECT e.id, e.number, e.name, COALESCE(a.first_name, ''), COALESCE(a.last_name, ''), COALESCE(a.username, '')
		FROM extensions e
		JOIN accounts a ON a.id = e.account_id
		WHERE e.enabled = 1 AND a.status = 'active' AND `+cond+`
		ORDER BY length(e.number), e.number`, args...)
	if err != nil {
		return PeopleFigure{}, nil, err
	}
	type person struct {
		id    int64
		label string
	}
	var people []person
	for rows.Next() {
		var id int64
		var number, extName, first, last, username string
		if err := rows.Scan(&id, &number, &extName, &first, &last, &username); err != nil {
			rows.Close()
			return PeopleFigure{}, nil, err
		}
		name := access.DisplayName(first, last, username)
		if name == "" {
			name = extName
		}
		label := name
		if number != "" {
			label = fmt.Sprintf("%s (%s)", name, number)
		}
		people = append(people, person{id: id, label: label})
	}
	rows.Close()
	if err := rows.Err(); err != nil {
		return PeopleFigure{}, nil, err
	}

	devCond, devArgs := scope.SQL("e.department_id")
	devRows, err := h.d.Store.Query(ctx, `SELECT d.id, d.extension_id
		FROM devices d
		JOIN extensions e ON e.id = d.extension_id
		JOIN accounts a ON a.id = e.account_id
		WHERE d.enabled = 1 AND e.enabled = 1 AND a.status = 'active' AND `+devCond+`
		ORDER BY d.id`, devArgs...)
	if err != nil {
		return PeopleFigure{}, nil, err
	}
	devsByExt := map[int64][]int64{}
	for devRows.Next() {
		var devID, extID int64
		if err := devRows.Scan(&devID, &extID); err != nil {
			devRows.Close()
			return PeopleFigure{}, nil, err
		}
		devsByExt[extID] = append(devsByExt[extID], devID)
	}
	devRows.Close()
	if err := devRows.Err(); err != nil {
		return PeopleFigure{}, nil, err
	}

	registered := h.d.PBX.RegisteredEndpoints()
	reachable := 0
	var offlineNames, noDeviceNames []string
	for _, p := range people {
		devs := devsByExt[p.id]
		if len(devs) == 0 {
			noDeviceNames = append(noDeviceNames, p.label)
			continue
		}
		isUp := false
		for _, devID := range devs {
			if registered[engine.EndpointPrefix+idText(devID)] {
				isUp = true
				break
			}
		}
		if isUp {
			reachable++
		} else {
			offlineNames = append(offlineNames, p.label)
		}
	}

	fig := PeopleFigure{Reachable: reachable, Count: len(people), Href: href}
	unreachable := len(offlineNames) + len(noDeviceNames)
	if unreachable == 0 {
		return fig, nil, nil
	}
	details := map[string]string{
		"offline":   strconv.Itoa(len(offlineNames)),
		"no_device": strconv.Itoa(len(noDeviceNames)),
	}
	if len(offlineNames) > 0 {
		details["offline_names"] = joinTop(offlineNames, 2)
	}
	if len(noDeviceNames) > 0 {
		details["no_device_names"] = joinTop(noDeviceNames, 2)
	}
	item := &AttentionItem{
		Kind: AttentionPeopleUnreachable, Severity: SeverityWarning, Count: unreachable,
		Href: href, Details: details,
	}
	return fig, item, nil
}

func (h *homeHandlers) voicemailAttention(ctx context.Context, scope access.Scope) (AttentionItem, bool, error) {
	set, err := voicemail.LoadSettings(ctx, h.d.Store)
	if err != nil {
		return AttentionItem{}, false, err
	}
	boxes, _, err := voicemail.ListBoxes(ctx, h.d.Store, scope, voicemail.BoxFilter{}, MaxDevices, 0)
	if err != nil {
		return AttentionItem{}, false, err
	}
	warnPct := set.WarnPercent
	if warnPct <= 0 {
		warnPct = 80
	}
	var fullNames, nearNames []string
	for _, b := range boxes {
		if !b.Enabled {
			continue
		}
		limit := b.MaxMessages
		if limit <= 0 {
			limit = set.MaxMessages
		}
		if limit <= 0 {
			continue
		}
		label := strings.TrimSpace(b.Name)
		if label == "" {
			label = b.Number
		} else if b.Number != "" {
			label = fmt.Sprintf("%s (%s)", label, b.Number)
		}
		if b.TotalMessages >= limit {
			fullNames = append(fullNames, label)
		} else if b.TotalMessages*100 >= limit*warnPct {
			nearNames = append(nearNames, label)
		}
	}

	quotaState := ""
	if scope.All && set.QuotaBytes > 0 {
		var used int64
		if err := h.d.Store.QueryRow(ctx, `SELECT COALESCE(SUM(size_bytes), 0) FROM voicemail_messages`).Scan(&used); err != nil {
			return AttentionItem{}, false, err
		}
		if used >= set.QuotaBytes {
			quotaState = "full"
		} else if used*100 >= set.QuotaBytes*int64(warnPct) {
			quotaState = "nearly_full"
		}
	}

	total := len(fullNames) + len(nearNames)
	if total == 0 && quotaState == "" {
		return AttentionItem{}, false, nil
	}
	sev := SeverityWarning
	if len(fullNames) > 0 || quotaState == "full" {
		sev = SeverityCritical
	}
	count := total
	if count == 0 {
		count = 1
	}
	allNames := append(append([]string{}, fullNames...), nearNames...)
	details := map[string]string{
		"full":        strconv.Itoa(len(fullNames)),
		"nearly_full": strconv.Itoa(len(nearNames)),
	}
	if len(allNames) > 0 {
		details["names"] = joinTop(allNames, 3)
	}
	if quotaState != "" {
		details["quota"] = quotaState
	}
	return AttentionItem{
		Kind: AttentionVoicemailFull, Severity: sev, Count: count,
		Href: "/admin/incoming-calls/voicemail", Details: details,
	}, true, nil
}

func (h *homeHandlers) activeAccountCount(ctx context.Context, scope access.Scope) (int, error) {
	if scope.All {
		var n int
		err := h.d.Store.QueryRow(ctx, `SELECT COUNT(*) FROM accounts WHERE status = 'active'`).Scan(&n)
		return n, err
	}
	cond, args := scope.SQL("m.department_id")
	var n int
	err := h.d.Store.QueryRow(ctx, `SELECT COUNT(DISTINCT a.id) FROM accounts a
		JOIN memberships m ON m.account_id = a.id
		WHERE a.status = 'active' AND `+cond, args...).Scan(&n)
	return n, err
}

func firstRoutingHref(g *access.Grants) (string, bool) {
	for _, c := range []struct {
		perm string
		href string
	}{
		{"number.view", "/admin/incoming-calls"},
		{"officehours.view", "/admin/incoming-calls/office-hours"},
		{"ivr.view", "/admin/incoming-calls/menus"},
		{"ringgroup.view", "/admin/incoming-calls/ring-groups"},
		{"queue.view", "/admin/incoming-calls/queues"},
		{"callflow.view", "/admin/incoming-calls/call-flows"},
	} {
		if !g.Scope(c.perm).None() {
			return c.href, true
		}
	}
	return "", false
}

func (h *homeHandlers) hasIncomingRouting(ctx context.Context, g *access.Grants) (bool, error) {
	if s := g.Scope("number.view"); !s.None() {
		cond, args := s.SQL("department_id")
		var n int
		if err := h.d.Store.QueryRow(ctx, `SELECT COUNT(*) FROM dids WHERE (destination_kind <> '' OR schedule_id <> '') AND `+cond, args...).Scan(&n); err != nil {
			return false, err
		}
		if n > 0 {
			return true, nil
		}
	}
	for _, q := range []struct {
		perm  string
		table string
	}{
		{"officehours.view", "schedules"},
		{"ringgroup.view", "ring_groups"},
		{"queue.view", "queues"},
		{"ivr.view", "ivr_menus"},
		{"callflow.view", "call_flows"},
	} {
		s := g.Scope(q.perm)
		if s.None() {
			continue
		}
		cond, args := s.SQL("department_id")
		var n int
		if err := h.d.Store.QueryRow(ctx, `SELECT COUNT(*) FROM `+q.table+` WHERE `+cond, args...).Scan(&n); err != nil {
			return false, err
		}
		if n > 0 {
			return true, nil
		}
	}
	return false, nil
}

func (h *homeHandlers) recentActivity(ctx context.Context, scope access.Scope) ([]ActivityItem, error) {
	f := auditlog.Filter{}
	if !scope.All {
		f.ScopeSQL, f.ScopeArgs = scope.SQL("department_id")
	}
	rows, _, err := auditlog.List(ctx, h.d.Store, f, 60, 0)
	if err != nil {
		return nil, err
	}
	// Resolve actor display names only for actors already visible in scope.
	actorIDs := map[int64]bool{}
	var filtered []auditlog.Row
	for _, r := range rows {
		if isSessionNoise(r.Action) {
			continue
		}
		filtered = append(filtered, r)
		if r.ActorID != nil {
			if id, err := strconv.ParseInt(*r.ActorID, 10, 64); err == nil && id > 0 {
				actorIDs[id] = true
			}
		}
		if len(filtered) >= 5 {
			break
		}
	}
	displayNames := map[string]string{}
	if len(actorIDs) > 0 {
		args := make([]any, 0, len(actorIDs))
		for id := range actorIDs {
			args = append(args, id)
		}
		ph := strings.TrimSuffix(strings.Repeat("?,", len(args)), ",")
		aRows, err := h.d.Store.Query(ctx, `SELECT id, first_name, last_name, username FROM accounts WHERE id IN (`+ph+`)`, args...)
		if err != nil {
			return nil, err
		}
		for aRows.Next() {
			var id int64
			var first, last, username string
			if err := aRows.Scan(&id, &first, &last, &username); err != nil {
				aRows.Close()
				return nil, err
			}
			displayNames[idText(id)] = access.DisplayName(first, last, username)
		}
		aRows.Close()
		if err := aRows.Err(); err != nil {
			return nil, err
		}
	}

	out := make([]ActivityItem, 0, len(filtered))
	for _, r := range filtered {
		actor := r.ActorName
		if r.ActorID != nil {
			if dn := displayNames[*r.ActorID]; dn != "" {
				actor = dn
			}
		}
		out = append(out, ActivityItem{
			ID:         r.ID,
			At:         r.At,
			ActorName:  actor,
			Action:     r.Action,
			TargetType: r.TargetType,
			TargetID:   r.TargetID,
			Summary:    activitySummary(r.Details),
		})
	}
	return out, nil
}

func isSessionNoise(action string) bool {
	if strings.HasPrefix(action, "devseed.") {
		return true
	}
	switch action {
	case "auth.signed_in", "auth.signed_out", "auth.stepped_up":
		return true
	}
	return false
}

func activitySummary(details map[string]any) string {
	for _, key := range []string{"name", "number", "username", "target", "host", "to", "from", "error"} {
		if v, ok := details[key]; ok {
			if s := strings.TrimSpace(fmt.Sprint(v)); s != "" && s != "<nil>" && s != "[redacted]" {
				return s
			}
		}
	}
	return ""
}
