package faxprinter

import (
	"bufio"
	"bytes"
	"context"
	"fmt"
	"net"
	"net/http"
	"os"
	"regexp"
	"slices"
	"strings"
	"sync/atomic"
	"time"
)

// CUPS puts the printer into CUPS (Linux and macOS): one queue per
// account, added and removed by IPP over cupsd's local socket, so the
// secret never shows on a command line. cupsd knows the account from the
// socket (PeerCred) and lets members of its admin group add printers
// without a password. The queue:
//
//   - is named NeoPBX_Fax (Linux's print dialogs show the queue's name),
//     NeoPBX_Fax_<account> when another account has that, and shows as
//     "NeoPBX Fax" where dialogs show the description (macOS);
//   - sends to ipp://fax:<secret>@127.0.0.1:<port>/ipp/print, an address
//     CUPS shows to other accounts without the password;
//   - takes jobs from its account only (requesting-user-name-allowed), is
//     never shared, and keeps jobs while the printer is not running
//     (printer-error-policy retry-job);
//   - has cupsd check who prints (printer-op-policy authenticated, from
//     CUPS's own cupsd.conf): without it cupsd believes the account name a
//     client claims, and another account gets in with lp -U;
//   - gets its driver from the printer itself: cupsd builds it on Linux
//     (ppd-name everywhere); on macOS lpadmin does, from the address
//     without the secret.
type CUPS struct {
	// Socket is cupsd's local socket.
	Socket string
	// Darwin says the system is macOS (its admin group and prompt).
	Darwin bool
}

// The CUPS operations.
const (
	cupsGetPrinters      = 0x4002
	cupsAddModifyPrinter = 0x4003
	cupsDeletePrinter    = 0x4004
)

// CUPSSockets are where cupsd's socket is: Debian, Ubuntu, Fedora; macOS.
var CUPSSockets = []string{"/run/cups/cups.sock", "/var/run/cups/cups.sock", "/private/var/run/cupsd", "/var/run/cupsd"}

// FindCUPSSocket finds cupsd's socket: CUPS_SERVER when it names one, as for CUPS's own tools.
func FindCUPSSocket() string {
	exists := func(p string) bool { _, err := os.Stat(p); return err == nil }
	if s := os.Getenv("CUPS_SERVER"); strings.HasPrefix(s, "/") {
		if exists(s) {
			return s
		}
		return ""
	}
	for _, p := range CUPSSockets {
		if exists(p) {
			return p
		}
	}
	return ""
}

// QueueName is the queue of an account whose plain name another account has: letters, digits and underscores.
func QueueName(account string) string {
	safe := regexp.MustCompile(`[^A-Za-z0-9_]`).ReplaceAllString(account, "_")
	if len(safe) > 100 {
		safe = safe[:100]
	}
	if safe == "" {
		safe = "user"
	}
	return "NeoPBX_Fax_" + safe
}

// CUPSDeviceURI is the address CUPS keeps.
func CUPSDeviceURI(r Registration) string {
	return fmt.Sprintf("ipp://fax:%s@127.0.0.1:%d/ipp/print", r.Secret, r.Port)
}

var cupsRequestID atomic.Int32

type cupsAnswer struct {
	status  uint16
	message string
	groups  [][]Attr
}

func (c *CUPS) post(path string, body []byte, auth string) (*http.Response, []byte, error) {
	client := &http.Client{Timeout: time.Minute, Transport: &http.Transport{
		DialContext: func(ctx context.Context, _, _ string) (net.Conn, error) {
			var d net.Dialer
			return d.DialContext(ctx, "unix", c.Socket)
		},
	}}
	req, err := http.NewRequest(http.MethodPost, "http://localhost"+path, bytes.NewReader(body))
	if err != nil {
		return nil, nil, err
	}
	req.Header.Set("Content-Type", "application/ipp")
	if auth != "" {
		req.Header.Set("Authorization", auth)
	}
	res, err := client.Do(req)
	if err != nil {
		return nil, nil, err
	}
	defer res.Body.Close()
	var b bytes.Buffer
	_, err = b.ReadFrom(res.Body)
	return res, b.Bytes(), err
}

