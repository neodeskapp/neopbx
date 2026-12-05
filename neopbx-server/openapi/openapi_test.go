package openapi

import (
	"encoding/json"
	"testing"
)

func TestTheFileReads(t *testing.T) {
	ops, err := Operations()
	if err != nil {
		t.Fatal(err)
	}
	ids := map[string]bool{}
	for _, op := range ops {
		if op.OperationID == "" || ids[op.OperationID] {
			t.Errorf("%s %s: operationId %q is empty or used twice", op.Method, op.Path, op.OperationID)
		}
		ids[op.OperationID] = true
	}
	if len(ops) == 0 {
		t.Fatal("no operations")
	}
}

func TestWithVersionSetsTheVersionOnly(t *testing.T) {
	b, err := WithVersion("1.2.3")
	if err != nil {
		t.Fatal(err)
	}
	var doc, orig map[string]any
	if err := json.Unmarshal(b, &doc); err != nil {
		t.Fatal(err)
	}
	if err := json.Unmarshal(Raw(), &orig); err != nil {
		t.Fatal(err)
	}
	if doc["info"].(map[string]any)["version"] != "1.2.3" {
		t.Errorf("version %v", doc["info"])
	}
	orig["info"].(map[string]any)["version"] = "1.2.3"
	a, _ := json.Marshal(doc)
	o, _ := json.Marshal(orig)
	if string(a) != string(o) {
		t.Error("WithVersion changed more than the version")
	}
}
