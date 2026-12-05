package engine

import (
	"context"
	"errors"
	"sort"
	"strings"
	"sync"
	"time"
)

// ErrUnknown is what a Directory returns for a number, user or device it
// does not know.
var ErrUnknown = errors.New("engine: unknown")

// User is a person with an extension.
type User struct {
	ID        string
	Extension string
	Name      string
	// RingTimeout is how long the user's devices ring before the call
	// gives up. Zero means the engine's default.
	RingTimeout time.Duration
}

// Device is one phone, web caller or app of a user. Each device is its own
// PJSIP endpoint named dev-<id> (decision P8).
type Device struct {
	ID     string
	UserID string
	Name   string
}

// EndpointPrefix starts the PJSIP endpoint name of every device.
const EndpointPrefix = "dev-"

// Resource returns the device's PJSIP endpoint name, such as dev-ab12.
func (d Device) Resource() string { return EndpointPrefix + d.ID }

// Endpoint returns what Asterisk dials for the device, such as
// PJSIP/dev-ab12.
func (d Device) Endpoint() string { return "PJSIP/" + d.Resource() }

// DestinationKind says what a number leads to.
type DestinationKind string

// The kinds of destination. Phase 0 knows users; queues, ring groups, IVR
// menus, voicemail and the rest are added as new kinds with their own
// application.
const (
	DestinationUser DestinationKind = "user"
)

// Destination is what a dialled number leads to.
type Destination struct {
	Kind DestinationKind
	// Number is the number as dialled.
	Number string
	// User is set for DestinationUser.
	User User
}

// Directory answers the engine's questions about numbers, users and
// devices. The engine calls it from its loop, so answers must be quick.
type Directory interface {
	// ResolveNumber says what a dialled number leads to, or ErrUnknown.
	ResolveNumber(ctx context.Context, number string) (Destination, error)
	// DeviceByResource returns the device behind a PJSIP endpoint name
	// such as dev-ab12, or ErrUnknown.
	DeviceByResource(ctx context.Context, resource string) (Device, error)
	// User returns a user, or ErrUnknown.
	User(ctx context.Context, id string) (User, error)
	// Devices lists a user's devices.
	Devices(ctx context.Context, userID string) ([]Device, error)
}

// MemoryDirectory is a Directory in memory, for tests and until the store
// has one. It is safe for use from several goroutines.
type MemoryDirectory struct {
	mu      sync.Mutex
	users   map[string]User
	devices map[string]Device
}

// NewMemoryDirectory returns an empty directory.
func NewMemoryDirectory() *MemoryDirectory {
	return &MemoryDirectory{users: map[string]User{}, devices: map[string]Device{}}
}

var _ Directory = (*MemoryDirectory)(nil)

// AddUser adds or replaces a user.
func (d *MemoryDirectory) AddUser(u User) {
	d.mu.Lock()
	defer d.mu.Unlock()
	d.users[u.ID] = u
}

// AddDevice adds or replaces a device.
func (d *MemoryDirectory) AddDevice(dev Device) {
	d.mu.Lock()
	defer d.mu.Unlock()
	d.devices[dev.ID] = dev
}

// ResolveNumber finds the user with that extension.
func (d *MemoryDirectory) ResolveNumber(_ context.Context, number string) (Destination, error) {
	d.mu.Lock()
	defer d.mu.Unlock()
	for _, u := range d.users {
		if u.Extension == number {
			return Destination{Kind: DestinationUser, Number: number, User: u}, nil
		}
	}
	return Destination{}, ErrUnknown
}

// DeviceByResource finds a device by its endpoint name.
func (d *MemoryDirectory) DeviceByResource(_ context.Context, resource string) (Device, error) {
	id, ok := strings.CutPrefix(resource, EndpointPrefix)
	if !ok {
		return Device{}, ErrUnknown
	}
	d.mu.Lock()
	defer d.mu.Unlock()
	dev, ok := d.devices[id]
	if !ok {
		return Device{}, ErrUnknown
	}
	return dev, nil
}

// User returns a user.
func (d *MemoryDirectory) User(_ context.Context, id string) (User, error) {
	d.mu.Lock()
	defer d.mu.Unlock()
	u, ok := d.users[id]
	if !ok {
		return User{}, ErrUnknown
	}
	return u, nil
}

// Devices lists a user's devices sorted by id.
func (d *MemoryDirectory) Devices(_ context.Context, userID string) ([]Device, error) {
	d.mu.Lock()
	defer d.mu.Unlock()
	var out []Device
	for _, dev := range d.devices {
		if dev.UserID == userID {
			out = append(out, dev)
		}
	}
	sort.Slice(out, func(i, j int) bool { return out[i].ID < out[j].ID })
	return out, nil
}
