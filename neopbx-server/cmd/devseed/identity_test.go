package main

import (
	"bytes"
	"context"
	"net"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/auth/ldap"
	"github.com/neodeskapp/neopbx/neopbx-server/console/identity"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store/storetest"
)

func freeAddr(t *testing.T) string {
	t.Helper()
	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer ln.Close()
	return ln.Addr().String()
}

// Without the fake provider the identity step adds settings that are off;
// with it, both point at it, its secrets sealed, and its people sign in.
func TestTheIdentityStepPointsAtTheFakeProvider(t *testing.T) {
	ctx := context.Background()
	off := storetest.Migrated(t)
	if err := mark(ctx, off); err != nil {
		t.Fatal(err)
	}
	if err := seed(ctx, off, testSecret, t.TempDir(), &bytes.Buffer{}); err != nil {
		t.Fatal(err)
	}
	if list, _, _ := identity.ListProviders(ctx, off, 10, 0); len(list) != 1 || list[0].Enabled || list[0].SealedSecret != "" {
		t.Fatalf("providers without the fake provider: %+v", list)
	}

	dir := filepath.Join(t.TempDir(), "secrets")
	idpAddr, ldapAddr := freeAddr(t), freeAddr(t)
	go func() { _ = fakeIdP(dir, idpAddr, ldapAddr, "") }()
	deadline := time.Now().Add(5 * time.Second)
	for {
		if c, err := net.Dial("tcp", ldapAddr); err == nil {
			c.Close()
			break
		}
		if time.Now().After(deadline) {
			t.Fatal("the fake directory did not start")
		}
		time.Sleep(20 * time.Millisecond)
	}
	time.Sleep(100 * time.Millisecond)
	t.Setenv(envIdPURL, "http://"+idpAddr)
	t.Setenv(envLDAPAdr, ldapAddr)
	db := storetest.Migrated(t)
	if err := mark(ctx, db); err != nil {
		t.Fatal(err)
	}
	if err := seed(ctx, db, testSecret, dir, &bytes.Buffer{}); err != nil {
		t.Fatal(err)
	}
	list, _, err := identity.ListProviders(ctx, db, 10, 0)
	if err != nil || len(list) != 1 || !list[0].Enabled || list[0].IssuerURL != "http://"+idpAddr {
		t.Fatalf("providers: %+v %v", list, err)
	}
	if secret := readSecret(t, dir, IdPSecretFile); list[0].SealedSecret == "" || strings.Contains(list[0].SealedSecret, secret) {
		t.Error("the client secret is not sealed")
	}
	d, err := identity.LoadDirectory(ctx, db)
	if err != nil || !d.Enabled {
		t.Fatalf("directory: %+v %v", d, err)
	}
	// The seeded settings sign Lena in at the fake directory
	cfg := ldap.Config{Host: d.Host, Port: d.Port, Security: d.Security, CACertificate: d.CACertificate, BaseDN: d.BaseDN,
		UserFilter: d.UserFilter, AttrUsername: d.AttrUsername, BindDN: d.BindDN, BindPassword: readSecret(t, dir, LDAPPasswordFile)}
	p, err := ldap.Authenticate(ctx, cfg, identity.Dialer(d), "lena.richter", readSecret(t, dir, LDAPPasswordFile))
	if err != nil || p.Username != "lena.richter" {
		t.Errorf("Lena at the fake directory: %+v %v", p, err)
	}
}
