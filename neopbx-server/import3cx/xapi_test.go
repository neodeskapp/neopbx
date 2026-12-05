package import3cx

import (
	"bytes"
	"encoding/json"
	"errors"
	"fmt"
	"log/slog"
	"strings"
	"testing"
)

func TestReadXAPIUsers(t *testing.T) {
	t.Parallel()
	m, report, err := ReadXAPI(fixture(t, "users.json"), "/xapi/v1/Users", Limits{})
	if err != nil || len(m.Users) != 1 {
		t.Fatalf("expected one readable user: %v", err)
	}
	u := m.Users[0]
	if u.Number != "0201" || u.ID == nil || *u.ID != 12 || u.PrimaryDepartmentID == nil || *u.PrimaryDepartmentID != 4 ||
		u.Status != "Available" || u.SIPPassword.Reveal() != "synthetic-user-marker" || len(u.Memberships) != 1 ||
		u.Memberships[0].Rights.Role != "receptionists" || u.Memberships[0].Rights.Flags["CanSeeGroupCalls"] {
		t.Fatalf("unexpected user: %+v", u)
	}
	if len(u.Forwarding) != 2 || u.Forwarding[0].Available.BusyInternal.Action != "VoiceMail" ||
		u.Forwarding[0].Available.NoAnswerExternal.Number != "0202" || u.Forwarding[1].Away.Internal.Number != "0201" ||
		len(u.ForwardingExceptions) != 1 || u.ForwardingExceptions[0].Match != "+49 30 23125005" {
		t.Fatal("forwarding profiles or exceptions are incomplete")
	}
	if len(u.Phones) != 1 || u.Phones[0].MAC != "020000000201" || u.Phones[0].Language != "de" ||
		len(u.Keys) != 1 || u.Keys[0].Value != "0202" || len(u.Voicemail.Greetings) != 1 ||
		u.Voicemail.Greetings[0].Filename != "switchboard.wav" || u.Voicemail.EmailMode != "Attachment" {
		t.Fatal("phones, keys or greetings are incomplete")
	}
	page := findItem(t, report, "")
	if page.Status != Partial || findField(t, page, "", "/@odata.nextLink").Raw.Reveal() == "" {
		t.Fatal("pagination was not reported")
	}
	first := findItem(t, report, "/value/0")
	if first.Status != Partial {
		t.Fatalf("a nested missed field did not mark the user partial: %+v", first)
	}
	loc := "/value/0/ForwardingProfiles/0/AvailableRoute/NoAnswerExternal/Future~1Rule~0Flag"
	if got := findField(t, first, "", loc).Raw.Reveal(); got != `"synthetic-raw-marker"` {
		t.Fatal("missing field was not kept as raw JSON")
	}
	second := findItem(t, report, "/value/1")
	if second.Status != Unread || findField(t, second, "", "/value/1/FutureUser").Raw.Reveal() == "" {
		t.Fatal("unknown user was not reported")
	}
	assertRedacted(t, m, report, "synthetic-user-marker", "synthetic-raw-marker")
}

func TestReadXAPITrunkCredentials(t *testing.T) {
	t.Parallel()
	m, report, err := ReadXAPI(fixture(t, "trunks.json"), "Trunks", Limits{})
	if err != nil || len(m.Trunks) != 2 {
		t.Fatalf("expected two trunks: %v", err)
	}
	first, second := m.Trunks[0], m.Trunks[1]
	if first.Provider.Registrar != "sip.fernhill.example" || first.Provider.Template != "fernhill.pv.xml" ||
		first.Provider.RegistrarPort == nil || *first.Provider.RegistrarPort != 5061 || first.SeparateAuthID != "fernhill-digest" ||
		len(first.DIDs) != 1 || first.DIDs[0] != "+49 30 23125003" || first.Rules[0].Office.Number != "0400" ||
		first.Password.Reveal() != "synthetic-trunk-marker" {
		t.Fatal("first trunk did not map")
	}
	if second.Password.Reveal() != "" || second.PasswordConcealed == nil || !*second.PasswordConcealed || second.Provider.RegistrarPort != nil {
		t.Fatal("concealed password or invalid field entered the model")
	}
	if findItem(t, report, "/value/0").Status != Full || findItem(t, report, "/value/1").Status != Partial {
		t.Fatal("incorrect trunk status")
	}
	findField(t, findItem(t, report, "/value/1"), "", "/value/1/AuthPassword/Value")
	findField(t, findItem(t, report, "/value/1"), "", "/value/1/Gateway/Port")
	assertRedacted(t, m, report, "synthetic-trunk-marker", "synthetic-concealed-marker")
}

