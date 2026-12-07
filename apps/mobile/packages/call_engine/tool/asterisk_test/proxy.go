package main

import (
	"context"
	"net"
	"net/http"
	"net/http/httputil"
	"net/url"
	"strings"
	"sync"
	"time"
)

// sipProxy forwards HTTP and WebSocket traffic to the NeoPBX server while
// tracking live /ws/sip upstream connections so tests can drop the active
// SIP WebSocket mid-call without disturbing subsequent reconnects.
type sipProxy struct {
	target *url.URL
	server *http.Server
	url    string

	mu      sync.Mutex
	wsConns map[*trackedConn]struct{}
}

func startSipProxy(targetURL string) (*sipProxy, error) {
	u, err := url.Parse(targetURL)
	if err != nil {
		return nil, err
	}

	p := &sipProxy{
		target:  u,
		wsConns: make(map[*trackedConn]struct{}),
	}

	httpProxy := &httputil.ReverseProxy{
		Rewrite: func(pr *httputil.ProxyRequest) {
			pr.SetURL(u)
			pr.Out.Host = u.Host
			if pr.In.Header.Get("Origin") != "" {
				pr.Out.Header.Set("Origin", u.Scheme+"://"+u.Host)
			}
		},
	}

	dialer := &net.Dialer{Timeout: 10 * time.Second, KeepAlive: 30 * time.Second}
	wsTransport := &http.Transport{
		DisableKeepAlives: true,
		DialContext: func(ctx context.Context, network, addr string) (net.Conn, error) {
			raw, err := dialer.DialContext(ctx, network, addr)
			if err != nil {
				return nil, err
			}
			tc := &trackedConn{Conn: raw, proxy: p}
			p.track(tc)
			return tc, nil
		},
	}
	wsProxy := &httputil.ReverseProxy{
		Transport: wsTransport,
		Rewrite: func(pr *httputil.ProxyRequest) {
			pr.SetURL(u)
			pr.Out.Host = u.Host
			if pr.In.Header.Get("Origin") != "" {
				pr.Out.Header.Set("Origin", u.Scheme+"://"+u.Host)
			}
		},
	}

	handler := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path == "/ws/sip" || strings.EqualFold(r.Header.Get("Upgrade"), "websocket") {
			wsProxy.ServeHTTP(w, r)
			return
		}
		httpProxy.ServeHTTP(w, r)
	})

	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		return nil, err
	}
	p.url = "http://" + ln.Addr().String()
	p.server = &http.Server{Handler: handler, ReadHeaderTimeout: 10 * time.Second}
	go func() { _ = p.server.Serve(ln) }()
	return p, nil
}

func (p *sipProxy) URL() string {
	return p.url
}

func (p *sipProxy) Close() {
	p.DropSipSockets()
	if p.server != nil {
		_ = p.server.Close()
	}
}

func (p *sipProxy) track(c *trackedConn) {
	p.mu.Lock()
	p.wsConns[c] = struct{}{}
	p.mu.Unlock()
}

func (p *sipProxy) untrack(c *trackedConn) {
	p.mu.Lock()
	delete(p.wsConns, c)
	p.mu.Unlock()
}

// DropSipSockets forcibly closes all currently active proxied WebSocket
// connections and returns how many sockets were dropped.
func (p *sipProxy) DropSipSockets() int {
	p.mu.Lock()
	conns := make([]*trackedConn, 0, len(p.wsConns))
	for c := range p.wsConns {
		conns = append(conns, c)
		delete(p.wsConns, c)
	}
	p.mu.Unlock()
	for _, c := range conns {
		_ = c.Conn.Close()
	}
	return len(conns)
}

type trackedConn struct {
	net.Conn
	proxy *sipProxy
	once  sync.Once
}

func (c *trackedConn) Close() error {
	c.once.Do(func() {
		c.proxy.untrack(c)
	})
	return c.Conn.Close()
}
