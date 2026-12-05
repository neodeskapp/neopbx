// Command sippeer plays the other end of SIP for the real Asterisk test
// (asterisk_test.go, build tag asterisk). The test builds it without cgo and
// runs it in containers on the test's internal networks, because those
// containers cannot reach the host.
//
//	sippeer udp ADDR                     a provider on UDP: answers OPTIONS with
//	                                     200 and INVITE with 486, prints
//	                                     "REQ <request line> <Call-ID>" for every
//	                                     request but OPTIONS and ACK
//	sippeer tls ADDR CERT KEY            a provider on TLS: prints "TLS <version>"
//	                                     after each handshake, "REQ <line>" for
//	                                     the first line read, "TLSERR <error>"
//	                                     for a failed handshake
//	sippeer message TO RURI [USER [PASS]]
//	                                     sends one MESSAGE over UDP with USER in
//	                                     From, answers a digest challenge when
//	                                     PASS is given, prints "STATUS <code>"
//
// It knows just enough SIP for these cases.
package main

import (
	"bufio"
	"crypto/md5"
	"crypto/rand"
	"crypto/tls"
	"encoding/hex"
	"fmt"
	"net"
	"os"
	"strconv"
	"strings"
	"time"
)

func main() {
	if len(os.Args) < 2 {
		fail("usage: sippeer udp|tls|message ...")
	}
	switch os.Args[1] {
	case "udp":
		need(3)
		serveUDP(os.Args[2])
	case "tls":
		need(5)
		serveTLS(os.Args[2], os.Args[3], os.Args[4])
	case "message":
		need(4)
		user, pass := "", ""
		if len(os.Args) >= 5 {
			user = os.Args[4]
		}
		if len(os.Args) >= 6 {
			pass = os.Args[5]
		}
		fmt.Printf("STATUS %d\n", message(os.Args[2], os.Args[3], user, pass))
	default:
		fail("unknown mode " + os.Args[1])
	}
}

func need(n int) {
	if len(os.Args) < n {
		fail("missing arguments")
	}
}

func fail(msg string) {
	fmt.Fprintln(os.Stderr, msg)
	os.Exit(2)
}

func randHex(n int) string {
	b := make([]byte, n)
	_, _ = rand.Read(b)
	return hex.EncodeToString(b)
}

func serveUDP(addr string) {
	ua, err := net.ResolveUDPAddr("udp", addr)
	if err != nil {
		fail(err.Error())
	}
	c, err := net.ListenUDP("udp", ua)
	if err != nil {
		fail(err.Error())
	}
	fmt.Println("READY")
	buf := make([]byte, 65535)
	for {
		n, from, err := c.ReadFromUDP(buf)
		if err != nil {
			fail(err.Error())
		}
		msg := string(buf[:n])
		first, _, _ := strings.Cut(msg, "\r\n")
		switch {
		case strings.HasPrefix(first, "OPTIONS "):
			// The qualify: a contact that does not answer is unreachable,
			// and Asterisk sends no calls to it.
			_, _ = c.WriteToUDP([]byte(answer(msg, "200 OK")), from)
			continue
		case strings.HasPrefix(first, "SIP/2.0 "), strings.HasPrefix(first, "ACK "):
			continue
		case strings.HasPrefix(first, "INVITE "):
			// Busy, so the call ends and its INVITE is not sent again.
			// A retransmission prints its line again.
			_, _ = c.WriteToUDP([]byte(answer(msg, "486 Busy Here")), from)
		}
		fmt.Println("REQ " + first + " " + header(msg, "call-id"))
	}
}

// header returns the value of the first header with the name, "" when
// there is none.
func header(msg, name string) string {
	for _, line := range strings.Split(msg, "\r\n")[1:] {
		if line == "" {
			break
		}
		n, v, ok := strings.Cut(line, ":")
		if ok && strings.EqualFold(strings.TrimSpace(n), name) {
			return strings.TrimSpace(v)
		}
	}
	return ""
}

// answer builds a final answer to a request: Via, From, Call-ID and CSeq
// copied, a tag added to To.
func answer(req, status string) string {
	var b strings.Builder
	b.WriteString("SIP/2.0 " + status + "\r\n")
	for _, line := range strings.Split(req, "\r\n")[1:] {
		if line == "" {
			break
		}
		name, _, _ := strings.Cut(line, ":")
		switch strings.ToLower(strings.TrimSpace(name)) {
		case "via", "v", "from", "f", "call-id", "i", "cseq":
			b.WriteString(line + "\r\n")
		case "to", "t":
			b.WriteString(line + ";tag=" + randHex(4) + "\r\n")
		}
	}
	b.WriteString("Content-Length: 0\r\n\r\n")
	return b.String()
}

func serveTLS(addr, certFile, keyFile string) {
	cert, err := tls.LoadX509KeyPair(certFile, keyFile)
	if err != nil {
		fail(err.Error())
	}
	l, err := tls.Listen("tcp", addr, &tls.Config{Certificates: []tls.Certificate{cert}, MinVersion: tls.VersionTLS10})
	if err != nil {
		fail(err.Error())
	}
	fmt.Println("READY")
	for {
		c, err := l.Accept()
		if err != nil {
			fail(err.Error())
		}
		go func(c net.Conn) {
			defer c.Close()
			tc := c.(*tls.Conn)
			_ = tc.SetDeadline(time.Now().Add(10 * time.Second))
			if err := tc.Handshake(); err != nil {
				fmt.Println("TLSERR " + err.Error())
				return
			}
			fmt.Printf("TLS %x\n", tc.ConnectionState().Version)
			line, err := bufio.NewReader(tc).ReadString('\n')
			if err != nil {
				fmt.Println("CLOSED " + err.Error())
				return
			}
			fmt.Println("REQ " + strings.TrimSpace(line))
		}(c)
	}
}

