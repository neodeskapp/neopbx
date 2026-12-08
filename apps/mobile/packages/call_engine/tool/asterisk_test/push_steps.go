package main

// Steps of the phone app's push test on the Android emulator
// (docs/mobile.md, "Push"). The chain is real from the caller to the phone
// except for two links:
//
//   - Google's Firebase Cloud Messaging service is pushfake's fake: the
//     real relay code signs in to it and sends it the data message.
//   - The fake's delivery to the phone is this harness: it reads the data
//     message the fake received and hands it to the app the way Google Play
//     services would, through the debug build's test entry (a broadcast only
//     adb's shell may send), after putting the app on the temporary power
//     allowlist as a high priority message does. The emulator has no Play
//     services.
//
// The caller (phone farm), Asterisk, the NeoPBX server, its relay client,
// the relay and the app with its Telecom integration are the real ones.

import (
	"context"
	"crypto/rand"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"log/slog"
	"net"
	"net/http"
	"strings"
	"time"

	"github.com/neodeskapp/neopbx/relay"
	"github.com/neodeskapp/neopbx/relay/pushfake"
)

// pushRig is the relay with the fake Google service behind it.
type pushRig struct {
	google *pushfake.Fake
	url    string
	close  func()
}

// pushWake is one data message the fake Google service received.
type pushWake struct {
	Token    string
	Handle   string
	ServerID string
	Kind     string
}

const pushRegistrationKey = "neopbx-e2e-relay"

// startPushRig serves the relay over HTTPS on listen with the given
// certificate, which the NeoPBX server trusts (SSL_CERT_FILE).
func startPushRig(listen, certFile, keyFile string) (*pushRig, error) {
	google, fcm, stopGoogle, err := pushfake.NewGoogle(nil)
	if err != nil {
		return nil, err
	}
	master := make([]byte, 32)
	if _, err := rand.Read(master); err != nil {
		stopGoogle()
		return nil, err
	}
	r, err := relay.New(relay.Options{MasterKey: master, RegistrationKey: pushRegistrationKey, FCM: fcm,
		Log: slog.New(slog.NewTextHandler(io.Discard, nil))})
	if err != nil {
		stopGoogle()
		return nil, err
	}
	ln, err := net.Listen("tcp", listen)
	if err != nil {
		stopGoogle()
		return nil, err
	}
	hs := &http.Server{Handler: r.Handler(), ReadHeaderTimeout: 10 * time.Second}
	go func() { _ = hs.ServeTLS(ln, certFile, keyFile) }()
	return &pushRig{
		google: google,
		url:    "https://" + ln.Addr().String(),
		close: func() {
			_ = hs.Close()
			stopGoogle()
		},
	}, nil
}

// wakes are the data messages the fake Google service received, in order.
func (p *pushRig) wakes() []pushWake {
	var out []pushWake
	for _, req := range p.google.Requests() {
		var body struct {
			Message struct {
				Token string            `json:"token"`
				Data  map[string]string `json:"data"`
			} `json:"message"`
		}
		if json.Unmarshal(req.Body, &body) != nil {
			continue
		}
		d := body.Message.Data
		out = append(out, pushWake{Token: body.Message.Token, Handle: d["handle"], ServerID: d["server_id"], Kind: d["kind"]})
	}
	return out
}

// waitWake waits for a data message of kind after the first skip ones.
func (p *pushRig) waitWake(ctx context.Context, skip int, kind string) (pushWake, error) {
	for {
		all := p.wakes()
		for _, w := range all[min(skip, len(all)):] {
			if w.Kind == kind {
				return w, nil
			}
		}
		if err := sleepCtx(ctx, 250*time.Millisecond); err != nil {
			return pushWake{}, fmt.Errorf("no %s wake reached the fake Google service: %w", kind, err)
		}
	}
}

// configurePushRelay points the server at the relay and registers it.
func (a *adminClient) configurePushRelay(url string) error {
	var out struct {
		Data struct {
			ServerID string `json:"server_id"`
		} `json:"data"`
	}
	if err := a.doJSON(http.MethodPatch, "/api/settings/push-relay", map[string]any{
		"mode": "own", "url": url, "register": true, "registration_key": pushRegistrationKey,
	}, &out); err != nil {
		return err
	}
	if out.Data.ServerID == "" {
		return errors.New("the relay gave the server no id")
	}
	fmt.Printf("asterisk_test: push relay %s registered\n", url)
	return nil
}

