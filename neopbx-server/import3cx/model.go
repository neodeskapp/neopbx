// Package import3cx reads 3CX exchange files into a model for migration review.
package import3cx

import (
	"fmt"
	"log/slog"
)

// Model holds values as supplied by the source. IDs and enum names belong to 3CX.
// A nil pointer means the source supplied no usable value.
type Model struct {
	System         System
	Users          []User
	Departments    []Department
	Devices        []Device
	Trunks         []Trunk
	TrunkTemplates []TrunkTemplate
	DIDs           []DID
	InboundRules   []InboundRule
	OutboundRules  []OutboundRule
	RingGroups     []RingGroup
	Queues         []Queue
	IVRs           []IVR
	BlackList      []BlockedNumber
	Phonebook      []Contact
	Parameters     []Parameter
	EmergencySites []EmergencySite
	Media          []Media
}

type System struct {
	Version, Country, CountryCode, TimeZone, Language string
	ExtensionLength                                   *int
	Hours, BreakTime                                  *Schedule
	Holidays                                          []Holiday
	Voicemail                                         *SystemVoicemail
}

type User struct {
	ID, PrimaryDepartmentID                                 *int
	Number, FirstName, LastName, DisplayName, Email, Mobile string
	OutboundCallerID, Role, Language, Status, SIPID, AuthID string
	SIPPassword, AccessPassword, DeskphonePassword          Secret `json:"-"`
	Enabled, HideInPhonebook                                *bool
	DIDs                                                    []string
	Memberships                                             []Membership
	Phones                                                  []Device
	Keys                                                    []PhoneKey
	Hours, BreakTime                                        *Schedule
	Forwarding                                              []ForwardingProfile
	ForwardingExceptions                                    []ForwardingException
	Voicemail                                               Voicemail
}

type Membership struct {
	ID, DepartmentID               *int
	Name, Number, MemberName, Type string
	Rights, DepartmentRights       *Rights
}

type Rights struct {
	Role string
	// Flags retain source permission names and distinguish absent from false.
	Flags map[string]bool
}

type Department struct {
	ID                                  *int
	Number, Name, Language, TimeZone    string
	Default, GloballyVisible            *bool
	Members                             []Membership
	Rights                              []Rights
	Hours, BreakTime                    *Schedule
	Holidays                            []Holiday
	Office, OutOfOffice, Break, Holiday *Route
}

type Device struct {
	ID                                    *int
	MAC, Vendor, Model, Name, Template    string
	Router, Language, Ringtone, QueueTone string
	AssignedUser                          string
	Assigned                              *bool
	PhoneSecret                           Secret `json:"-"`
}

// PhoneKey is a user-level key assignment. The input may leave positions empty.
type PhoneKey struct {
	ID, Type, Value  string
	Position, TypeID int
}

type Trunk struct {
	ID                                                 *int
	Number, ExternalNumber, AuthID, SeparateAuthID     string
	OutboundCallerID, SecondaryRegistrar, Direction    string
	UseSeparateAuthID, InboundEnabled, OutboundEnabled *bool
	Password                                           Secret `json:"-"`
	PasswordConcealed                                  *bool
	Provider                                           *TrunkProvider
	DIDs                                               []string
	Rules                                              []InboundRule
}

type TrunkProvider struct {
	ID, RegistrarPort, ProxyPort                         *int
	Name, Template, Type, Registrar, Proxy, Registration string
	Codecs                                               []string
}

type TrunkTemplate struct {
	ID, Name, Description, Type            string
	DefaultRegistrarPort, DefaultProxyPort *int
	Countries                              []string
	Custom                                 *bool
}

type DID struct {
	Number, Template string
	TrunkID          *int
	Rule             *InboundRule
}

type InboundRule struct {
	ID                               *int
	Name, Condition, CallType, Match string
	Trunk                            *Peer
	Hours                            *Schedule
	Office, OutOfOffice, Holiday     *Destination
	UseOutOfOffice, UseHoliday       *bool
}

type OutboundRule struct {
	ID, Priority          *int
	Name, Prefix, Lengths string
	Emergency             *bool
	DepartmentIDs         []int
	DepartmentNames       []string
	ExtensionRanges       []NumberRange
	Routes                []OutboundRoute
}

type NumberRange struct{ From, To string }

type OutboundRoute struct {
	TrunkID, StripDigits                 *int
	TrunkName, Prepend, Append, CallerID string
}

