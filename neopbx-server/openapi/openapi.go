// Package openapi holds the OpenAPI 3.1 description of NeoPBX's HTTP API.
// openapi.json is written and edited by hand; the server serves it at
// GET /api/openapi.json with info.version set to its build.
//
// Every route of the server has an operation in the file and every
// operation a route: a test in package console compares the file with
// the live route table in both directions. A route added without its
// operation fails CI.
package openapi

import (
	"bytes"
	_ "embed"
	"encoding/json"
	"fmt"
	"sort"
	"strings"
	"sync"
)

//go:embed openapi.json
var raw []byte

// Raw is openapi.json as it is in the repository.
func Raw() []byte { return raw }

// Operation is one method on one path.
type Operation struct {
	// Method is upper case: GET, POST.
	Method string
	// Path is the path as in the file, with its parameters: /api/i18n/strings/{code}.
	Path        string
	OperationID string
	// Permission is x-permission, "" for none.
	Permission string
}

type operationJSON struct {
	OperationID string `json:"operationId"`
	Permission  string `json:"x-permission"`
}

var methods = map[string]bool{"get": true, "put": true, "post": true, "delete": true, "patch": true}

// Operations reads the operations of the file, sorted by path and method.
func Operations() ([]Operation, error) {
	var doc struct {
		OpenAPI string                                `json:"openapi"`
		Paths   map[string]map[string]json.RawMessage `json:"paths"`
	}
	if err := json.Unmarshal(raw, &doc); err != nil {
		return nil, fmt.Errorf("openapi.json: %w", err)
	}
	if !strings.HasPrefix(doc.OpenAPI, "3.1") {
		return nil, fmt.Errorf("openapi.json: version %q, want 3.1", doc.OpenAPI)
	}
	var out []Operation
	for path, item := range doc.Paths {
		for method, body := range item {
			if !methods[method] {
				continue
			}
			var op operationJSON
			if err := json.Unmarshal(body, &op); err != nil {
				return nil, fmt.Errorf("openapi.json %s %s: %w", method, path, err)
			}
			out = append(out, Operation{Method: strings.ToUpper(method), Path: path, OperationID: op.OperationID, Permission: op.Permission})
		}
	}
	sort.Slice(out, func(i, j int) bool {
		if out[i].Path != out[j].Path {
			return out[i].Path < out[j].Path
		}
		return out[i].Method < out[j].Method
	})
	return out, nil
}

var (
	versionedMu sync.Mutex
	versioned   = map[string][]byte{}
)

// WithVersion is the file with info.version set to version, indented as
// the file is. It is built once per version.
func WithVersion(version string) ([]byte, error) {
	versionedMu.Lock()
	defer versionedMu.Unlock()
	if b, ok := versioned[version]; ok {
		return b, nil
	}
	var doc map[string]any
	dec := json.NewDecoder(bytes.NewReader(raw))
	dec.UseNumber()
	if err := dec.Decode(&doc); err != nil {
		return nil, err
	}
	info, _ := doc["info"].(map[string]any)
	if info == nil {
		return nil, fmt.Errorf("openapi.json has no info")
	}
	info["version"] = version
	var buf bytes.Buffer
	enc := json.NewEncoder(&buf)
	enc.SetEscapeHTML(false)
	enc.SetIndent("", "  ")
	if err := enc.Encode(doc); err != nil {
		return nil, err
	}
	versioned[version] = buf.Bytes()
	return buf.Bytes(), nil
}
