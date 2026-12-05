package import3cx

import (
	"errors"
	"os"
	"strings"
	"testing"
)

func fixture(t *testing.T, name string) *os.File {
	t.Helper()
	file, err := os.Open("testdata/" + name)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = file.Close() })
	return file
}

func TestReadExtensionsCSV(t *testing.T) {
	t.Parallel()
	model, report, err := ReadExtensionsCSV(fixture(t, "extensions.csv"), Limits{})
	if err != nil || len(model.Users) != 2 || len(report.Items) != 3 {
		t.Fatalf("expected header and two users, got %d users and %d items: %v", len(model.Users), len(report.Items), err)
	}
	user := model.Users[0]
	if user.Number != "0201" || user.FirstName != "Fernhill" || user.Email != "switchboard@fernhill.example" ||
		user.Mobile != "+49 30 23125001" || user.OutboundCallerID != "+49 30 23125002" || len(user.DIDs) != 2 ||
		user.DIDs[1] != "*493023125004" || user.Role != "receptionists" || len(user.Memberships) != 1 ||
		user.Memberships[0].Name != "Fernhill IT" || user.Enabled == nil || !*user.Enabled {
		t.Fatalf("unexpected first user: %+v", user)
	}
	if len(user.Phones) != 1 || user.Phones[0].MAC != "020000000201" || user.Phones[0].Model != "Fernhill Desk 1" ||
		len(user.Keys) != 2 || user.Keys[1].Position != 3 || user.Keys[1].Value != "+49 30 23125005\nFernhill\nSupport" {
		t.Fatal("phone or keys lost their source values")
	}
	vm := user.Voicemail
	if vm.Enabled == nil || !*vm.Enabled || vm.PINDisabled == nil || !*vm.PINDisabled ||
		vm.PIN.Reveal() != "0123" || vm.EmailMode != "Attachment" || vm.PlayDateTime != "Play24Hr" {
		t.Fatal("voicemail fields did not map")
	}
	if report.Items[0].Status != Partial || report.Items[1].Status != Full || report.Items[2].Status != Partial {
		t.Fatalf("unexpected CSV statuses: %+v", report.Items)
	}
	extra := findField(t, report.Items[2], "FutureColumn", "")
	if extra.Raw.Reveal() != "synthetic-extra" || extra.Location.Line != 5 || extra.Location.Column != 27 {
		t.Fatalf("unexpected unknown field location: %+v", extra.Location)
	}
	if got := findField(t, report.Items[2], "BLF", "/BLF/0"); !strings.Contains(got.Raw.Reveal(), "synthetic-key") {
		t.Fatal("unsupported key XML was lost")
	}
	findField(t, report.Items[2], "VMPIN", "")
	findField(t, report.Items[2], "VMEmailOptions", "")
}

func TestReadPhonebookCSV(t *testing.T) {
	t.Parallel()
	model, report, err := ReadPhonebookCSV(fixture(t, "phonebook.csv"), Limits{})
	if err != nil || len(model.Phonebook) != 1 || len(report.Items) != 2 || report.Items[1].Status != Full {
		t.Fatalf("unexpected phonebook result: %+v, %v", report, err)
	}
	contact := model.Phonebook[0]
	if contact.Company != "Fernhill IT" || contact.Department != "Fernhill IT" || contact.Phone != "+49 30 23125005" ||
		contact.Mobile2 != "+49 30 23125006" || contact.Email != "support@fernhill.example" {
		t.Fatalf("unexpected contact: %+v", contact)
	}
}

func TestCSVReportsMissingFieldsAndColumns(t *testing.T) {
	t.Parallel()
	csv := "\ufeffNumber,FirstName,LastName\r\n,Fernhill,\"Desk\r\nTest\"\r\n0202,Support\r\n0203,,,,raw extra\r\n"
	m, report, err := ReadExtensionsCSV(strings.NewReader(csv), Limits{})
	if err != nil || len(m.Users) != 3 || len(report.Items) != 4 {
		t.Fatalf("unexpected CSV result: %+v, %v", report, err)
	}
	findField(t, report.Items[1], "Number", "")
	findField(t, report.Items[2], "LastName", "")
	if got := report.Items[3].Missed[1]; got.Raw.Reveal() != "raw extra" || got.Location.Column != 5 {
		t.Fatalf("unexpected extra column: %+v", got)
	}
}

func TestCSVRejectsInvalidInputAndLimits(t *testing.T) {
	t.Parallel()
	cases := []struct {
		name, input string
		limits      Limits
		want        error
	}{
		{"duplicate header", "Number,Number\n0201,0202\n", Limits{}, ErrInvalidInput},
		{"malformed quoting", "Number,FirstName\n0201,\"Fernhill", Limits{}, ErrInvalidInput},
		{"invalid UTF-8", "Number,FirstName\n0201,\xff", Limits{}, ErrInvalidInput},
		{"bytes", "Number\n0201\n", Limits{DocumentBytes: 11}, ErrLimit},
		{"rows", "Number\n0201\n0202\n", Limits{Items: 1}, ErrLimit},
		{"DID list", "Number,DID\n0201,*493023125003:*493023125004\n", Limits{Items: 2}, ErrLimit},
		{"wide record", "Number,FirstName\n0201," + strings.Repeat("q", 64<<10), Limits{}, ErrLimit},
		{"many columns", strings.Repeat(",", 512), Limits{}, ErrLimit},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			model, report, err := ReadExtensionsCSV(strings.NewReader(tc.input), tc.limits)
			if !errors.Is(err, tc.want) || len(model.Users) != 0 || len(report.Items) != 0 {
				t.Fatalf("expected atomic failure %v, got %v", tc.want, err)
			}
		})
	}
}

func findField(t *testing.T, item Item, field, pointer string) Field {
	t.Helper()
	for _, missed := range item.Missed {
		if missed.Location.FieldName == field && missed.Location.Pointer == pointer {
			return missed
		}
	}
	t.Fatalf("missing issue for %q %q: %+v", field, pointer, item.Missed)
	return Field{}
}
