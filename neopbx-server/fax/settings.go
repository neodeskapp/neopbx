package fax

import (
	"context"
	"encoding/json"
	"strings"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/fax/document"
)

// SettingsKey is the row of server_config that holds the fax settings as
// JSON.
const SettingsKey = "fax.settings"

// Settings are the fax settings of the server.
type Settings struct {
	// ECM turns on error correction for faxes in and out.
	ECM bool `json:"ecm"`
	// MinRateBPS and MaxRateBPS bound the speed: 2400 to 14400.
	MinRateBPS int `json:"min_rate_bps"`
	MaxRateBPS int `json:"max_rate_bps"`
	// T38 lets faxes use T.38 where the trunk and the other end offer it;
	// off sends every fax as audio (G.711).
	T38 bool `json:"t38"`
	// AdapterT38 turns on T.38 on the endpoints of analogue adapters, so a
	// fax machine behind one relays its faxes.
	AdapterT38 bool `json:"adapter_t38"`
	// Resolution of the pages sent: "fine" (196 rows per inch) or
	// "normal" (98).
	Resolution string `json:"resolution"`
	// RetentionDays deletes faxes older than this; 0 keeps them.
	RetentionDays int `json:"retention_days"`
	// MaxUploadBytes and MaxPages bound an upload to send.
	MaxUploadBytes int `json:"max_upload_bytes"`
	MaxPages       int `json:"max_pages"`
	// Attempts is how often a fax out is tried; RetryMinutes the pause
	// between tries.
	Attempts     int `json:"attempts"`
	RetryMinutes int `json:"retry_minutes"`
	// DetectSeconds is how long fax detection listens on a voice number.
	DetectSeconds int `json:"detect_seconds"`
	// MaxFaxesPer10Minutes is how many faxes a person sends from the
	// console or the API in SendWindow; more are refused with
	// ErrRateLimited (#490). Mail to fax has its own limit.
	MaxFaxesPer10Minutes int `json:"max_faxes_per_10_minutes"`
	// CoverTemplate is the text of the cover page, with the placeholders
	// of CoverFields; empty uses the built-in one in the sender's
	// language.
	CoverTemplate string `json:"cover_template"`
	// DetectNewNumbers says which newly entered numbers listen for fax
	// machines from the start: DetectAll, DetectDirect or DetectOff.
	// Numbers entered before are never changed by it.
	DetectNewNumbers string `json:"detect_new_numbers"`
}

// The values of DetectNewNumbers: every new number, only a number that
// leads straight to a person, none.
const (
	DetectAll    = "all"
	DetectDirect = "direct"
	DetectOff    = "off"
)

// DefaultDetectNewNumbers is what a new server does with newly entered
// numbers (decision P104). A server updated from before keeps "off"
// (migration 0063).
const DefaultDetectNewNumbers = DetectAll

// DefaultSettings are the settings of a new server.
func DefaultSettings() Settings {
	return Settings{
		ECM: true, MinRateBPS: 2400, MaxRateBPS: 14400, T38: true, AdapterT38: true, Resolution: "fine",
		RetentionDays: 365, MaxUploadBytes: 20_000_000, MaxPages: 50, Attempts: 3, RetryMinutes: 5, DetectSeconds: 5, MaxFaxesPer10Minutes: 30,
		DetectNewNumbers: DefaultDetectNewNumbers,
	}
}

// The bounds of the settings.
const (
	maxUploadBytesLimit = 50_000_000
	maxPagesLimit       = 200
	maxCoverTemplate    = 2000
)

var rates = map[int]bool{2400: true, 4800: true, 7200: true, 9600: true, 12000: true, 14400: true}

// Check refuses settings out of range with ErrSettingsInvalid.
func (s Settings) Check() error {
	switch {
	case !rates[s.MinRateBPS], !rates[s.MaxRateBPS], s.MinRateBPS > s.MaxRateBPS,
		s.Resolution != "fine" && s.Resolution != "normal",
		s.RetentionDays < 0, s.RetentionDays > 3650,
		s.MaxUploadBytes < 1_000_000, s.MaxUploadBytes > maxUploadBytesLimit,
		s.MaxPages < 1, s.MaxPages > maxPagesLimit,
		s.Attempts < 1, s.Attempts > 10,
		s.RetryMinutes < 1, s.RetryMinutes > 1440,
		s.DetectSeconds < 2, s.DetectSeconds > 15,
		s.MaxFaxesPer10Minutes < 1, s.MaxFaxesPer10Minutes > 1000,
		len(s.CoverTemplate) > maxCoverTemplate,
		s.DetectNewNumbers != DetectAll && s.DetectNewNumbers != DetectDirect && s.DetectNewNumbers != DetectOff:
		return ErrSettingsInvalid
	}
	if strings.ContainsRune(s.CoverTemplate, 0) {
		return ErrSettingsInvalid
	}
	return nil
}

// YRes is the vertical resolution of pages sent.
func (s Settings) YRes() float64 {
	if s.Resolution == "normal" {
		return document.NormalYRes
	}
	return document.FineYRes
}

// LoadSettings reads the settings; a server without saved ones has the
// defaults, and a saved value that does not read falls back field by
// field to them.
func LoadSettings(ctx context.Context, q store.Querier) (Settings, error) {
	s := DefaultSettings()
	var raw string
	err := q.QueryRow(ctx, `SELECT value FROM server_config WHERE key = ?`, SettingsKey).Scan(&raw)
	if isNoRows(err) {
		return s, nil
	}
	if err != nil {
		return s, err
	}
	// Settings saved by a server from before detect_new_numbers (also an
	// old server still running while the update migrates) leave new
	// numbers off: only a new server lets them listen (decision P104).
	s.DetectNewNumbers = DetectOff
	saved := s
	if json.Unmarshal([]byte(raw), &saved) == nil && saved.Check() == nil {
		return saved, nil
	}
	return s, nil
}

// SaveSettings stores checked settings on q.
func SaveSettings(ctx context.Context, q store.Querier, s Settings, now time.Time) error {
	if err := s.Check(); err != nil {
		return err
	}
	raw, err := json.Marshal(s)
	if err != nil {
		return err
	}
	_, err = q.Exec(ctx, `INSERT INTO server_config (key, value, updated_at) VALUES (?, ?, ?)
		ON CONFLICT (key) DO UPDATE SET value = excluded.value, updated_at = excluded.updated_at`,
		SettingsKey, string(raw), store.TimeValue(now))
	return err
}