// message sends a MESSAGE and returns the final status code, 0 when none
// came.
func message(to, ruri, user, pass string) int {
	ra, err := net.ResolveUDPAddr("udp", to)
	if err != nil {
		fail(err.Error())
	}
	c, err := net.ListenUDP("udp", nil)
	if err != nil {
		fail(err.Error())
	}
	defer c.Close()
	local := c.LocalAddr().(*net.UDPAddr)
	// The Via names the address the container has towards Asterisk.
	if probe, err := net.DialUDP("udp", nil, ra); err == nil {
		local = &net.UDPAddr{IP: probe.LocalAddr().(*net.UDPAddr).IP, Port: local.Port}
		probe.Close()
	}
	fromUser := user
	if fromUser == "" {
		fromUser = "peer"
	}
	callID, tag := randHex(8), randHex(4)
	cseq := 0
	send := func(extra string) (int, map[string][]string) {
		cseq++
		var b strings.Builder
		body := "test"
		fmt.Fprintf(&b, "MESSAGE %s SIP/2.0\r\n", ruri)
		fmt.Fprintf(&b, "Via: SIP/2.0/UDP %s;branch=z9hG4bK%s;rport\r\n", local, randHex(8))
		b.WriteString("Max-Forwards: 70\r\n")
		fmt.Fprintf(&b, "From: <sip:%s@%s>;tag=%s\r\n", fromUser, ra, tag)
		fmt.Fprintf(&b, "To: <%s>\r\n", ruri)
		fmt.Fprintf(&b, "Call-ID: %s\r\n", callID)
		fmt.Fprintf(&b, "CSeq: %d MESSAGE\r\n", cseq)
		if extra != "" {
			b.WriteString(extra + "\r\n")
		}
		b.WriteString("Content-Type: text/plain\r\n")
		fmt.Fprintf(&b, "Content-Length: %d\r\n\r\n%s", len(body), body)
		if _, err := c.WriteToUDP([]byte(b.String()), ra); err != nil {
			fail(err.Error())
		}
		deadline := time.Now().Add(5 * time.Second)
		buf := make([]byte, 65535)
		for {
			_ = c.SetReadDeadline(deadline)
			n, _, err := c.ReadFromUDP(buf)
			if err != nil {
				return 0, nil
			}
			code, headers, ok := parseAnswer(string(buf[:n]))
			if !ok || code < 200 {
				continue
			}
			if v := headers["cseq"]; len(v) == 0 || v[0] != fmt.Sprintf("%d MESSAGE", cseq) {
				continue
			}
			return code, headers
		}
	}
	code, headers := send("")
	if code != 401 || pass == "" {
		return code
	}
	var challenge string
	for _, h := range headers["www-authenticate"] {
		l := strings.ToLower(h)
		if !strings.Contains(l, "algorithm=") || strings.Contains(l, "algorithm=md5") {
			challenge = h
			break
		}
	}
	if challenge == "" {
		fail("no MD5 challenge")
	}
	p := digestParams(challenge)
	ha1 := md5hex(user + ":" + p["realm"] + ":" + pass)
	ha2 := md5hex("MESSAGE:" + ruri)
	cnonce, nc := randHex(8), "00000001"
	auth := fmt.Sprintf(`Authorization: Digest username="%s", realm="%s", nonce="%s", uri="%s", algorithm=MD5`,
		user, p["realm"], p["nonce"], ruri)
	if p["qop"] != "" {
		auth += fmt.Sprintf(`, qop=auth, nc=%s, cnonce="%s", response="%s"`, nc, cnonce,
			md5hex(ha1+":"+p["nonce"]+":"+nc+":"+cnonce+":auth:"+ha2))
	} else {
		auth += fmt.Sprintf(`, response="%s"`, md5hex(ha1+":"+p["nonce"]+":"+ha2))
	}
	if p["opaque"] != "" {
		auth += fmt.Sprintf(`, opaque="%s"`, p["opaque"])
	}
	code, _ = send(auth)
	return code
}

func parseAnswer(msg string) (int, map[string][]string, bool) {
	r := bufio.NewReader(strings.NewReader(msg))
	first, err := r.ReadString('\n')
	if err != nil || !strings.HasPrefix(first, "SIP/2.0 ") {
		return 0, nil, false
	}
	f := strings.Fields(first)
	if len(f) < 2 {
		return 0, nil, false
	}
	code, err := strconv.Atoi(f[1])
	if err != nil {
		return 0, nil, false
	}
	headers := map[string][]string{}
	for {
		line, err := r.ReadString('\n')
		line = strings.TrimRight(line, "\r\n")
		if line == "" || err != nil {
			break
		}
		name, value, ok := strings.Cut(line, ":")
		if !ok {
			continue
		}
		key := strings.ToLower(strings.TrimSpace(name))
		headers[key] = append(headers[key], strings.TrimSpace(value))
	}
	return code, headers, true
}

func md5hex(s string) string {
	sum := md5.Sum([]byte(s))
	return hex.EncodeToString(sum[:])
}

// digestParams reads the name="value" pairs of a challenge.
func digestParams(h string) map[string]string {
	out := map[string]string{}
	h = strings.TrimSpace(strings.TrimPrefix(strings.TrimSpace(h), "Digest"))
	for _, part := range strings.Split(h, ",") {
		k, v, ok := strings.Cut(strings.TrimSpace(part), "=")
		if !ok {
			continue
		}
		out[strings.ToLower(k)] = strings.Trim(v, `"`)
	}
	return out
}
