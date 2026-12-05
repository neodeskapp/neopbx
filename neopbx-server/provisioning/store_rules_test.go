package provisioning

import (
	"context"
	"strings"
	"testing"
)

func TestTheDeviceKeysWinOverThePhonesOwnAndOddKeysBecomeEmpty(t *testing.T) {
	e := newTestEnv(t)
	ph := e.phone("001565aabb01", "yealink-t54w", "17")
	ph.Keys = []Key{{Index: 3, Kind: KeyBLF, Value: "299", Label: "Phone key"}}
	if err := e.store.UpdatePhone(context.Background(), ph); err != nil {
		t.Fatal(err)
	}
	file := func() string {
		t.Helper()
		r := e.get(e.own(e.reload(ph.ID), "y000000000096.cfg", yealinkUAStr))
		if r.status != 200 {
			t.Fatalf("common file: %d", r.status)
		}
		return r.body
	}
	if body := file(); !strings.Contains(body, "linekey.3.value = 299") {
		t.Fatalf("without device keys the phone's own keys are written:\n%s", body)
	}
	e.store.AddDevice(Device{ID: "17", DepartmentID: 1, Username: "dev-17", Password: "sip-pass-17", Name: "Anna Fischer", Extension: "201", Enabled: true,
		Keys: []Key{
			{Index: 3, Kind: KeyBLF, Value: "202", Label: "Ben Wagner, sales and support team lead"},
			{Index: 4, Kind: KeyDTMF, Value: "ABCD"},
			{Index: 5, Kind: KeyLine, Line: 2},
			{Index: 999, Kind: KeySpeedDial, Value: "203"},
		}})
	body := file()
	for _, want := range []string{"linekey.3.value = 202", "linekey.3.label = Ben Wagner, sales and support te", "linekey.4.type = 0", "linekey.5.type = 0"} {
		if !strings.Contains(body, want) {
			t.Errorf("the file lacks %q:\n%s", want, body)
		}
	}
	if strings.Contains(body, "299") || strings.Contains(body, "ABCD") {
		t.Errorf("the file holds a key the device keys replaced or one the phone cannot carry:\n%s", body)
	}
}
