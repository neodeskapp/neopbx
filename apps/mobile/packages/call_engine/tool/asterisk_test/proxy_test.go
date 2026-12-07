package main

import (
	"context"
	"io"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/gobwas/ws"
	"github.com/gobwas/ws/wsutil"
)

func TestSipProxyForwardsAndDropsWebSocket(t *testing.T) {
	upstream := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path == "/api/ping" {
			_, _ = w.Write([]byte("pong"))
			return
		}
		if r.URL.Path == "/ws/sip" {
			conn, _, _, err := ws.UpgradeHTTP(r, w)
			if err != nil {
				return
			}
			defer conn.Close()
			for {
				msg, op, err := wsutil.ReadClientData(conn)
				if err != nil {
					return
				}
				if err := wsutil.WriteServerMessage(conn, op, msg); err != nil {
					return
				}
			}
		}
		http.NotFound(w, r)
	}))
	defer upstream.Close()

	proxy, err := startSipProxy(upstream.URL)
	if err != nil {
		t.Fatalf("startSipProxy: %v", err)
	}
	defer proxy.Close()

	// Normal HTTP passes through untouched.
	resp, err := http.Get(proxy.URL() + "/api/ping")
	if err != nil {
		t.Fatalf("GET /api/ping: %v", err)
	}
	body, _ := io.ReadAll(resp.Body)
	_ = resp.Body.Close()
	if string(body) != "pong" {
		t.Fatalf("expected pong, got %q", string(body))
	}

	wsURL := "ws" + strings.TrimPrefix(proxy.URL(), "http") + "/ws/sip"
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	// Connect over /ws/sip and verify round-trip echo.
	conn1, _, _, err := ws.Dial(ctx, wsURL)
	if err != nil {
		t.Fatalf("ws dial 1: %v", err)
	}
	defer conn1.Close()

	if err := wsutil.WriteClientText(conn1, []byte("hello")); err != nil {
		t.Fatalf("write 1: %v", err)
	}
	echo, err := wsutil.ReadServerText(conn1)
	if err != nil || string(echo) != "hello" {
		t.Fatalf("expected echo hello, got %q (err=%v)", string(echo), err)
	}

	// Dropping active /ws/sip sockets immediately breaks conn1.
	dropped := proxy.DropSipSockets()
	if dropped != 1 {
		t.Fatalf("expected 1 dropped socket, got %d", dropped)
	}
	_ = conn1.SetReadDeadline(time.Now().Add(2 * time.Second))
	if _, err := wsutil.ReadServerText(conn1); err == nil {
		t.Fatal("expected read error on dropped WebSocket")
	}

	// Reconnecting works cleanly after a drop.
	conn2, _, _, err := ws.Dial(ctx, wsURL)
	if err != nil {
		t.Fatalf("ws dial 2: %v", err)
	}
	defer conn2.Close()

	if err := wsutil.WriteClientText(conn2, []byte("again")); err != nil {
		t.Fatalf("write 2: %v", err)
	}
	echo2, err := wsutil.ReadServerText(conn2)
	if err != nil || string(echo2) != "again" {
		t.Fatalf("expected echo again, got %q (err=%v)", string(echo2), err)
	}
}
