package main

import (
	"bytes"
	"context"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

// The source check tells a page that is there from one that is gone or
// moved, follows temporary redirects, and does not fail on a page that
// refuses to be checked.
func TestProviderSourceCheck(t *testing.T) {
	mux := http.NewServeMux()
	mux.HandleFunc("/ok", func(w http.ResponseWriter, r *http.Request) {
		if r.Header.Get("User-Agent") == "" {
			t.Error("the check sends no User-Agent")
		}
		_, _ = w.Write([]byte("guide"))
	})
	mux.HandleFunc("/gone", func(w http.ResponseWriter, r *http.Request) { http.Error(w, "", http.StatusNotFound) })
	mux.HandleFunc("/removed", func(w http.ResponseWriter, r *http.Request) { http.Error(w, "", http.StatusGone) })
	mux.HandleFunc("/moved", func(w http.ResponseWriter, r *http.Request) {
		http.Redirect(w, r, "/elsewhere", http.StatusMovedPermanently)
	})
	mux.HandleFunc("/elsewhere", func(w http.ResponseWriter, r *http.Request) { _, _ = w.Write([]byte("guide")) })
	mux.HandleFunc("/moved-home", func(w http.ResponseWriter, r *http.Request) {
		http.Redirect(w, r, "/", http.StatusMovedPermanently)
	})
	mux.HandleFunc("/moved-gone", func(w http.ResponseWriter, r *http.Request) {
		http.Redirect(w, r, "/gone", http.StatusPermanentRedirect)
	})
	mux.HandleFunc("/{$}", func(w http.ResponseWriter, r *http.Request) { _, _ = w.Write([]byte("home")) })
	mux.HandleFunc("/slash", func(w http.ResponseWriter, r *http.Request) {
		http.Redirect(w, r, "/slash/", http.StatusMovedPermanently)
	})
	mux.HandleFunc("/slash/", func(w http.ResponseWriter, r *http.Request) { _, _ = w.Write([]byte("guide")) })
	mux.HandleFunc("/temporary", func(w http.ResponseWriter, r *http.Request) {
		http.Redirect(w, r, "/ok", http.StatusFound)
	})
	mux.HandleFunc("/temporary-to-gone", func(w http.ResponseWriter, r *http.Request) {
		http.Redirect(w, r, "/gone", http.StatusFound)
	})
	mux.HandleFunc("/refused", func(w http.ResponseWriter, r *http.Request) { http.Error(w, "", http.StatusForbidden) })
	mux.HandleFunc("/challenge", func(w http.ResponseWriter, r *http.Request) { w.WriteHeader(http.StatusAccepted) })
	mux.HandleFunc("/loop", func(w http.ResponseWriter, r *http.Request) { http.Redirect(w, r, "/loop", http.StatusFound) })
	srv := httptest.NewServer(mux)
	defer srv.Close()

	want := map[string]sourceState{
		"/ok": sourceOK, "/gone": sourceGone, "/removed": sourceGone, "/moved": sourceMoved, "/slash": sourceOK,
		"/moved-home": sourceGone, "/moved-gone": sourceGone,
		"/temporary": sourceOK, "/temporary-to-gone": sourceGone, "/refused": sourceUnchecked, "/loop": sourceUnchecked,
		"/challenge": sourceUnchecked,
	}
	var urls []string
	for path := range want {
		urls = append(urls, srv.URL+path)
	}
	results := checkSources(context.Background(), sourceClient(), urls, 3)
	for _, r := range results {
		path := strings.TrimPrefix(r.URL, srv.URL)
		if r.State != want[path] {
			t.Errorf("%s: %s (%d %s), want %s", path, r.State, r.Status, r.Err, want[path])
		}
		if path == "/moved" && r.Location != srv.URL+"/elsewhere" {
			t.Errorf("/moved: location %q", r.Location)
		}
	}

	report, failed := sourceReport(results)
	if !failed {
		t.Error("a gone source must fail the check")
	}
	for _, s := range []string{"12 sources: 3 reachable, 5 gone, 1 moved, 3 not checked.", srv.URL + "/moved | moved | now at " + srv.URL + "/elsewhere", "HTTP 403", "moved to the home page"} {
		if !strings.Contains(report, s) {
			t.Errorf("the report lacks %q:\n%s", s, report)
		}
	}
	if _, failed := sourceReport(checkSources(context.Background(), sourceClient(), []string{srv.URL + "/ok", srv.URL + "/refused", srv.URL + "/moved"}, 1)); failed {
		t.Error("a refused check or a page that answers at its new address must not fail the run")
	}
}

// provider-docs --check passes on the repository's page as it is.
func TestProviderDocsCheckPasses(t *testing.T) {
	var out, errOut bytes.Buffer
	if code := providerDocs(repoRoot(t), []string{"--check"}, &out, &errOut); code != 0 {
		t.Fatalf("provider-docs --check = %d: %s", code, errOut.String())
	}
	if code := providerDocs(repoRoot(t), nil, &out, &errOut); code != 2 {
		t.Fatalf("provider-docs without a flag = %d, want 2", code)
	}
}