func TestReadXAPIEndpoints(t *testing.T) {
	t.Parallel()
	cases := []struct {
		endpoint, response string
		check              func(Model) bool
	}{
		{"Groups", `{"value":[{"Id":4,"Name":"Fernhill IT","TimeZoneId":"Europe/Berlin","Members":[{"Number":"0201","GroupRights":{"RoleName":"users"}}]}]}`,
			func(m Model) bool { return m.Departments[0].Members[0].DepartmentRights.Role == "users" }},
		{"DeviceInfos", `{"value":[{"Id":8,"MAC":"020000000201","Vendor":"Fernhill Devices","Model":"Fernhill Desk 1","AssignedUser":"0201"}]}`,
			func(m Model) bool {
				return m.Devices[0].Vendor == "Fernhill Devices" && m.Devices[0].Model == "Fernhill Desk 1"
			}},
		{"TrunkTemplates", `{"value":[{"Id":"fernhill","Name":"Fernhill SIP","DefaultRegistrarPort":5061,"Countries":["DE"]}]}`,
			func(m Model) bool {
				return m.TrunkTemplates[0].Countries[0] == "DE" && *m.TrunkTemplates[0].DefaultRegistrarPort == 5061
			}},
		{"DidNumbers", `{"value":[{"Number":"+49 30 23125003","TrunkId":7,"RoutingRule":{"RuleName":"Fernhill DID"}}]}`,
			func(m Model) bool { return *m.DIDs[0].TrunkID == 7 && m.DIDs[0].Rule.Name == "Fernhill DID" }},
		{"InboundRules", `{"value":[{"RuleName":"Fernhill","Condition":"BasedOnCallerID","TrunkDN":{"Number":"0900","Type":"ExternalLine"},"OutOfOfficeHoursDestination":{"To":"VoiceMail","Number":"0201"}}]}`,
			func(m Model) bool {
				return m.InboundRules[0].OutOfOffice.Number == "0201" && m.InboundRules[0].Trunk.Number == "0900"
			}},
		{"OutboundRules", `{"value":[{"Name":"Fernhill","Prefix":"0","GroupIds":[4],"DNRanges":[{"From":"0201","To":"0204"}],"Routes":[{"TrunkId":7,"StripDigits":1,"Prepend":"+49"},{"TrunkId":8}]}]}`,
			func(m Model) bool {
				return *m.OutboundRules[0].Routes[0].StripDigits == 1 && *m.OutboundRules[0].Routes[1].TrunkID == 8
			}},
		{"OutboundRules/Pbx.GetEmergencyOutboundRules()", `{"value":[{"Name":"Fernhill emergency review","Prefix":"+49 30 23125999","EmergencyRule":true}]}`,
			func(m Model) bool { return *m.OutboundRules[0].Emergency }},
		{"RingGroups", `{"value":[{"Number":"0300","Name":"Fernhill IT","RingStrategy":"RingAll","Members":[{"Number":"0202"}],"RingTime":15}]}`,
			func(m Model) bool {
				return m.RingGroups[0].Strategy == "RingAll" && m.RingGroups[0].Members[0].Number == "0202"
			}},
		{"Queues", `{"value":[{"Number":"0400","PollingStrategy":"SkillBasedRouting_RingAll","Agents":[{"Number":"0202","SkillGroup":"1"}],"Managers":[{"Number":"0201"}],"MasterTimeout":60}]}`,
			func(m Model) bool {
				return m.Queues[0].Agents[0].SkillGroup == "1" && m.Queues[0].Managers[0].Number == "0201" && *m.Queues[0].MaxWait == 60
			}},
		{"Receptionists", `{"value":[{"Number":"0500","PromptFilename":"welcome.wav","Forwards":[{"Input":"1","ForwardType":"Queue","ForwardDN":"0400"}],"TimeoutForwardType":"VoiceMail"}]}`,
			func(m Model) bool { return m.IVRs[0].Keys[0].Number == "0400" && m.IVRs[0].Prompt == "welcome.wav" }},
		{"Holidays", `{"value":[{"Name":"Fernhill closure","Day":24,"Month":12,"TimeOfStartDate":"PT12H","IsRecurrent":true}]}`,
			func(m Model) bool {
				return *m.System.Holidays[0].Day == 24 && m.System.Holidays[0].StartTime == "PT12H"
			}},
		{"OfficeHours", `{"TimeZoneId":"Europe/Berlin","Hours":{"Type":"SpecificHours","Periods":[{"DayOfWeek":"Monday","Start":"09:00:00","Stop":"17:00:00"}]}}`,
			func(m Model) bool {
				return m.System.TimeZone == "Europe/Berlin" && m.System.Hours.Periods[0].Day == "Monday"
			}},
		{"SystemStatus", `{"Version":"20.0.10.1479"}`, func(m Model) bool { return m.System.Version == "20.0.10.1479" }},
		{"Defs/Pbx.GetSystemParameters()", `{"Version":"20.0.10.1479","ENL":4}`, func(m Model) bool { return *m.System.ExtensionLength == 4 }},
		{"E164Settings", `{"CountryName":"Germany","CountryCode":"49"}`, func(m Model) bool { return m.System.CountryCode == "49" }},
		{"VoicemailSettings", `{"Extension":"0600","AutoDeleteDays":30}`, func(m Model) bool { return *m.System.Voicemail.AutoDeleteDays == 30 }},
		{"BlackListNumbers", `{"value":[{"Id":"fern-1","CallerId":"+49 30 23125009"}]}`, func(m Model) bool { return m.BlackList[0].CallerID == "+49 30 23125009" }},
		{"Contacts", `{"value":[{"CompanyName":"Fernhill IT","PhoneNumber":"+49 30 23125005","ContactType":"3CX"}]}`,
			func(m Model) bool { return m.Phonebook[0].Company == "Fernhill IT" && m.Phonebook[0].Source == "3CX" }},
		{"Parameters", `{"value":[{"Name":"FERNHILL_TEST","Value":"synthetic-value"}]}`, func(m Model) bool { return m.Parameters[0].Value.Reveal() == "synthetic-value" }},
		{"EmergencyGeoLocations", `{"value":[{"FriendlyName":"Fernhill office","Id":"fern-site"}]}`, func(m Model) bool { return m.EmergencySites[0].Name == "Fernhill office" }},
		{"CustomPrompts", `{"value":[{"Filename":"welcome.wav","DisplayName":"Fernhill welcome"}]}`,
			func(m Model) bool { return m.Media[0].Filename == "welcome.wav" && m.Media[0].ArchivePath == "" }},
		{"Recordings", `{"value":[{"Id":1,"RecordingUrl":"https://pbx.fernhill.example/recording.wav","ArchivedUrl":"https://storage.fernhill.example/recording.wav"}]}`,
			func(m Model) bool {
				return m.Media[0].Kind == "recording" && m.Media[0].URL.Reveal() != "" && m.Media[0].ArchivedURL.Reveal() != ""
			}},
		{"Users(12)/Groups", `{"value":[{"GroupId":4,"Name":"Fernhill IT"}]}`, func(m Model) bool { return *m.Users[0].ID == 12 && *m.Users[0].Memberships[0].DepartmentID == 4 }},
		{"Users(12)/ForwardingProfiles", `{"value":[{"Name":"Away"}]}`, func(m Model) bool { return *m.Users[0].ID == 12 && m.Users[0].Forwarding[0].Name == "Away" }},
		{"Users(12)/Greetings", `{"value":[{"Filename":"greeting.wav"}]}`, func(m Model) bool {
			return *m.Users[0].ID == 12 && m.Users[0].Voicemail.Greetings[0].Filename == "greeting.wav"
		}},
		{"Groups(4)/Members", `{"value":[{"Number":"0201"}]}`, func(m Model) bool { return *m.Departments[0].ID == 4 && m.Departments[0].Members[0].Number == "0201" }},
		{"Groups(4)/Rights", `{"value":[{"RoleName":"users","ShowMyCalls":true}]}`, func(m Model) bool {
			return *m.Departments[0].ID == 4 && m.Departments[0].Rights[0].Flags["ShowMyCalls"]
		}},
		{"Receptionists(5)/Forwards", `{"value":[{"Input":"1","ForwardType":"Extension","ForwardDN":"0202"}]}`,
			func(m Model) bool { return *m.IVRs[0].ID == 5 && m.IVRs[0].Keys[0].Number == "0202" }},
	}
	for _, tc := range cases {
		t.Run(tc.endpoint, func(t *testing.T) {
			m, report, err := ReadXAPI(strings.NewReader(tc.response), tc.endpoint, Limits{})
			if err != nil || len(report.Items) == 0 {
				t.Fatalf("read endpoint: %+v, %v", report, err)
			}
			for _, item := range report.Items {
				if item.Status != Full {
					t.Fatalf("expected a fully mapped response: %+v", item)
				}
			}
			if !tc.check(m) {
				t.Fatalf("did not map endpoint, got %+v", m)
			}
		})
	}
}

