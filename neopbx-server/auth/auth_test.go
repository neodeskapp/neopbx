package auth

import (
	"slices"
	"strings"
	"testing"
	"time"
)

func TestPasswordHashAndCheck(t *testing.T) {
	h, err := HashPasswordFrom(strings.NewReader(strings.Repeat("s", 16)), 1000, "correct horse")
	if err != nil {
		t.Fatal(err)
	}
	if !strings.HasPrefix(h, "pbkdf2-sha256$1000$") {
		t.Fatalf("hash %q", h)
	}
	if !VerifyPassword(h, "correct horse") {
		t.Error("the right password does not fit")
	}
	if VerifyPassword(h, "correct horsf") || VerifyPassword(h, "") {
		t.Error("a wrong password fits")
	}
	if !NeedsRehash(h) {
		t.Error("a hash below the cost is not reported")
	}
}

func TestNewHashesUseTheFullCost(t *testing.T) {
	h, err := HashPassword("long enough")
	if err != nil {
		t.Fatal(err)
	}
	if !strings.HasPrefix(h, "pbkdf2-sha256$600000$") || NeedsRehash(h) {
		t.Errorf("hash %q", h)
	}
}

func TestOtherHashFormsNeverFit(t *testing.T) {
	for _, stored := range []string{
		"",
		"$2a$10$abcdefghijklmnopqrstuuJ3nC2hOXSsY0D8fYGfGbm4.Xr6R5K2e",
		"plain text",
		"pbkdf2-sha256$0$00$00",
		"pbkdf2-sha256$99999999$00$00",
		"pbkdf2-sha256$1000$zz$00",
	} {
		if VerifyPassword(stored, "plain text") {
			t.Errorf("%q fits", stored)
		}
	}
}

func TestPasswordRule(t *testing.T) {
	cases := map[string]error{
		"1234567":                     ErrPasswordTooShort,
		"12345678":                    nil,
		strings.Repeat("x", 128):      nil,
		strings.Repeat("x", 129):      ErrPasswordTooLong,
		"😀😀😀😀":                        nil, // 8 UTF-16 units
		"😀😀😀":                         ErrPasswordTooShort,
		strings.Repeat("😀", 64):       nil,
		strings.Repeat("😀", 64) + "x": ErrPasswordTooLong,
	}
	for pw, want := range cases {
		if got := CheckNewPassword(pw); got != want {
			t.Errorf("%q: %v, want %v", pw, got, want)
		}
	}
}

func TestTOTPMatchesRFC6238(t *testing.T) {
	// RFC 6238 appendix B, SHA-1 key "12345678901234567890"
	secret := b32.EncodeToString([]byte("12345678901234567890"))
	for at, want := range map[int64]string{59: "287082", 1111111109: "081804", 1234567890: "005924", 2000000000: "279037"} {
		got, err := TOTPCode(secret, time.Unix(at, 0))
		if err != nil || got != want {
			t.Errorf("%d: %s %v, want %s", at, got, err, want)
		}
	}
}

func TestTOTPCheckWindowAndReplay(t *testing.T) {
	secret, _ := NewTOTPSecret()
	now := time.Unix(1_800_000_000, 0)
	code, _ := TOTPCode(secret, now)
	step, ok := CheckTOTP(secret, code, now, 0)
	if !ok || step != now.Unix()/30 {
		t.Fatalf("the current code: %d %v", step, ok)
	}
	if _, ok := CheckTOTP(secret, code, now, step); ok {
		t.Error("a used code fits again")
	}
	prev, _ := TOTPCode(secret, now.Add(-30*time.Second))
	if _, ok := CheckTOTP(secret, prev, now, 0); !ok {
		t.Error("the code of the step before does not fit")
	}
	old, _ := TOTPCode(secret, now.Add(-90*time.Second))
	if _, ok := CheckTOTP(secret, old, now, 0); ok {
		t.Error("a code three steps old fits")
	}
	if _, ok := CheckTOTP(secret, "12345", now, 0); ok {
		t.Error("a short code fits")
	}
}

