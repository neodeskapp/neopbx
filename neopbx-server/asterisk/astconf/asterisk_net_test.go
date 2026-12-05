//go:build asterisk

package astconf

import (
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/tls"
	"crypto/x509"
	"crypto/x509/pkix"
	"encoding/pem"
	"math/big"
	"net"
	"net/netip"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"testing"
	"time"
)

// testNetwork is a Docker network without a route outside ("--internal").
// The host reaches the containers on it, the containers do not reach the
// host, so the providers and phones of the test run in containers too.
type testNetwork struct {
	name   string
	prefix netip.Prefix
}

// newTestNetwork creates an internal network and removes it when the test
// ends. Docker picks a free private subnet.
func newTestNetwork(t *testing.T, name string, extra ...string) testNetwork {
	t.Helper()
	if out, err := docker(append(append([]string{"network", "create", "--internal"}, extra...), name)...); err != nil {
		t.Fatalf("network create %s: %v\n%s", name, err, out)
	}
	t.Cleanup(func() { _, _ = docker("network", "rm", name) })
	out, err := docker("network", "inspect", "-f", "{{range .IPAM.Config}}{{.Subnet}};{{end}}", name)
	if err != nil {
		t.Fatalf("network inspect %s: %v\n%s", name, err, out)
	}
	for _, part := range strings.Split(strings.TrimSpace(out), ";") {
		if p, err := netip.ParsePrefix(strings.TrimSpace(part)); err == nil && p.Addr().Is4() {
			return testNetwork{name: name, prefix: p}
		}
	}
	t.Fatalf("network %s has no IPv4 subnet: %q", name, out)
	return testNetwork{}
}

// host returns the address n steps after the network's base address.
func (n testNetwork) host(step int) netip.Addr {
	a := n.prefix.Masked().Addr()
	for i := 0; i < step; i++ {
		a = a.Next()
	}
	return a
}

// buildPeer builds testdata/sippeer without cgo, so it runs in any
// container, and returns the folder that holds it.
func buildPeer(t *testing.T) string {
	t.Helper()
	dir := t.TempDir()
	goBin := filepath.Join(runtime.GOROOT(), "bin", "go")
	cmd := exec.Command(goBin, "build", "-o", filepath.Join(dir, "sippeer"), "./testdata/sippeer")
	cmd.Env = append(os.Environ(), "CGO_ENABLED=0", "GOOS=linux")
	if out, err := cmd.CombinedOutput(); err != nil {
		t.Fatalf("build sippeer: %v\n%s", err, out)
	}
	return dir
}

// peer is a container that runs sippeer on one internal network.
type peer struct {
	t    *testing.T
	name string
	ip   netip.Addr
}

// startPeer runs sippeer with args in a new container at ip on the network.
// files, when set, is mounted read-only at /files.
func startPeer(t *testing.T, image, name, peerDir string, n testNetwork, ip netip.Addr, files string, args ...string) *peer {
	t.Helper()
	run := []string{"run", "-d", "--name", name, "--network", n.name, "--ip", ip.String(),
		"--user", "65534:65534", "-v", peerDir + ":/peer:ro"}
	if files != "" {
		run = append(run, "-v", files+":/files:ro")
	}
	run = append(run, "--entrypoint", "/peer/sippeer", image)
	run = append(run, args...)
	// Removed also when it was created but did not start.
	t.Cleanup(func() {
		if t.Failed() {
			logs, _ := docker("logs", "--tail", "50", name)
			t.Logf("peer %s:\n%s", name, logs)
		}
		_, _ = docker("rm", "-f", name)
	})
	if out, err := docker(run...); err != nil {
		t.Fatalf("start peer %s: %v\n%s", name, err, out)
	}
	p := &peer{t: t, name: name, ip: ip}
	if !waitFor(10*time.Second, func() bool { return strings.Contains(p.output(), "READY") }) {
		t.Fatalf("peer %s did not start:\n%s", name, p.output())
	}
	return p
}

// output is everything the peer printed so far.
func (p *peer) output() string {
	out, _ := docker("logs", p.name)
	return out
}

// lines returns the lines the peer printed that start with prefix.
func (p *peer) lines(prefix string) []string {
	var out []string
	for _, l := range strings.Split(p.output(), "\n") {
		if strings.HasPrefix(l, prefix) {
			out = append(out, strings.TrimSpace(l))
		}
	}
	return out
}

