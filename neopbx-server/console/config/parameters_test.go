package config

import "testing"

func TestParametersNameTheSourceAndHideSecrets(t *testing.T) {
	env := map[string]string{"NEOPBX_LOG_LEVEL": "debug", "NEOPBX_SECRET": "a-secret-of-some-length", "NEOPBX_SIP_PORT": "5070"}
	c, err := Load(func(k string) string { return env[k] }, nil)
	if err != nil {
		t.Fatal(err)
	}
	ps := c.Parameters(map[string]string{"sip.port": "5080"})
	if len(ps) != len(Settings) {
		t.Fatalf("%d parameters for %d settings", len(ps), len(Settings))
	}
	by := map[string]Parameter{}
	for _, p := range ps {
		by[p.Name] = p
	}
	if p := by["NEOPBX_LOG_LEVEL"]; p.Source != SourceEnvironment || p.Value != "debug" || !p.Restart {
		t.Errorf("log level %+v", p)
	}
	if p := by["NEOPBX_SIP_PORT"]; p.Source != SourceSaved || p.Value != "5080" || p.Restart || p.SavedKey != "sip.port" {
		t.Errorf("SIP port %+v", p)
	}
	if p := by["NEOPBX_PORT"]; p.Source != SourceDefault || p.Value != "3376" {
		t.Errorf("port %+v", p)
	}
	if p := by["NEOPBX_SECRET"]; !p.Secret || !p.Set || p.Value != "" {
		t.Errorf("secret %+v", p)
	}
	if p := by["NEOPBX_METRICS_TOKEN"]; !p.Secret || p.Set {
		t.Errorf("metrics token %+v", p)
	}
	if p := by["NEOPBX_DATABASE_URL"]; !p.Secret {
		t.Errorf("the database address can hold a password: %+v", p)
	}
}
