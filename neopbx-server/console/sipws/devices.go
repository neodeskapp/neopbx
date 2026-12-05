package sipws

import (
	"context"
	"crypto/rand"
	"encoding/hex"
	"errors"
	"sync"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/astconf"
)

// CredentialTTL is how long a web device's credentials work after they
// were issued. The web caller asks for new ones before they run out.
const CredentialTTL = 12 * time.Hour

// ReuseAbove is how much time a credential must have left to be handed out
// again instead of a new one. A new password means a PJSIP reload, so a
// page that loads often does not cause one each time.
const ReuseAbove = CredentialTTL / 2

// The errors of Devices. A route answers each with its own code.
var (
	// ErrNoExtension: the account has no extension, so it has no web
	// device and cannot call.
	ErrNoExtension = errors.New("sipws: the account has no extension")
	// ErrNotYours: the device does not exist, is not a web device, or
	// belongs to another account. One error for all three, so ids
	// cannot be probed.
	ErrNotYours = errors.New("sipws: no such web device for this account")
	// ErrDisabled: the device or its extension is switched off.
	ErrDisabled = errors.New("sipws: the web device is disabled")
	// ErrExpired: the device's credentials ran out; the web caller asks
	// for new ones.
	ErrExpired = errors.New("sipws: the web device's credentials have expired")
)

// Credential is what the web caller registers with: its device, the SIP
// user and password, and when the password stops working.
type Credential struct {
	DeviceID    string
	Username    string
	Password    string
	Extension   string
	DisplayName string
	ExpiresAt   time.Time
	// Issued is true when this call made a new password (a change of
	// state: the route writes an audit entry), false when it handed out
	// the current one again.
	Issued bool
}

// Device is an account's web device as the socket checks it.
type Device struct {
	ID        string
	AccountID int64
	// Username is the device's SIP user, "dev-<ID>". Every request the
	// browser sends through the socket must name it.
	Username  string
	ExpiresAt time.Time
}

// Devices is where the web caller's devices and their credentials live.
// The phase 1 store implements it over its devices table (kind "web",
// credential_expires_at); until then MemoryDevices does.
//
// What an implementation must do:
//
//   - Issue finds the account's extension and its web device, and makes
//     the device ("Web caller", transport ws) when there is none. When the
//     current password has more than ReuseAbove left it returns it with
//     Issued false. Otherwise it stores a new random password (sealed)
//     with credential_expires_at = now + CredentialTTL, in one
//     transaction, and returns it with Issued true.
//   - Issue returns only once Asterisk has the new password: it applies
//     the configuration (pbx.Service) and waits for the reload, so the
//     browser's REGISTER right after the answer works.
//   - Device answers for the socket: the device must be a web device of
//     the account's own extension (ErrNotYours otherwise), switched on
//     with its extension (ErrDisabled), with credentials that have not
//     run out (ErrExpired).
//   - Expired credentials stop working in Asterisk: a job gives each web
//     device whose credential_expires_at has passed a new random password
//     nobody receives, and applies the configuration.
type Devices interface {
	Issue(ctx context.Context, accountID int64) (Credential, error)
	Device(ctx context.Context, accountID int64, deviceID string) (Device, error)
}

// MemoryDevices is Devices in memory: the server's until the phase 1
// store exists (nobody has an extension there), and the browser call
// tests'. Passwords are fixed by Add, because the tests write them into
// Asterisk's configuration themselves.
type MemoryDevices struct {
	mu       sync.Mutex
	now      func() time.Time
	accounts map[int64]*memoryDevice
}

type memoryDevice struct {
	cred     Credential
	disabled bool
	issued   bool
}

// NewMemoryDevices returns MemoryDevices without devices. now is the
// clock, nil for time.Now.
func NewMemoryDevices(now func() time.Time) *MemoryDevices {
	if now == nil {
		now = time.Now
	}
	return &MemoryDevices{now: now, accounts: map[int64]*memoryDevice{}}
}

// Add gives an account a web device with a fixed password. An empty
// password gets a random one.
func (m *MemoryDevices) Add(accountID int64, deviceID, extension, displayName, password string) {
	if password == "" {
		var b [16]byte
		_, _ = rand.Read(b[:])
		password = hex.EncodeToString(b[:])
	}
	m.mu.Lock()
	defer m.mu.Unlock()
	m.accounts[accountID] = &memoryDevice{cred: Credential{
		DeviceID: deviceID, Username: astconf.DeviceEndpoint(deviceID), Password: password,
		Extension: extension, DisplayName: displayName,
	}}
}

// SetDisabled switches an account's web device off or on.
func (m *MemoryDevices) SetDisabled(accountID int64, disabled bool) {
	m.mu.Lock()
	defer m.mu.Unlock()
	if d := m.accounts[accountID]; d != nil {
		d.disabled = disabled
	}
}

// Expire lets an account's credentials run out now.
func (m *MemoryDevices) Expire(accountID int64) {
	m.mu.Lock()
	defer m.mu.Unlock()
	if d := m.accounts[accountID]; d != nil {
		d.cred.ExpiresAt = m.now()
	}
}

// Issue implements Devices. The password stays the one Add set; the
// expiry starts again when less than ReuseAbove is left.
func (m *MemoryDevices) Issue(_ context.Context, accountID int64) (Credential, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	d := m.accounts[accountID]
	if d == nil {
		return Credential{}, ErrNoExtension
	}
	if d.disabled {
		return Credential{}, ErrDisabled
	}
	now := m.now()
	c := d.cred
	if d.issued && c.ExpiresAt.Sub(now) > ReuseAbove {
		c.Issued = false
		return c, nil
	}
	d.issued = true
	d.cred.ExpiresAt = now.Add(CredentialTTL)
	c = d.cred
	c.Issued = true
	return c, nil
}

// Device implements Devices.
func (m *MemoryDevices) Device(_ context.Context, accountID int64, deviceID string) (Device, error) {
	m.mu.Lock()
	defer m.mu.Unlock()
	d := m.accounts[accountID]
	if d == nil || d.cred.DeviceID != deviceID || deviceID == "" {
		return Device{}, ErrNotYours
	}
	if d.disabled {
		return Device{}, ErrDisabled
	}
	if !d.issued || !m.now().Before(d.cred.ExpiresAt) {
		return Device{}, ErrExpired
	}
	return Device{ID: deviceID, AccountID: accountID, Username: d.cred.Username, ExpiresAt: d.cred.ExpiresAt}, nil
}