type Peer struct {
	ID                 *int
	Name, Number, Type string
}

type RingGroup struct {
	ID, RingTime                     *int
	Number, Name, Strategy, Greeting string
	Members                          []Peer
	NoAnswer                         *Destination
	OutOfOffice, Break, Holiday      *Route
}

type Queue struct {
	ID, RingTimeout, MaxWait, WrapUpTime, MaxCallers *int
	Number, Name, Strategy, Greeting, Intro, OnHold  string
	Agents                                           []QueueAgent
	Managers                                         []Peer
	NoAnswer                                         *Destination
	OutOfOffice, Break, Holiday                      *Route
}

type QueueAgent struct {
	Peer
	SkillGroup string
}

type IVR struct {
	ID, Timeout                     *int
	Number, Name, Type, Prompt      string
	InvalidKeyNumber, TimeoutNumber string
	TimeoutAction, TimeoutPeerType  string
	AllowTransfer                   *bool
	Keys                            []IVRKey
	OutOfOffice, Break, Holiday     *Route
}

type IVRKey struct {
	ID                              *int
	Input, Action, Number, PeerType string
}

type Schedule struct {
	Type           string
	IgnoreHolidays *bool
	Periods        []Period
}

type Period struct{ Day, Start, Stop string }

type Holiday struct {
	ID, Day, Month, Year, EndDay, EndMonth, EndYear *int
	Name, Group, StartTime, EndTime, Prompt         string
	Recurring                                       *bool
}

type Route struct {
	Destination   *Destination
	Prompt        string
	PromptEnabled *bool
}

type Destination struct{ Action, PeerType, Number, Name, External string }

type ForwardingProfile struct {
	ID, NoAnswerTimeout                                           *int
	Name, CustomName, Message                                     string
	RingMobile, AcceptMultipleCalls, BlockPush, DisableRingGroups *bool
	AutoQueueLogout                                               *bool
	Available                                                     *AvailableForwarding
	Away                                                          *AwayForwarding
}

type AvailableForwarding struct {
	BusyAll, NoAnswerAll, UnregisteredAll      *bool
	BusyInternal, BusyExternal                 *Destination
	NoAnswerInternal, NoAnswerExternal         *Destination
	UnregisteredInternal, UnregisteredExternal *Destination
}

type AwayForwarding struct {
	AllHoursInternal, AllHoursExternal *bool
	Internal, External                 *Destination
}

type ForwardingException struct {
	ID                         *int
	Enabled                    *bool
	Condition, CallType, Match string
	Destination                *Destination
	Hours                      *Schedule
}

type Voicemail struct {
	Enabled, PlayCallerID, PINDisabled *bool
	Language, EmailMode, PlayDateTime  string
	PIN                                Secret `json:"-"`
	Greetings                          []Greeting
}

type Greeting struct{ Name, Filename, Profile string }

type SystemVoicemail struct {
	Extension                              string
	AutoDelete, OperatorEnabled            *bool
	AutoDeleteDays, MinimumDuration, Quota *int
}

type BlockedNumber struct{ ID, CallerID, Description string }

type Contact struct {
	ID                                               *int
	FirstName, LastName, Company, Department, Title  string
	Email, Phone, Mobile2, Home, Business, Business2 string
	BusinessFax, Other, Pager, Source, Tag           string
}

type Parameter struct {
	ID                *int
	Name, Description string
	// Custom parameters can contain credentials, regardless of their name.
	Value Secret `json:"-"`
}

type EmergencySite struct{ ID, Name string }

// Media names an archive member or a file named in an XAPI response. An XAPI
// name or URL alone does not establish a path inside a backup.
type Media struct {
	Kind, ArchivePath, Filename, Name string
	ID                                *int
	Bytes                             uint64
	URL, ArchivedURL                  Secret `json:"-"`
}

// Secret protects credentials and uninterpreted input from ordinary formatting.
// Reveal explicitly retrieves the source bytes as a string.
type Secret struct{ value string }

func (s Secret) Reveal() string               { return s.value }
func (s Secret) String() string               { return "[redacted]" }
func (s Secret) GoString() string             { return s.String() }
func (s Secret) Format(f fmt.State, _ rune)   { _, _ = f.Write([]byte(s.String())) }
func (s Secret) LogValue() slog.Value         { return slog.StringValue(s.String()) }
func (s Secret) MarshalJSON() ([]byte, error) { return []byte(`"[redacted]"`), nil }
