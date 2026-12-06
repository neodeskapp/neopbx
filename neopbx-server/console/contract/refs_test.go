package contract

import (
	"fmt"
	"sort"
	"strings"
	"testing"
)

// Every $ref of openapi.json points at something that exists, so a schema
// that landed in the wrong place fails here and not only on the first
// answer that uses it.
func TestEveryReferenceOfOpenAPIResolves(t *testing.T) {
	spec, err := ServerSpec()
	if err != nil {
		t.Fatal(err)
	}
	var problems []string
	var walk func(at string, node any)
	walk = func(at string, node any) {
		switch n := node.(type) {
		case map[string]any:
			if ref, ok := n["$ref"].(string); ok {
				if _, err := spec.pointer(ref); err != nil {
					problems = append(problems, fmt.Sprintf("%s: %v", at, err))
				}
			}
			for k, v := range n {
				walk(at+"/"+k, v)
			}
		case []any:
			for i, v := range n {
				walk(fmt.Sprintf("%s/%d", at, i), v)
			}
		}
	}
	walk("#", spec.doc)
	sort.Strings(problems)
	if len(problems) > 0 {
		t.Errorf("openapi.json has references to nothing:\n  %s", strings.Join(problems, "\n  "))
	}
}