func (a *adminClient) deviceState(deviceID string) string {
	var regs struct {
		Data struct {
			Items []struct {
				DeviceID string `json:"device_id"`
				State    string `json:"state"`
			} `json:"items"`
		} `json:"data"`
	}
	if err := a.getJSON("/api/devices/registrations", &regs); err != nil {
		return "unknown"
	}
	for _, item := range regs.Data.Items {
		if item.DeviceID == deviceID {
			return item.State
		}
	}
	return "absent"
}

func (c *controlServer) addPushSteps(mux *http.ServeMux) {
	mux.HandleFunc("POST /step/push-token", c.pushToken)
	mux.HandleFunc("POST /step/push-ready", c.pushReady)
	mux.HandleFunc("POST /step/push-call", c.pushCall)
	mux.HandleFunc("POST /step/push-message", c.pushMessage)
}

// pushToken gives the running app a push token, as Firebase would on its
// first start (the emulator has none).
func (c *controlServer) pushToken(w http.ResponseWriter, r *http.Request) {
	var in struct {
		Token string `json:"token"`
	}
	_ = json.NewDecoder(r.Body).Decode(&in)
	if _, err := adbShell(r.Context(), "am", "broadcast", "-a", "org.neopbx.app.debug.PUSH_TOKEN",
		"-n", appPackage+"/.DebugPushReceiver", "--es", "token", in.Token); err != nil {
		fail(w, "push-token", err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]bool{"ok": true})
}

// pushReady records the app's calling device once the app registered for push.
func (c *controlServer) pushReady(w http.ResponseWriter, r *http.Request) {
	var in struct {
		DeviceID string `json:"device_id"`
	}
	_ = json.NewDecoder(r.Body).Decode(&in)
	if in.DeviceID == "" {
		fail(w, "push-ready", errors.New("no device id"))
		return
	}
	c.mu.Lock()
	c.appDeviceID = in.DeviceID
	c.mu.Unlock()
	writeJSON(w, http.StatusOK, map[string]bool{"ok": true})
}

// closeApp ends the app's process the way swiping it away does, and waits
// until the server sees its SIP registration gone, so a call wakes it.
func (c *controlServer) closeApp(ctx context.Context) error {
	_ = pressHome(ctx)
	_ = sleepCtx(ctx, time.Second)
	for range 20 {
		_, _ = adbShell(ctx, "am", "kill", appPackage)
		pid, _ := adbShell(ctx, "pidof", appPackage)
		if strings.TrimSpace(pid) == "" {
			break
		}
		// A process with a foreground activity is not killed by am kill.
		_, _ = adbShell(ctx, "run-as", appPackage, "kill", "-9", strings.TrimSpace(pid))
		_ = sleepCtx(ctx, 500*time.Millisecond)
	}
	if pid, _ := adbShell(ctx, "pidof", appPackage); strings.TrimSpace(pid) != "" {
		return fmt.Errorf("the app still runs (pid %s)", strings.TrimSpace(pid))
	}
	adbLog("the app is closed")
	c.mu.Lock()
	device := c.appDeviceID
	c.mu.Unlock()
	for {
		state := c.api.deviceState(device)
		if state != "online" {
			adbLog("the server sees the app's device %s as %s", device, state)
			return nil
		}
		if err := sleepCtx(ctx, 500*time.Millisecond); err != nil {
			return fmt.Errorf("the server still sees the closed app registered: %w", err)
		}
	}
}

// deliver hands one data message to the app as Google Play services would.
func deliver(ctx context.Context, wake pushWake) error {
	// A high priority message puts the app on the temporary power allowlist,
	// which lets it start its call's foreground service from the background.
	if _, err := adbShell(ctx, "cmd", "deviceidle", "tempwhitelist", "-d", "30000", appPackage); err != nil {
		return err
	}
	_, err := adbShell(ctx, "am", "broadcast", "-a", "org.neopbx.app.debug.PUSH", "-n", appPackage+"/.DebugPushReceiver",
		"-f", "0x20", "--es", "handle", wake.Handle, "--es", "server_id", wake.ServerID, "--es", "kind", wake.Kind)
	if err == nil {
		adbLog("delivered the %s wake", wake.Kind)
	}
	return err
}

// screenShows waits until the screen (or the notification shade) shows text.
func screenShows(ctx context.Context, text string, shade bool) error {
	for {
		if shade {
			_, _ = adbShell(ctx, "cmd", "statusbar", "expand-notifications")
			_ = sleepCtx(ctx, 700*time.Millisecond)
		}
		if _, err := adbShell(ctx, "uiautomator", "dump", "/sdcard/neopbx-ui.xml"); err == nil {
			if xml, err := adbShell(ctx, "cat", "/sdcard/neopbx-ui.xml"); err == nil {
				if _, _, ok := findUINode(xml, text); ok {
					return nil
				}
			}
		}
		if err := sleepCtx(ctx, time.Second); err != nil {
			return fmt.Errorf("the screen never showed %q (it shows %q): %w", text, screenTexts(), err)
		}
	}
}