// request sends one IPP request; when cupsd asks who is there, the answer
// is the account the socket proves (CUPS's PeerCred). CUPS-Get-Printers
// goes without the account's name: cupsd would leave out every queue the
// account may not print to, the other accounts' fax queues among them.
func (c *CUPS) request(path string, op uint16, user string, operation, printer []Attr) (*cupsAnswer, error) {
	attrs := append([]Attr{aCharset("attributes-charset", "utf-8"), aLang("attributes-natural-language", "en")}, operation...)
	if op != cupsGetPrinters {
		attrs = append(attrs, aName("requesting-user-name", user))
	}
	groups := []Group{{Tag: tagOperation, Attrs: attrs}}
	if len(printer) > 0 {
		groups = append(groups, Group{Tag: tagPrinter, Attrs: printer})
	}
	body := Encode(&Message{Major: 2, Code: op, RequestID: cupsRequestID.Add(1), Groups: groups})
	res, data, err := c.post(path, body, "")
	if err != nil {
		return nil, err
	}
	if res.StatusCode == 401 && strings.Contains(strings.ToLower(res.Header.Get("WWW-Authenticate")), "peercred") {
		res, data, err = c.post(path, body, "PeerCred "+user)
		if err != nil {
			return nil, err
		}
	}
	if res.StatusCode == 401 || res.StatusCode == 403 {
		return &cupsAnswer{status: statusNotAuthorized}, nil
	}
	if res.StatusCode != 200 {
		return nil, fmt.Errorf("cupsd answered HTTP %d", res.StatusCode)
	}
	m, err := Decode(data)
	if err != nil {
		return nil, err
	}
	a := &cupsAnswer{status: m.Code, message: m.Find(tagOperation, "status-message").str()}
	for _, g := range m.Groups {
		if g.Tag == tagPrinter {
			a.groups = append(a.groups, g.Attrs)
		}
	}
	return a, nil
}

// Queue is a fax queue as CUPS shows it, with the accounts it takes jobs from.
type Queue struct {
	Name, Info, DeviceURI string
	Allowed               []string
}

// For reports whether the queue takes jobs from an account.
func (q Queue) For(user string) bool { return slices.Contains(q.Allowed, user) }

// Queues lists the fax queues of every account.
func (c *CUPS) Queues(user string) ([]Queue, error) {
	a, err := c.request("/", cupsGetPrinters, user, []Attr{aKw("requested-attributes", "printer-name", "printer-info", "device-uri", "requesting-user-name-allowed")}, nil)
	if err != nil {
		return nil, err
	}
	var out []Queue
	for _, g := range a.groups {
		find := func(n string) string {
			for _, x := range g {
				if x.Name == n {
					return x.str()
				}
			}
			return ""
		}
		q := Queue{Name: find("printer-name"), Info: find("printer-info"), DeviceURI: find("device-uri")}
		for _, x := range g {
			if x.Name == "requesting-user-name-allowed" {
				for _, v := range x.Values {
					if s, ok := v.(string); ok {
						q.Allowed = append(q.Allowed, s)
					}
				}
			}
		}
		if q.Name == "NeoPBX_Fax" || strings.HasPrefix(q.Name, "NeoPBX_Fax_") {
			out = append(out, q)
		}
	}
	return out, nil
}

func (c *CUPS) refusal(a *cupsAnswer) error {
	switch {
	case a.status <= 0x00ff:
		return nil
	case a.status == 0x0401 || a.status == 0x0402 || a.status == statusNotAuthorized:
		return ErrNeedsAdmin
	}
	if a.message == "" {
		a.message = fmt.Sprintf("IPP status 0x%04x", a.status)
	}
	return fmt.Errorf("faxprinter: %s", a.message)
}

// Pick is NeoPBX_Fax, or NeoPBX_Fax_<account> when another account's
// queue has that name (with a number when that is another's too, as
// accounts a.b and a_b share it): never a name another account's queue has.
func (c *CUPS) Pick(r Registration) string {
	qs, _ := c.Queues(r.User)
	free := func(name string) bool {
		for _, q := range qs {
			if q.Name == name && !q.For(r.User) {
				return false
			}
		}
		return true
	}
	if free("NeoPBX_Fax") {
		return "NeoPBX_Fax"
	}
	name := QueueName(r.User)
	for n := 2; !free(name) && n < 100; n++ {
		name = fmt.Sprintf("%s_%d", QueueName(r.User), n)
	}
	return name
}

