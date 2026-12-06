package callflows

import (
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/prompts"
)

// CatalogueEnv is the check's view of the real prompt catalogue.
func catalogueEnv(t *testing.T) Env {
	t.Helper()
	cat, err := prompts.Load()
	if err != nil {
		t.Fatal(err)
	}
	return Env{Prompt: PromptsOf(cat), Providers: []string{"phonebook"}}
}

func TestReadyMadeFlowsCheckCleanButForTheirSecret(t *testing.T) {
	env := catalogueEnv(t)
	for _, tpl := range Templates() {
		_, fs := Check(tpl.Document, env)
		for _, f := range fs {
			if f.Code != FindSecret {
				t.Errorf("%s: %s", tpl.ID, show([]Finding{f}))
			}
		}
	}
}

func TestEveryFlowPromptIsInTheCatalogue(t *testing.T) {
	env := catalogueEnv(t)
	for _, k := range []string{"flow.not_available", "general.invalid_choice", "flow.say_number", "flow.enter_digits"} {
		if _, ok := env.Prompt(k); !ok {
			t.Errorf("%s is not in the catalogue", k)
		}
	}
}
