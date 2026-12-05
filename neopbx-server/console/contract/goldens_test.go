package contract

import (
	"io/fs"
	"net/http"
	"path/filepath"
	"sort"
	"strings"
	"testing"
)

// goldenSchemaProblems holds every answer of the goldens below dir against
// the spec: the status, the required headers, the media type and the JSON
// body, with the placeholders and the marked values let through.
func goldenSchemaProblems(t *testing.T, spec *Spec, dir string) (problems []string, answers int) {
	t.Helper()
	err := filepath.WalkDir(dir, func(p string, d fs.DirEntry, err error) error {
		if err != nil || d.IsDir() || !strings.HasSuffix(p, ".json") {
			return err
		}
		g, err := LoadGolden(p)
		if err != nil {
			problems = append(problems, err.Error())
			return nil
		}
		rel, _ := filepath.Rel(dir, p)
		urlPath, _, _ := strings.Cut(g.Request.Path, "?")
		seen := map[string]bool{}
		for _, a := range g.Answers {
			if a.Failed != "" {
				continue
			}
			answers++
			check := AnswerCheck{
				Method: g.Request.Method, Path: urlPath, Status: a.Status, Golden: true, Marks: a.Volatile,
				HasHeader: func(name string) bool { _, ok := a.Headers[strings.ToLower(name)]; return ok },
			}
			switch a.Body.Kind {
			case BodyJSON:
				if values := a.Headers["content-type"]; len(values) > 0 {
					check.MediaType = mediaTypeOf(values[0])
				}
				value, err := decodeJSON(a.Body.JSON)
				if err != nil {
					problems = append(problems, rel+": "+err.Error())
					continue
				}
				check.Body, check.HasBody = value, true
			case BodyBytes:
				check.MediaType = a.Body.Type
			}
			_, found := spec.CheckAnswer(check)
			for _, f := range found {
				line := rel + ": " + f
				if !seen[line] {
					seen[line] = true
					problems = append(problems, line)
				}
			}
		}
		return nil
	})
	if err != nil {
		t.Fatal(err)
	}
	sort.Strings(problems)
	return problems, answers
}

// Every answer the goldens hold follows openapi.json, so a member added to
// an answer without its schema entry fails here as well as in the
// contract run, and a schema that drops a member the server sends fails
// without a server.
func TestGoldenAnswersFollowTheirSchema(t *testing.T) {
	spec, err := ServerSpec()
	if err != nil {
		t.Fatal(err)
	}
	problems, answers := goldenSchemaProblems(t, spec, filepath.Join("testdata", "golden"))
	if answers < 500 {
		t.Errorf("only %d answers in the goldens; are they there?", answers)
	}
	if len(problems) > 0 {
		t.Errorf("%d golden answers depart from openapi.json:\n  %s", len(problems), strings.Join(problems, "\n  "))
	}
}

// The validator acts on every keyword openapi.json uses, so none is
// skipped without notice.
func TestOpenAPIUsesOnlyKeywordsTheCheckKnows(t *testing.T) {
	spec, err := ServerSpec()
	if err != nil {
		t.Fatal(err)
	}
	if problems := spec.SchemaKeywordProblems(); len(problems) > 0 {
		t.Errorf("openapi.json uses keywords the schema check does not know (schema.go, knownKeywords):\n  %s", strings.Join(problems, "\n  "))
	}
}

// Every operation that needs a sign-in answers the shared 401, every
// write the shared 403 (the CSRF gate), and every /api operation the
// shared 429 with Retry-After: the pipeline sends them in front of every
// route.
func TestEveryOperationNamesTheSharedErrors(t *testing.T) {
	spec, err := ServerSpec()
	if err != nil {
		t.Fatal(err)
	}
	for _, o := range spec.ops {
		responses, _ := o.op["responses"].(map[string]any)
		refOf := func(code string) string {
			r, _ := responses[code].(map[string]any)
			s, _ := r["$ref"].(string)
			return strings.TrimPrefix(s, "#/components/responses/")
		}
		security, hasSecurity := o.op["security"].([]any)
		anonymous := !hasSecurity || len(security) == 0
		for _, s := range security {
			if m, ok := s.(map[string]any); ok && len(m) == 0 {
				anonymous = true
			}
		}
		if !anonymous && refOf("401") != "SignInRequired" {
			t.Errorf("%s needs a sign-in: its 401 is #/components/responses/SignInRequired", o.ID())
		}
		if o.Method != http.MethodGet && refOf("403") != "Forbidden" {
			t.Errorf("%s is a write the CSRF gate checks: its 403 is #/components/responses/Forbidden", o.ID())
		}
		if strings.HasPrefix(o.Path, "/api/") && refOf("429") != "RateLimited" {
			t.Errorf("%s is under /api, which the rate limits count: its 429 is #/components/responses/RateLimited", o.ID())
		}
	}
}

// Every list answers the one list rule: its page schema is Page with its
// own items, and every query parameter named limit or offset is a whole
// number.
func TestEveryListFollowsThePageSchema(t *testing.T) {
	spec, err := ServerSpec()
	if err != nil {
		t.Fatal(err)
	}
	components, _ := spec.doc["components"].(map[string]any)
	schemas, _ := components["schemas"].(map[string]any)
	pages := 0
	for _, name := range sortedKeys(schemas) {
		s, _ := schemas[name].(map[string]any)
		props, _ := s["properties"].(map[string]any)
		_, hasTotal := props["total"]
		_, hasItems := props["items"]
		usesPage := false
		if list, ok := s["allOf"].([]any); ok && len(list) > 0 {
			first, _ := list[0].(map[string]any)
			usesPage = first["$ref"] == "#/components/schemas/Page"
		}
		switch {
		case name == "Page":
		case usesPage:
			pages++
			if s["unevaluatedProperties"] != false {
				t.Errorf("%s adds to Page: it closes the object with unevaluatedProperties false", name)
			}
		case hasTotal || (hasItems && strings.HasSuffix(name, "Page")):
			t.Errorf("%s is a list page of its own: make it allOf Page with its items (see UserPage)", name)
		}
	}
	if pages < 5 {
		t.Errorf("only %d schemas use Page", pages)
	}
	for _, o := range spec.ops {
		params, _ := o.op["parameters"].([]any)
		for _, raw := range params {
			p, _ := raw.(map[string]any)
			if p["in"] != "query" || (p["name"] != "limit" && p["name"] != "offset") {
				continue
			}
			s, _ := p["schema"].(map[string]any)
			if s["type"] != "integer" {
				t.Errorf("%s: the query parameter %v is an integer", o.ID(), p["name"])
			}
		}
	}
}

// Every tag an operation names is declared with a title and a
// description, for the reference.
func TestEveryAreaHasATitleAndADescription(t *testing.T) {
	spec, err := ServerSpec()
	if err != nil {
		t.Fatal(err)
	}
	declared := map[string]bool{}
	tags, _ := spec.doc["tags"].([]any)
	for _, raw := range tags {
		tag, _ := raw.(map[string]any)
		name, _ := tag["name"].(string)
		title, _ := tag["x-displayName"].(string)
		about, _ := tag["description"].(string)
		if title == "" || about == "" {
			t.Errorf("tag %q needs x-displayName and description", name)
		}
		declared[name] = true
	}
	for _, o := range spec.ops {
		list, _ := o.op["tags"].([]any)
		for _, tag := range list {
			if name, _ := tag.(string); !declared[name] {
				t.Errorf("%s names the tag %q, which tags does not declare", o.ID(), name)
			}
		}
	}
}