// Taken reports whether the account's queue name is another account's queue now.
func (c *CUPS) Taken(r Registration) bool {
	if c.Socket == "" {
		return false
	}
	qs, err := c.Queues(r.User)
	if err != nil {
		return false
	}
	for _, q := range qs {
		if q.Name == r.Queue {
			return !q.For(r.User)
		}
	}
	return false
}

// DisplayName is "NeoPBX Fax", with the account's name when another account has one.
func (c *CUPS) DisplayName(r Registration) string {
	if c.Socket == "" {
		return PrinterName
	}
	qs, _ := c.Queues(r.User)
	for _, q := range qs {
		if q.Name != r.Queue && q.Info == PrinterName {
			return fmt.Sprintf("%s (%s)", PrinterName, r.User)
		}
	}
	return PrinterName
}

// State says whether the account's queue is there with this address.
func (c *CUPS) State(r Registration) (string, error) {
	if c.Socket == "" {
		return "", ErrNoSpooler
	}
	qs, err := c.Queues(r.User)
	if err != nil {
		return "", err
	}
	want := fmt.Sprintf("ipp://127.0.0.1:%d/ipp/print", r.Port)
	for _, q := range qs {
		if q.Name == r.Queue && regexp.MustCompile(`//[^@/]*@`).ReplaceAllString(q.DeviceURI, "//") == want {
			return StateReady, nil
		}
	}
	return StateMissing, nil
}

func (c *CUPS) addModify(r Registration, info string, everywhere bool) error {
	op := []Attr{aURI("printer-uri", "ipp://localhost/printers/"+r.Queue)}
	if everywhere {
		op = append(op, aName("ppd-name", "everywhere"))
	}
	a, err := c.request("/admin/", cupsAddModifyPrinter, r.User, op, []Attr{
		aURI("device-uri", CUPSDeviceURI(r)),
		aText("printer-info", info),
		aText("printer-location", ""),
		aBool("printer-is-accepting-jobs", true),
		aEnum("printer-state", 3),
		aBool("printer-is-shared", false),
		aName("requesting-user-name-allowed", r.User),
		aName("printer-op-policy", "authenticated"),
		aName("printer-error-policy", "retry-job"),
	})
	if err != nil {
		return err
	}
	return c.refusal(a)
}

// Add adds or changes the account's queue.
func (c *CUPS) Add(r Registration) error {
	if c.Socket == "" {
		return ErrNoSpooler
	}
	if r.Queue == "" {
		r.Queue = c.Pick(r)
	}
	info := c.DisplayName(r)
	err := c.addModify(r, info, true)
	if err == nil || err == ErrNeedsAdmin || !strings.Contains(err.Error(), "PPD") {
		return err
	}
	// macOS's cupsd does not build a driver from the printer: lpadmin does,
	// from the address without the secret (the printer tells anyone what it
	// is); then the address with the secret goes in over the socket
	out, errOut, code := run("", 2*time.Minute, "/usr/sbin/lpadmin", "-p", r.Queue,
		"-v", fmt.Sprintf("ipp://127.0.0.1:%d/ipp/print", r.Port), "-m", "everywhere")
	if code != 0 {
		msg := strings.TrimSpace(errOut + out)
		if regexp.MustCompile(`(?i)forbidden|not authorized|authenticat`).MatchString(msg) {
			return ErrNeedsAdmin
		}
		return fmt.Errorf("faxprinter: lpadmin: %s", msg)
	}
	return c.addModify(r, info, false)
}

// AdminGroup is the group whose members cupsd lets manage printers
// (SystemGroup of cups-files.conf), never one that brings sudo with it.
func AdminGroup(conf string, darwin bool) string {
	if darwin {
		return "_lpadmin"
	}
	var groups []string
	sc := bufio.NewScanner(strings.NewReader(conf))
	for sc.Scan() {
		f := strings.Fields(sc.Text())
		if len(f) > 1 && f[0] == "SystemGroup" {
			groups = f[1:]
			break
		}
	}
	var safe []string
	for _, g := range groups {
		switch g {
		case "root", "wheel", "sudo", "admin", "adm":
		default:
			safe = append(safe, g)
		}
	}
	for _, g := range safe {
		if g == "lpadmin" {
			return g
		}
	}
	if len(safe) > 0 {
		return safe[0]
	}
	return "lpadmin"
}

