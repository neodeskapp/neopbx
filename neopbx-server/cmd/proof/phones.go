package main

import (
	"context"
	"crypto/tls"
	"fmt"
	"io"
	"net"
	"net/http"
	"net/url"
	"strings"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/phonefarm"
	"github.com/neodeskapp/neopbx/neopbx-server/provisioning"
)

// A desk phone that fetched its file before the update, and wrong sign-ins
// from the address the phones are at.

const (
	deskMAC   = "00:15:65:aa:bb:01"
	deskAgent = "Yealink SIP-T54W 96.86.0.100 " + deskMAC
)

// deskPhone is the provisioned phone as it was before the update.
type deskPhone struct {
	id, url string
	account string // the lines of its file that sign it in
}

// addDesk adds a desk phone with the shortest window and fetches its file.
func (r *rig) addDesk(ctx context.Context) {
	r.api.do(ctx, "PATCH", "/api/provisioning/settings", obj{"window_seconds": 300, "base_url": "https://" + r.m.ip + ":3377"})
	ext := str(r.api.do(ctx, "POST", "/api/extensions", obj{"number": "205", "name": "Front desk"}), "id")
	id := str(r.api.do(ctx, "POST", "/api/phones", obj{"mac": deskMAC, "model": "yealink-t54w", "new_device": obj{"extension_id": ext}}), "id")
	r.desk = &deskPhone{id: id, url: str(r.api.get(ctx, "/api/phones/"+id+"/provisioning"), "url")}
	hide(r.desk.url)
	var last string
	poll(ctx, time.Minute, func() string { return "the desk phone gets no file: " + last }, func() bool {
		r.desk.account, last = r.fetchDesk(ctx)
		return r.desk.account != ""
	})
	pass("a desk phone fetched its file from its own address")
}

// fetchDesk fetches the phone's file as the phone does and returns the lines
// with its sign-in, or why there is none.
func (r *rig) fetchDesk(ctx context.Context) (account, why string) {
	u, err := url.Parse(r.desk.url)
	must(err)
	if port := u.Port(); port != "" {
		u.Host = net.JoinHostPort(r.m.ip, port)
	} else {
		u.Host = r.m.ip
	}
	status, body := deskGet(ctx, *u, strings.ToLower(strings.ReplaceAll(deskMAC, ":", ""))+".cfg")
	if status == 0 {
		return "", "no answer"
	}
	if status != http.StatusOK {
		return "", fmt.Sprintf("status %d", status)
	}
	// The phone loads the authority of the server's certificate by itself;
	// 1.0.0 has none for it
	_, _ = deskGet(ctx, *u, provisioning.AuthorityFile)
	var lines []string
	for l := range strings.Lines(string(body)) {
		for _, key := range []string{"account.1.user_name", "account.1.auth_name", "account.1.password"} {
			if strings.HasPrefix(strings.TrimSpace(l), key) {
				lines = append(lines, strings.TrimSpace(l))
			}
		}
	}
	if len(lines) != 3 {
		return "", fmt.Sprintf("a file of %d bytes with %d of the 3 lines of its sign-in", len(body), len(lines))
	}
	return strings.Join(lines, "\n"), ""
}

// deskGet fetches one file as the phone; the status is 0 without an answer.
func deskGet(ctx context.Context, u url.URL, file string) (int, []byte) {
	u.Path = strings.TrimSuffix(u.Path, "/") + "/" + file
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, u.String(), nil)
	must(err)
	req.Header.Set("User-Agent", deskAgent)
	c := &http.Client{Timeout: 10 * time.Second, Transport: &http.Transport{DisableKeepAlives: true,
		TLSClientConfig: &tls.Config{InsecureSkipVerify: true}}} //nolint:gosec // the throwaway server's own certificate
	res, err := c.Do(req)
	if err != nil {
		return 0, nil
	}
	defer res.Body.Close()
	body, err := io.ReadAll(io.LimitReader(res.Body, 4<<20))
	must(err)
	return res.StatusCode, body
}

// deskStill fetches the file again from the address of before.
func (r *rig) deskStill(ctx context.Context, proving bool) {
	if r.desk == nil {
		return
	}
	if now := str(r.api.get(ctx, "/api/phones/"+r.desk.id+"/provisioning"), "url"); now != r.desk.url {
		hide(now)
		r.fault(proving, "the desk phone has another address for its file than before")
	}
	account, why := r.fetchDesk(ctx)
	if account != r.desk.account {
		if why == "" {
			why = "another sign-in than before"
		}
		r.fault(proving, "the desk phone does not get its file from the address of before: %s", why)
		return
	}
	pass("the desk phone gets its file from the address of before, with the same sign-in")
}

// afterwards is what one look at the end is enough for.
func (r *rig) afterwards(ctx context.Context) {
	step("the desk phone's file once its window is closed")
	r.api.stepUp(ctx)
	if until := str(r.api.get(ctx, "/api/phones/"+r.desk.id+"/provisioning"), "window_until"); until != "" {
		end, err := time.Parse(time.RFC3339, until)
		must(err)
		// Five minutes when the phone was added, ten when the server asked it to
		// fetch again, as after an update from 1.0.0
		if left := time.Until(end); left > 11*time.Minute {
			fail("the phone's window stays open until %s", until)
		}
		pause(ctx, time.Until(end)+3*time.Second)
	}
	r.api.stepUp(ctx)
	r.deskStill(ctx, true)

	if r.m.container == "" {
		return // the phones are at the server's own address there, which nothing blocks
	}
	step("twelve wrong sign-ins over UDP from the address of the phones")
	p, err := phonefarm.NewPhone(phonefarm.Config{User: r.alice.User(), Password: "not-the-password", Registrar: r.m.ip + ":5060",
		IP: r.m.phoneIP, Transport: phonefarm.UDP, NoRefresh: true})
	must(err)
	defer p.Close()
	for range 12 {
		c, cancel := context.WithTimeout(ctx, 10*time.Second)
		if err := p.Register(c); err == nil {
			fail("a wrong password signs in")
		}
		cancel()
		pause(ctx, 300*time.Millisecond)
	}
	pause(ctx, 5*time.Second)
	r.ringsAtOnce(ctx, true)
	r.register(ctx, r.alice, "Alice")
	r.callInside(ctx)
	r.callOut(ctx)
	r.emergency(ctx)
	pass("the phones at that address sign in and call as before")
}
