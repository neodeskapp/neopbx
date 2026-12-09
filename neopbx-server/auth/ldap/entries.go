package ldap

import (
	"context"
	"fmt"
	"strconv"
	"strings"

	ldapv3 "github.com/go-ldap/ldap/v3"
)

// MaxCandidates caps the entries Candidates reads.
const MaxCandidates = 50

// Candidates are the DNs of the entries that sign in to the account of a
// name. In search mode they are the entries the user filter finds for any
// typed name whose name attribute is that name, and the ones it finds for
// the name itself that have no name attribute; with a direct bind, the
// DN the name makes. ErrDirectory (wrapped) when the directory failed.
func Candidates(ctx context.Context, c Config, d Dialer, username string) ([]string, error) {
	c = c.Defaults()
	username = strings.ToLower(strings.TrimSpace(username))
	if username == "" {
		return nil, nil
	}
	if c.DirectBindDN != "" {
		return []string{strings.ReplaceAll(c.DirectBindDN, "{username}", ldapv3.EscapeDN(username))}, nil
	}
	conn, err := serviceConn(ctx, c, d)
	if err != nil {
		return nil, err
	}
	defer conn.Close()
	var out []string
	add := func(dn string) {
		for _, have := range out {
			if SameDN(have, dn) {
				return
			}
		}
		out = append(out, dn)
	}
	anyone := strings.ReplaceAll(c.UserFilter, "{username}", "*")
	byName := "(&" + anyone + "(" + c.AttrUsername + "=" + ldapv3.EscapeFilter(username) + "))"
	typed := strings.ReplaceAll(c.UserFilter, "{username}", ldapv3.EscapeFilter(username))
	for _, filter := range []string{byName, typed} {
		sr, err := conn.Search(ldapv3.NewSearchRequest(c.BaseDN, ldapv3.ScopeWholeSubtree, ldapv3.NeverDerefAliases,
			MaxCandidates, int(c.Timeout.Seconds()), false, filter, []string{c.AttrUsername}, nil))
		if err != nil && !ldapv3.IsErrorWithCode(err, ldapv3.LDAPResultSizeLimitExceeded) {
			return nil, ended(ctx, fmt.Errorf("%w: search: %w", ErrDirectory, err))
		}
		if sr == nil {
			continue
		}
		for _, e := range sr.Entries {
			// The name the entry signs in as: its name attribute, else
			// the typed one
			if name := accountName(e.GetEqualFoldAttributeValue(c.AttrUsername), username); name == username {
				add(e.DN)
			}
		}
	}
	return out, nil
}

// EntryName is the account name an entry signs in as ("" when it has no
// name attribute, so the typed name counts), and false when the directory
// has no such entry or the user filter never finds it.
func EntryName(ctx context.Context, c Config, d Dialer, dn string) (string, bool, error) {
	c = c.Defaults()
	conn, err := serviceConn(ctx, c, d)
	if err != nil {
		return "", false, err
	}
	defer conn.Close()
	filter := "(objectClass=*)"
	if c.DirectBindDN == "" {
		filter = strings.ReplaceAll(c.UserFilter, "{username}", "*")
	}
	sr, err := conn.Search(ldapv3.NewSearchRequest(dn, ldapv3.ScopeBaseObject, ldapv3.NeverDerefAliases, 1,
		int(c.Timeout.Seconds()), false, filter, []string{c.AttrUsername}, nil))
	if ldapv3.IsErrorWithCode(err, ldapv3.LDAPResultNoSuchObject) || ldapv3.IsErrorWithCode(err, ldapv3.LDAPResultInvalidDNSyntax) {
		return "", false, nil
	}
	if err != nil {
		return "", false, ended(ctx, fmt.Errorf("%w: search: %w", ErrDirectory, err))
	}
	if len(sr.Entries) != 1 {
		return "", false, nil
	}
	return accountName(sr.Entries[0].GetEqualFoldAttributeValue(c.AttrUsername), ""), true, nil
}

// serviceConn connects and binds the service account, where there is one.
func serviceConn(ctx context.Context, c Config, d Dialer) (*ldapv3.Conn, error) {
	conn, err := connect(ctx, c, d)
	if err != nil {
		return nil, ended(ctx, err)
	}
	if c.BindDN != "" {
		if err := conn.Bind(c.BindDN, c.BindPassword); err != nil {
			conn.Close()
			return nil, fmt.Errorf("%w: the service account's bind: %w", ErrDirectory, err)
		}
	}
	return conn, nil
}

// adDisabled is the ACCOUNTDISABLE flag of Active Directory's
// userAccountControl.
const adDisabled = 0x2

// Gone reports, for each DN, whether the entry can no longer sign in: the
// directory has no such entry, the user filter no longer finds it, or
// Active Directory marks it disabled (userAccountControl). It asks over
// one connection. ErrDirectory (wrapped) when the directory failed, so a
// directory that cannot be reached never counts as an answer.
func Gone(ctx context.Context, c Config, d Dialer, dns []string) ([]bool, error) {
	out := make([]bool, len(dns))
	if len(dns) == 0 {
		return out, nil
	}
	c = c.Defaults()
	conn, err := serviceConn(ctx, c, d)
	if err != nil {
		return nil, err
	}
	defer conn.Close()
	filter := "(objectClass=*)"
	if c.DirectBindDN == "" {
		filter = strings.ReplaceAll(c.UserFilter, "{username}", "*")
	}
	for i, dn := range dns {
		if err := ctx.Err(); err != nil {
			return nil, err
		}
		if strings.TrimSpace(dn) == "" {
			out[i] = true
			continue
		}
		sr, err := conn.Search(ldapv3.NewSearchRequest(dn, ldapv3.ScopeBaseObject, ldapv3.NeverDerefAliases, 1,
			int(c.Timeout.Seconds()), false, filter, []string{"userAccountControl"}, nil))
		if ldapv3.IsErrorWithCode(err, ldapv3.LDAPResultNoSuchObject) || ldapv3.IsErrorWithCode(err, ldapv3.LDAPResultInvalidDNSyntax) {
			out[i] = true
			continue
		}
		if err != nil {
			return nil, ended(ctx, fmt.Errorf("%w: search: %w", ErrDirectory, err))
		}
		if len(sr.Entries) != 1 {
			out[i] = true
			continue
		}
		if v := sr.Entries[0].GetEqualFoldAttributeValue("userAccountControl"); v != "" {
			if flags, err := strconv.ParseInt(v, 10, 64); err == nil && flags&adDisabled != 0 {
				out[i] = true
			}
		}
	}
	return out, nil
}