func TestXAPIReportsUnsupportedInput(t *testing.T) {
	t.Parallel()
	for _, tc := range []struct{ endpoint, input, item, field, reason string }{
		{"Users", `{"value":[{"Number":"0201","Number":"0202"}]}`, "/value/0", "/value/0", "duplicate JSON property"},
		{"Users", `{"value":null}`, "", "/value", "required source"},
		{"Users", `{"value":[false]}`, "/value/0", "/value/0", "expected an object"},
		{"Queues", `{"value":[{"Number":"0400","PollingStrategy":"FutureMode"}]}`, "/value/0", "/value/0/PollingStrategy", "unsupported enum"},
		{"OutboundRules", `{"value":[{"Name":"Fernhill","GroupIds":[4,null]}]}`, "/value/0", "/value/0/GroupIds/1", "array element"},
		{"CallHistoryView", `{"value":[{"FutureField":"synthetic-history"}]}`, "", "", "unsupported response"},
	} {
		t.Run(tc.reason, func(t *testing.T) {
			_, report, err := ReadXAPI(strings.NewReader(tc.input), tc.endpoint, Limits{})
			if err != nil {
				t.Fatal(err)
			}
			field := findField(t, findItem(t, report, tc.item), "", tc.field)
			if !strings.Contains(field.Reason, tc.reason) {
				t.Fatalf("unexpected issue: %+v", field)
			}
		})
	}
}