// LinuxJoinScript is what the admin prompt runs as root on Linux: it picks
// CUPS's admin group as AdminGroup does, from cups-files.conf, which only
// root and lp may read on Fedora and RHEL, and adds the account ($1) to it.
func LinuxJoinScript(conf, usermod string) string {
	return strings.Join([]string{
		"set -eu",
		"pick=",
		"groups=$(sed -n 's/^[[:space:]]*SystemGroup[[:space:]][[:space:]]*//p' " + conf + " | head -n 1)",
		"for g in $groups; do",
		"  case \"$g\" in",
		"    root|wheel|sudo|admin|adm) ;;",
		"    lpadmin) pick=lpadmin; break ;;",
		"    *) [ -n \"$pick\" ] || pick=$g ;;",
		"  esac",
		"done",
		"[ -n \"$pick\" ] || pick=lpadmin",
		"exec " + usermod + " -aG \"$pick\" \"$1\"",
	}, "\n")
}

// AddAsAdmin lets the account manage printers through the system's admin
// prompt (pkexec, or macOS's password dialog), then adds the queue.
func (c *CUPS) AddAsAdmin(r Registration) error {
	if !safeName.MatchString(r.User) {
		return fmt.Errorf("faxprinter: an account name the app does not pass to the admin prompt")
	}
	var errOut string
	var code int
	if c.Darwin {
		_, errOut, code = run("", 5*time.Minute, "/usr/bin/osascript", "-e",
			fmt.Sprintf(`do shell script "/usr/sbin/dseditgroup -o edit -a %s -t user %s" with administrator privileges`, r.User, AdminGroup("", true)))
	} else {
		_, errOut, code = run("", 5*time.Minute, "pkexec", "/bin/sh", "-c", LinuxJoinScript("/etc/cups/cups-files.conf", "/usr/sbin/usermod"), "sh", r.User)
	}
	if code == 126 || strings.Contains(errOut, "-128") || strings.Contains(strings.ToLower(errOut), "cancel") {
		return ErrCancelled
	}
	if code != 0 {
		return fmt.Errorf("faxprinter: %s", strings.TrimSpace(errOut))
	}
	return c.Add(r)
}

// RemoveAsAdmin removes the account's queue through the system's admin prompt.
func (c *CUPS) RemoveAsAdmin(r Registration) error {
	if r.Queue == "" {
		return nil
	}
	if !safeName.MatchString(r.Queue) || r.Queue != "NeoPBX_Fax" && !strings.HasPrefix(r.Queue, "NeoPBX_Fax_") {
		return fmt.Errorf("faxprinter: a queue name the app does not pass to the admin prompt")
	}
	if c.Taken(r) {
		return nil
	}
	var errOut string
	var code int
	if c.Darwin {
		_, errOut, code = run("", 5*time.Minute, "/usr/bin/osascript", "-e",
			fmt.Sprintf(`do shell script "/usr/sbin/lpadmin -x %s" with administrator privileges`, r.Queue))
	} else {
		_, errOut, code = run("", 5*time.Minute, "pkexec", "/usr/sbin/lpadmin", "-x", r.Queue)
	}
	if code == 126 || strings.Contains(errOut, "-128") || strings.Contains(strings.ToLower(errOut), "cancel") {
		return ErrCancelled
	}
	if code != 0 {
		return fmt.Errorf("faxprinter: %s", strings.TrimSpace(errOut))
	}
	return nil
}

// Remove removes the account's queue.
func (c *CUPS) Remove(r Registration) error {
	if c.Socket == "" || r.Queue == "" || c.Taken(r) {
		return nil
	}
	a, err := c.request("/admin/", cupsDeletePrinter, r.User, []Attr{aURI("printer-uri", "ipp://localhost/printers/"+r.Queue)}, nil)
	if err != nil {
		return err
	}
	if a.status == statusNotFound {
		return nil
	}
	return c.refusal(a)
}