// exec runs sippeer inside the peer's container, from its address.
func (p *peer) exec(args ...string) string {
	p.t.Helper()
	out, err := docker(append([]string{"exec", p.name, "/peer/sippeer"}, args...)...)
	if err != nil {
		p.t.Fatalf("sippeer %v: %v\n%s", args, err, out)
	}
	return strings.TrimSpace(out)
}

// testCA is a certificate authority made for one test run.
type testCA struct {
	cert *x509.Certificate
	key  *ecdsa.PrivateKey
	pem  []byte
}

func newTestCA(t *testing.T) testCA {
	t.Helper()
	key, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	tpl := &x509.Certificate{
		SerialNumber:          big.NewInt(2),
		Subject:               pkix.Name{CommonName: "NeoPBX test CA"},
		NotBefore:             time.Now().Add(-time.Hour),
		NotAfter:              time.Now().Add(24 * time.Hour),
		IsCA:                  true,
		BasicConstraintsValid: true,
		KeyUsage:              x509.KeyUsageCertSign | x509.KeyUsageDigitalSignature,
	}
	der, err := x509.CreateCertificate(rand.Reader, tpl, tpl, &key.PublicKey, key)
	if err != nil {
		t.Fatal(err)
	}
	cert, err := x509.ParseCertificate(der)
	if err != nil {
		t.Fatal(err)
	}
	return testCA{cert: cert, key: key, pem: pem.EncodeToMemory(&pem.Block{Type: "CERTIFICATE", Bytes: der})}
}

// writeServerCert writes cert.pem and key.pem into dir: a certificate for
// the IP address signed by the CA, or, with a nil CA, a self-signed one for
// the name.
func writeServerCert(t *testing.T, dir string, ca *testCA, ip netip.Addr, name string) {
	t.Helper()
	key, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	tpl := &x509.Certificate{
		SerialNumber: big.NewInt(time.Now().UnixNano()),
		Subject:      pkix.Name{CommonName: name},
		NotBefore:    time.Now().Add(-time.Hour),
		NotAfter:     time.Now().Add(24 * time.Hour),
		KeyUsage:     x509.KeyUsageDigitalSignature,
		ExtKeyUsage:  []x509.ExtKeyUsage{x509.ExtKeyUsageServerAuth},
	}
	if ip.IsValid() {
		tpl.IPAddresses = []net.IP{ip.AsSlice()}
	} else {
		tpl.DNSNames = []string{name}
	}
	parent, signer := tpl, any(key)
	if ca != nil {
		parent, signer = ca.cert, ca.key
	}
	der, err := x509.CreateCertificate(rand.Reader, tpl, parent, &key.PublicKey, signer)
	if err != nil {
		t.Fatal(err)
	}
	keyDER, err := x509.MarshalECPrivateKey(key)
	if err != nil {
		t.Fatal(err)
	}
	if err := os.MkdirAll(dir, 0o755); err != nil {
		t.Fatal(err)
	}
	for name, b := range map[string][]byte{
		"cert.pem": pem.EncodeToMemory(&pem.Block{Type: "CERTIFICATE", Bytes: der}),
		"key.pem":  pem.EncodeToMemory(&pem.Block{Type: "EC PRIVATE KEY", Bytes: keyDER}),
	} {
		// The peer runs as nobody and reads the key through the mount.
		if err := os.WriteFile(filepath.Join(dir, name), b, 0o644); err != nil {
			t.Fatal(err)
		}
	}
}

// tlsHandshake connects to addr allowing exactly one TLS version and
// returns the handshake's error.
func tlsHandshake(addr string, version uint16) error {
	d := &net.Dialer{Timeout: 5 * time.Second}
	c, err := tls.DialWithDialer(d, "tcp", addr, &tls.Config{
		InsecureSkipVerify: true, // the check is about the version only
		MinVersion:         version,
		MaxVersion:         version,
	})
	if err != nil {
		return err
	}
	return c.Close()
}

// waitFor polls cond until it is true or the time is up.
func waitFor(d time.Duration, cond func() bool) bool {
	end := time.Now().Add(d)
	for time.Now().Before(end) {
		if cond() {
			return true
		}
		time.Sleep(200 * time.Millisecond)
	}
	return cond()
}