func TestXAPIRejectsInvalidInputAndLimits(t *testing.T) {
	t.Parallel()
	for _, tc := range []struct {
		input  string
		limits Limits
		want   error
	}{
		{`{"value":[`, Limits{}, ErrInvalidInput},
		{`{"value":[]} {}`, Limits{}, ErrInvalidInput},
		{`{"value":[]}`, Limits{DocumentBytes: 11}, ErrLimit},
		{`{"value":[{"Number":"0201","Phones":[{"MacAddress":"020000000201"}]}]}`, Limits{Items: 2}, ErrLimit},
		{`{"value":[{"Number":"0201"},{"Number":"0202"}]}`, Limits{Items: 2}, ErrLimit},
	} {
		m, report, err := ReadXAPI(strings.NewReader(tc.input), "Users", tc.limits)
		if !errors.Is(err, tc.want) || len(m.Users) != 0 || len(report.Items) != 0 {
			t.Fatalf("expected atomic failure %v, got %v", tc.want, err)
		}
	}
}

func findItem(t *testing.T, report Report, pointer string) Item {
	t.Helper()
	for _, item := range report.Items {
		if item.Location.Pointer == pointer {
			return item
		}
	}
	t.Fatalf("missing report item for %q", pointer)
	return Item{}
}

func assertRedacted(t *testing.T, m Model, report Report, marked ...string) {
	t.Helper()
	for _, value := range []any{m, report} {
		jsonValue, err := json.Marshal(value)
		if err != nil {
			t.Fatal(err)
		}
		var logs bytes.Buffer
		slog.New(slog.NewJSONHandler(&logs, nil)).Info("test", "value", value)
		for _, text := range []string{fmt.Sprint(value), fmt.Sprintf("%+v", value), fmt.Sprintf("%#v", value), string(jsonValue), logs.String()} {
			for _, marker := range marked {
				if strings.Contains(text, marker) {
					t.Fatal("source secret was exposed in formatted output")
				}
			}
		}
	}
}
