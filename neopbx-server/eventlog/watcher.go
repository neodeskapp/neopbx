package eventlog

import (
	"context"
	"strconv"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/certs"
	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/events"
	"github.com/neodeskapp/neopbx/neopbx-server/live"
	"github.com/neodeskapp/neopbx/neopbx-server/logging"
	"github.com/neodeskapp/neopbx/neopbx-server/security"
)

// BackupFailed is the bus event of a failed backup (the backups part
// publishes it with trigger, backup_id and error).
const BackupFailed events.Type = "backup_failed"

// Watcher writes the events of the server's own parts.
type Watcher struct {
	DB  *store.DB
	Bus *events.Bus
	// Certs is the certificate manager, nil without one.
	Certs *certs.Manager
	// Version is the running build.
	Version string
	// Now is the clock; nil is time.Now.
	Now func() time.Time
	// CertEvery is how often the certificates are looked at; zero is a
	// minute.
	CertEvery time.Duration

	trunks    map[string]string
	linked    *bool
	cert      certState
	certKnown bool
}

type certState struct {
	lastSuccess time.Time
	failures    int
	warning     string
}

func (w *Watcher) now() time.Time {
	if w.Now != nil {
		return w.Now()
	}
	return time.Now()
}

func (w *Watcher) write(ctx context.Context, code string, details map[string]string) {
	if err := Write(ctx, w.DB, code, details, w.now()); err != nil && ctx.Err() == nil {
		logging.Logf("eventlog", "WARN: could not write the event %s: %v", code, err)
	}
}

// Run writes the start, follows the bus and the certificates until ctx
// ends, then writes the stop.
func (w *Watcher) Run(ctx context.Context) {
	w.loadTrunks(ctx)
	w.write(ctx, CodeServerStarted, map[string]string{"version": w.Version})
	var sub *events.Subscriber
	if w.Bus != nil {
		sub = w.Bus.SubscribeBuffered("", 512)
		defer w.Bus.Unsubscribe(sub)
	}
	every := w.CertEvery
	if every <= 0 {
		every = time.Minute
	}
	tick := time.NewTicker(every)
	defer tick.Stop()
	w.checkCerts(ctx)
	var ch <-chan events.Event
	if sub != nil {
		ch = sub.Ch
	}
	for {
		select {
		case <-ctx.Done():
			stop, cancel := context.WithTimeout(context.Background(), 5*time.Second)
			w.write(stop, CodeServerStopped, nil)
			cancel()
			return
		case ev := <-ch:
			w.Observe(ctx, ev)
		case <-tick.C:
			w.checkCerts(ctx)
		}
	}
}

// loadTrunks starts from each line's state as the log last wrote it: a
// line that is still down after a restart did not go down again (#876).
func (w *Watcher) loadTrunks(ctx context.Context) {
	w.trunks = map[string]string{}
	marks, err := LastTrunkStates(ctx, w.DB)
	if err != nil {
		if ctx.Err() == nil {
			logging.Logf("eventlog", "WARN: could not read the lines' last states: %v", err)
		}
		return
	}
	for id, m := range marks {
		w.trunks[id] = m.State
	}
}

// Observe writes what a bus event means for the event log.
func (w *Watcher) Observe(ctx context.Context, ev events.Event) {
	if w.trunks == nil {
		w.trunks = map[string]string{}
	}
	switch ev.Type {
	case live.BusType:
		m, ok := ev.Payload.(*live.Message)
		if !ok {
			return
		}
		switch {
		case m.Link != nil:
			if w.linked != nil && *w.linked == m.Link.Connected {
				return
			}
			v := m.Link.Connected
			w.linked = &v
			if v {
				w.write(ctx, CodeAsteriskConnected, nil)
			} else {
				w.write(ctx, CodeAsteriskLost, nil)
			}
		case m.Trunk != nil:
			t := m.Trunk
			if t.State != live.TrunkUp && t.State != live.TrunkDown {
				return
			}
			prev, known := w.trunks[t.ID]
			// Asterisk says Unregistered until the provider first answers
			// the sign-in: right after a line is made and for every line
			// after a start. That is no outage; a provider that never
			// answers turns it into Rejected.
			if !known && t.State == live.TrunkDown && t.Registration == "Unregistered" {
				return
			}
			w.trunks[t.ID] = t.State
			if prev == t.State {
				return
			}
			details := map[string]string{"trunk_id": t.ID, "name": t.Name, "registration": t.Registration}
			// Whether the provider answered Asterisk's checks, so the
			// line's history tells a refused sign-in from a provider that
			// does not answer, as its state does (#877).
			if t.Reachable != nil {
				details["reachable"] = strconv.FormatBool(*t.Reachable)
			}
			if t.State == live.TrunkDown {
				w.write(ctx, CodeTrunkDown, details)
			} else if known {
				w.write(ctx, CodeTrunkUp, details)
			}
		}
	case security.EventAddressBlocked:
		w.write(ctx, CodeAddressBlocked, map[string]string{"address": ev.Data["address"], "reason": ev.Data["source"]})
	case BackupFailed:
		w.write(ctx, CodeBackupFailed, map[string]string{"trigger": ev.Data["trigger"], "backup_id": ev.Data["backup_id"], "error": ev.Data["error"]})
	}
}

// checkCerts writes a renewal, a failed order and a new warning of the
// certificate in use. The first look only notes the state.
func (w *Watcher) checkCerts(ctx context.Context) {
	if w.Certs == nil {
		return
	}
	st := w.Certs.Status()
	now := certState{lastSuccess: st.ACME.LastSuccessAt, failures: st.ACME.Failures, warning: st.Warning}
	if !w.certKnown {
		w.cert, w.certKnown = now, true
		if now.warning != "" {
			w.write(ctx, CodeCertificateWarning, w.certDetails(st))
		}
		return
	}
	prev := w.cert
	w.cert = now
	if now.lastSuccess.After(prev.lastSuccess) {
		w.write(ctx, CodeCertificateRenewed, w.certDetails(st))
	}
	if now.failures > prev.failures {
		d := w.certDetails(st)
		d["error"] = st.ACME.LastErrorCode
		d["failures"] = strconv.Itoa(now.failures)
		w.write(ctx, CodeCertificateFailed, d)
	}
	if now.warning != "" && now.warning != prev.warning {
		w.write(ctx, CodeCertificateWarning, w.certDetails(st))
	}
}

// certDetails names the certificate by the server's public host, or by
// the first name the certificate holds when no public host is set (the
// self-signed certificate of a new server).
func (w *Watcher) certDetails(st certs.Status) map[string]string {
	d := map[string]string{"host": st.PublicHost, "warning": st.Warning, "not_after": ""}
	if st.Active != nil {
		d["not_after"] = httpx.ISOTime(st.Active.NotAfter.UTC())
		if d["host"] == "" && len(st.Active.Names) > 0 {
			d["host"] = st.Active.Names[0]
		}
		if d["host"] == "" {
			d["host"] = st.Active.Subject
		}
	}
	return d
}