// pushCall closes the app, locks the phone, lets phone B call the app's
// person and checks: the wake reaches the fake Google service, the phone
// rings out loud with the screen on, the caller's name comes from the
// server, Answer over the lock screen connects, and both sides hear each
// other.
func (c *controlServer) pushCall(w http.ResponseWriter, r *http.Request) {
	var in struct {
		Target string `json:"target"`
		Caller string `json:"caller"`
	}
	_ = json.NewDecoder(r.Body).Decode(&in)
	if in.Target == "" {
		in.Target = "200"
	}
	if c.push == nil {
		fail(w, "push-call", errors.New("the harness runs without the push relay"))
		return
	}
	ctx, cancel := context.WithTimeout(r.Context(), 4*time.Minute)
	defer cancel()
	defer func() {
		bg := context.Background()
		collapseShade(bg)
		_, _ = adbShell(bg, "cmd", "audio", "set-ringer-mode", "SILENT")
		_ = screenOn(bg)
	}()

	closeCtx, closeCancel := context.WithTimeout(ctx, 45*time.Second)
	err := c.closeApp(closeCtx)
	closeCancel()
	if err != nil {
		fail(w, "push-call", err)
		return
	}
	if _, err := adbShell(ctx, "cmd", "audio", "set-ringer-mode", "NORMAL"); err != nil {
		fail(w, "push-call", err)
		return
	}
	if err := screenOff(ctx); err != nil {
		fail(w, "push-call", err)
		return
	}
	_ = sleepCtx(ctx, 2*time.Second)

	skip := len(c.push.wakes())
	done := c.dialFromB(in.Target)
	wakeCtx, wakeCancel := context.WithTimeout(ctx, 20*time.Second)
	wake, err := c.push.waitWake(wakeCtx, skip, "incoming_call")
	wakeCancel()
	if err != nil {
		fail(w, "push-call", err)
		return
	}
	adbLog("the relay sent an incoming_call wake to the fake Google service")
	since := time.Now()
	if err := deliver(ctx, wake); err != nil {
		fail(w, "push-call", err)
		return
	}

	ringCtx, ringCancel := context.WithTimeout(ctx, 20*time.Second)
	err = c.speaker.HearsAudio(ringCtx, since, ringBlocks)
	ringCancel()
	if err != nil {
		fail(w, "push-call", fmt.Errorf("the closed app's call does not ring out loud: %w", err))
		return
	}
	adbLog("the closed app's call rings")
	awake := false
	for range 20 {
		if ok, err := screenAwake(ctx); err == nil && ok {
			awake = true
			break
		}
		_ = sleepCtx(ctx, 500*time.Millisecond)
	}
	if !awake {
		fail(w, "push-call", errors.New("the call did not turn the screen on"))
		return
	}
	if in.Caller != "" {
		nameCtx, nameCancel := context.WithTimeout(ctx, 20*time.Second)
		err = screenShows(nameCtx, in.Caller, false)
		nameCancel()
		if err != nil {
			fail(w, "push-call", fmt.Errorf("the caller's name from the server: %w", err))
			return
		}
		adbLog("the call screen names %s", in.Caller)
	}
	tapCtx, tapCancel := context.WithTimeout(ctx, 20*time.Second)
	err = tapLabel(tapCtx, "Answer", false)
	tapCancel()
	if err != nil {
		fail(w, "push-call", err)
		return
	}
	select {
	case err := <-done:
		if err != nil {
			fail(w, "push-call", fmt.Errorf("phone B call not answered: %w", err))
			return
		}
	case <-ctx.Done():
		fail(w, "push-call", fmt.Errorf("phone B call not answered: %w", ctx.Err()))
		return
	}
	c.mu.Lock()
	c.pendingDialDone = nil
	c.mu.Unlock()
	twoCtx, twoCancel := context.WithTimeout(ctx, stepTimeout)
	err = c.checkTwoWay(twoCtx)
	twoCancel()
	if err != nil {
		fail(w, "push-call", fmt.Errorf("answered after a wake: %w", err))
		return
	}
	adbLog("two-way audio after a wake")
	if callB := c.getCallB(); callB != nil {
		hangCtx, hangCancel := context.WithTimeout(ctx, stepTimeout)
		_ = callB.Hangup(hangCtx)
		hangCancel()
		c.mu.Lock()
		c.activeCallB = nil
		c.mu.Unlock()
	}
	writeJSON(w, http.StatusOK, map[string]bool{"ok": true})
}