func TestSealerOpensOnlyItsOwn(t *testing.T) {
	a, _ := NewSealer("server-secret-number-one")
	b, _ := NewSealer("server-secret-number-two")
	sealed, err := a.Seal("JBSWY3DPEHPK3PXP")
	if err != nil {
		t.Fatal(err)
	}
	if strings.Contains(sealed, "JBSWY3DPEHPK3PXP") {
		t.Fatal("the sealed value holds the secret")
	}
	if got, err := a.Open(sealed); err != nil || got != "JBSWY3DPEHPK3PXP" {
		t.Errorf("open: %q %v", got, err)
	}
	if _, err := b.Open(sealed); err != ErrUnseal {
		t.Errorf("another server's secret opened it: %v", err)
	}
}

func TestRecoveryCodesWorkOnce(t *testing.T) {
	codes, err := NewRecoveryCodes()
	if err != nil || len(codes) != 8 {
		t.Fatalf("%v %v", codes, err)
	}
	stored, err := HashRecoveryCodes(codes)
	if err != nil {
		t.Fatal(err)
	}
	for _, c := range codes {
		if strings.Contains(stored, c) || strings.Contains(stored, strings.ReplaceAll(c, "-", "")) {
			t.Fatal("the stored list holds a code")
		}
	}
	left, ok, err := UseRecoveryCode(stored, strings.ToLower(strings.ReplaceAll(codes[3], "-", " ")))
	if err != nil || !ok || CountRecoveryCodes(left) != 7 {
		t.Fatalf("use: %v %v %d", ok, err, CountRecoveryCodes(left))
	}
	if _, ok, _ := UseRecoveryCode(left, codes[3]); ok {
		t.Error("a used code works again")
	}
	if _, ok, _ := UseRecoveryCode(left, "AAAAA-AAAAA"); ok {
		t.Error("a made-up code works")
	}
	if _, _, err := UseRecoveryCode("[1]", codes[0]); err != ErrRecoveryStore {
		t.Errorf("a damaged list: %v", err)
	}
}

func TestEveryRoleStaysInsideItsCeiling(t *testing.T) {
	for _, r := range Roles {
		for _, p := range r.Defaults {
			if _, ok := Lookup(p); !ok {
				t.Errorf("%s: unknown permission %s", r.Key, p)
			}
			if !slices.Contains(r.Ceiling, p) {
				t.Errorf("%s: default %s is above the ceiling", r.Key, p)
			}
		}
		if !r.System {
			for _, p := range r.Ceiling {
				if perm, _ := Lookup(p); perm.System {
					t.Errorf("department role %s may hold the system permission %s", r.Key, p)
				}
			}
		}
	}
}

func TestSystemAdminLacksRecordingsByDefault(t *testing.T) {
	sa, _ := BuiltIn(RoleSystemAdmin)
	for _, p := range []string{"recording.view", "report.view", "call.listen"} {
		if slices.Contains(sa.Defaults, p) {
			t.Errorf("system admin has %s by default", p)
		}
	}
	owner, _ := BuiltIn(RoleOwner)
	if len(owner.Defaults) != len(Permissions) {
		t.Error("owner lacks a permission")
	}
}

// A backup with keys holds the server secret and a restore replaces every
// account: only the owner downloads, uploads and restores by default, and
// the owner may still give it to a system admin (#263).
func TestOnlyTheOwnerRestoresBackupsByDefault(t *testing.T) {
	for _, r := range Roles {
		if r.Key != RoleOwner && slices.Contains(r.Defaults, "backup.restore") {
			t.Errorf("%s holds backup.restore by default", r.Key)
		}
	}
	sa, _ := BuiltIn(RoleSystemAdmin)
	if !slices.Contains(sa.Defaults, "backup.run") || !slices.Contains(sa.Ceiling, "backup.restore") {
		t.Errorf("system admin: backup.run %v, backup.restore in the ceiling %v",
			slices.Contains(sa.Defaults, "backup.run"), slices.Contains(sa.Ceiling, "backup.restore"))
	}
	if p, ok := Lookup("backup.restore"); !ok || !p.System {
		t.Errorf("backup.restore is %+v, %v, want a system permission", p, ok)
	}
}

func TestCustomRoleKeys(t *testing.T) {
	for key, want := range map[string]bool{"night_shift": true, "a1": true, "owner": false, "user": false, "Night": false, "x": false, "1abc": false} {
		if ValidCustomKey(key) != want {
			t.Errorf("%q: %v", key, !want)
		}
	}
	if ValidBase(RoleOwner) || !ValidBase(RoleManager) || ValidBase("nothing") {
		t.Error("base roles")
	}
}
