package realnet

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"strings"
	"time"
)

// IssueTitle is the title of the issue a failing run opens; a run looks
// for an open issue with exactly this title before it opens another.
const IssueTitle = "Real-network smoke test fails"

// GitHub opens, updates and closes the issue of the real-network test.
type GitHub struct {
	Repo  string
	Token string
	// APIURL is GitHub's API; empty is https://api.github.com.
	APIURL string
	HTTP   *http.Client
}

func (g *GitHub) call(ctx context.Context, method, path string, body, out any) error {
	base := g.APIURL
	if base == "" {
		base = "https://api.github.com"
	}
	var rd io.Reader
	if body != nil {
		raw, err := json.Marshal(body)
		if err != nil {
			return err
		}
		rd = bytes.NewReader(raw)
	}
	req, err := http.NewRequestWithContext(ctx, method, strings.TrimRight(base, "/")+path, rd)
	if err != nil {
		return err
	}
	req.Header.Set("Authorization", "Bearer "+g.Token)
	req.Header.Set("Accept", "application/vnd.github+json")
	req.Header.Set("X-GitHub-Api-Version", "2022-11-28")
	req.Header.Set("User-Agent", "neopbx-realnet")
	if body != nil {
		req.Header.Set("Content-Type", "application/json")
	}
	client := g.HTTP
	if client == nil {
		client = &http.Client{Timeout: 30 * time.Second}
	}
	resp, err := client.Do(req)
	if err != nil {
		return fmt.Errorf("GitHub %s %s: %w", method, path, err)
	}
	defer resp.Body.Close()
	raw, _ := io.ReadAll(io.LimitReader(resp.Body, 4<<20))
	if resp.StatusCode >= 300 {
		return fmt.Errorf("GitHub %s %s: HTTP %d", method, path, resp.StatusCode)
	}
	if out != nil {
		return json.Unmarshal(raw, out)
	}
	return nil
}

type ghIssue struct {
	Number      int             `json:"number"`
	Title       string          `json:"title"`
	PullRequest json.RawMessage `json:"pull_request"`
}

// openIssue is the open issue of the test, nil for none.
func (g *GitHub) openIssue(ctx context.Context) (*ghIssue, error) {
	for pageNo := 1; pageNo <= 10; pageNo++ {
		var list []ghIssue
		if err := g.call(ctx, http.MethodGet, fmt.Sprintf("/repos/%s/issues?state=open&per_page=100&page=%d", g.Repo, pageNo), nil, &list); err != nil {
			return nil, err
		}
		for i := range list {
			if list[i].Title == IssueTitle && len(list[i].PullRequest) == 0 {
				return &list[i], nil
			}
		}
		if len(list) < 100 {
			break
		}
	}
	return nil, nil
}

// Report opens or updates the issue for a run that did not pass, and
// closes it with a comment when a run passes again. It returns what it
// did, for the log.
func (g *GitHub) Report(ctx context.Context, r *Result) (string, error) {
	open, err := g.openIssue(ctx)
	if err != nil {
		return "", err
	}
	body := IssueBody(r)
	switch {
	case r.Outcome == Passed && open == nil:
		return "nothing to report", nil
	case r.Outcome == Passed:
		if err := g.call(ctx, http.MethodPost, fmt.Sprintf("/repos/%s/issues/%d/comments", g.Repo, open.Number), map[string]string{"body": body}, nil); err != nil {
			return "", err
		}
		if err := g.call(ctx, http.MethodPatch, fmt.Sprintf("/repos/%s/issues/%d", g.Repo, open.Number), map[string]string{"state": "closed", "state_reason": "completed"}, nil); err != nil {
			return "", err
		}
		return fmt.Sprintf("closed issue #%d", open.Number), nil
	case open != nil:
		if err := g.call(ctx, http.MethodPost, fmt.Sprintf("/repos/%s/issues/%d/comments", g.Repo, open.Number), map[string]string{"body": body}, nil); err != nil {
			return "", err
		}
		return fmt.Sprintf("commented on issue #%d", open.Number), nil
	}
	var made ghIssue
	if err := g.call(ctx, http.MethodPost, fmt.Sprintf("/repos/%s/issues", g.Repo), map[string]string{"title": IssueTitle, "body": body}, &made); err != nil {
		return "", err
	}
	return fmt.Sprintf("opened issue #%d", made.Number), nil
}

// IssueBody is the result for a public issue: the outcome and the checks
// with their details, which hold no login, host or full number (the
// result was scrubbed before it was written).
func IssueBody(r *Result) string {
	var b strings.Builder
	fmt.Fprintf(&b, "The real-network %s of %s ended **%s** (%d of %d test calls today).\n\n", r.Mode, r.StartedAt, r.Outcome, r.CallsToday, r.DailyCap)
	b.WriteString("| Check | Outcome | Detail |\n|---|---|---|\n")
	for _, c := range r.Checks {
		fmt.Fprintf(&b, "| %s | %s | %s |\n", cell(c.Name), c.Outcome, cell(c.Detail))
	}
	for _, a := range r.Attempts {
		fmt.Fprintf(&b, "| caller_id_mode=%s number_format=%s inbound_source=%s | %s | %s |\n", cell(a.CallerIDMode), cell(a.NumberFormat), cell(a.InboundSource), cell(a.Outcome), cell(a.Detail))
	}
	b.WriteString("\nThe result file on the test server has the same; docs/real-network-test.md says how to read it.\n")
	return b.String()
}

// cell keeps a text inside one table cell of Markdown.
func cell(s string) string {
	s = strings.ReplaceAll(s, "|", "/")
	s = strings.ReplaceAll(s, "\n", " ")
	return strings.ReplaceAll(s, "@", "(at)")
}