// pushMessage closes the app, lets another person send the app's person a
// chat message and checks that the wake turns into a notification with the
// message, read from the server after the wake.
func (c *controlServer) pushMessage(w http.ResponseWriter, r *http.Request) {
	var in struct {
		Sender   string `json:"sender"`
		Password string `json:"password"`
		To       string `json:"to"`
		Text     string `json:"text"`
	}
	_ = json.NewDecoder(r.Body).Decode(&in)
	if c.push == nil {
		fail(w, "push-message", errors.New("the harness runs without the push relay"))
		return
	}
	ctx, cancel := context.WithTimeout(r.Context(), 3*time.Minute)
	defer cancel()
	defer collapseShade(context.Background())

	closeCtx, closeCancel := context.WithTimeout(ctx, 45*time.Second)
	err := c.closeApp(closeCtx)
	closeCancel()
	if err != nil {
		fail(w, "push-message", err)
		return
	}
	sender, err := newAdminClient(c.api.base)
	if err != nil {
		fail(w, "push-message", err)
		return
	}
	if err := sender.refreshCSRF(); err == nil {
		err = sender.postJSON("/api/auth/login", map[string]any{"username": in.Sender, "password": in.Password}, nil)
	}
	if err == nil {
		err = sender.refreshCSRF()
	}
	if err != nil {
		fail(w, "push-message", fmt.Errorf("sign in as %s: %w", in.Sender, err))
		return
	}
	var people struct {
		Data struct {
			Items []struct {
				ID       string `json:"id"`
				Username string `json:"username"`
			} `json:"items"`
		} `json:"data"`
	}
	if err := sender.getJSON("/api/chat/people?search="+in.To+"&limit=20", &people); err != nil {
		fail(w, "push-message", err)
		return
	}
	var to string
	for _, p := range people.Data.Items {
		if p.Username == in.To {
			to = p.ID
		}
	}
	if to == "" {
		fail(w, "push-message", fmt.Errorf("no chat person %s", in.To))
		return
	}
	var conv struct {
		Data struct {
			ID string `json:"id"`
		} `json:"data"`
	}
	if err := sender.postJSON("/api/chat/conversations", map[string]any{"kind": "direct", "account_id": to}, &conv); err != nil || conv.Data.ID == "" {
		fail(w, "push-message", fmt.Errorf("direct conversation: %w", err))
		return
	}
	skip := len(c.push.wakes())
	if err := sender.postJSON("/api/chat/conversations/"+conv.Data.ID+"/messages", map[string]any{"body": in.Text}, nil); err != nil {
		fail(w, "push-message", err)
		return
	}
	wakeCtx, wakeCancel := context.WithTimeout(ctx, 20*time.Second)
	wake, err := c.push.waitWake(wakeCtx, skip, "message")
	wakeCancel()
	if err != nil {
		fail(w, "push-message", err)
		return
	}
	if err := deliver(ctx, wake); err != nil {
		fail(w, "push-message", err)
		return
	}
	showCtx, showCancel := context.WithTimeout(ctx, 40*time.Second)
	err = screenShows(showCtx, in.Text, true)
	showCancel()
	if err != nil {
		fail(w, "push-message", fmt.Errorf("the message notification of a closed app: %w", err))
		return
	}
	adbLog("the closed app showed the message")
	writeJSON(w, http.StatusOK, map[string]bool{"ok": true})
}

// screenTexts lists the texts on screen now, for a failure message.
func screenTexts() []string {
	ctx, cancel := context.WithTimeout(context.Background(), 20*time.Second)
	defer cancel()
	if _, err := adbShell(ctx, "uiautomator", "dump", "/sdcard/neopbx-ui.xml"); err != nil {
		return nil
	}
	xml, err := adbShell(ctx, "cat", "/sdcard/neopbx-ui.xml")
	if err != nil {
		return nil
	}
	var out []string
	for _, node := range uiNodeRe.FindAllString(xml, -1) {
		for _, m := range uiAttrRe.FindAllStringSubmatch(node, -1) {
			if (m[1] == "text" || m[1] == "content-desc") && strings.TrimSpace(m[2]) != "" {
				out = append(out, m[2])
			}
		}
	}
	return out
}
