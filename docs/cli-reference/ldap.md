## ldap

Sign-in with the password of an LDAP directory or Active Directory: its settings and a connection test.

### neopbx ldap change

Change the directory's settings; only the flags given change.

Certificates are verified unless --skip-verify true is given. Rules that give a system role need the owner's token.

```sh
neopbx ldap change [flags]
```

| Flag | What it is |
|---|---|
| `--enabled` | whether people sign in with their directory password |
| `--host HOST` | host name or address of the directory |
| `--port N` | 389 for none and StartTLS, 636 for LDAPS by default |
| `--security none\|starttls\|ldaps` | how the connection is secured |
| `--skip-verify` | turn certificate verification off (not recommended) |
| `--ca-certificate CA_CERTIFICATE` | PEM certificate of an authority the directory's certificate chains to |
| `--bind-dn BIND_DN` | the service account's DN |
| `--bind-password-stdin` | read the bind password from standard input (its first line), so it stays out of the command line |
| `--bind-password-fd N` | read the bind password from the open file descriptor N, 3 or higher (its first line) |
| `--bind-password BIND_PASSWORD` | the service account's password; "" removes it |
| `--base-dn BASE_DN` | where people are searched |
| `--user-filter USER_FILTER` | finds a person; {username} stands for the typed name |
| `--direct-bind-dn DIRECT_BIND_DN` | a DN with {username} bound directly, without a search |
| `--attr-username ATTR_USERNAME` | the attribute of the username |
| `--attr-email ATTR_EMAIL` | the attribute of the e-mail address |
| `--attr-name ATTR_NAME` | the attribute of the display name |
| `--group-base-dn GROUP_BASE_DN` | where groups are searched |
| `--group-filter GROUP_FILTER` | finds a person's groups; {dn} and {username} stand for the person |
| `--attr-group-name ATTR_GROUP_NAME` | the attribute of a group's name |
| `--attr-entry-id ATTR_ENTRY_ID` | the attribute of an entry's unique id; empty finds entryUUID or objectGUID |
| `--hold-back-percent N` | disable nobody when this share of the directory accounts or more looks gone at once, 1 to 100 |
| `--unchecked-alert-hours N` | tell admins of accounts whose entry could not be checked for longer, 1 to 720 |
| `--timeout-seconds N` | connect and request timeout, 1 to 60 |
| `--allowed-networks A,B` | private addresses and networks the server may reach the directory in |
| `--auto-create` | make an account at the first sign-in |
| `--default-department DEFAULT_DEPARTMENT` | the department id of people no rule matches |
| `--default-role DEFAULT_ROLE` | the department role of people no rule matches |
| `--group-map JSON` | rules as JSON: [{"group":"...","role":"...","department_id":"..."}] |

Needs the permission integration.edit; changes something, so the token needs read and write access; changes who may do what. Calls `PATCH /api/settings/ldap`.

```sh
printf '%s' "$BIND" | neopbx ldap change --host dc1.fernhill.example --base-dn 'ou=people,dc=fernhill,dc=example' --bind-dn 'cn=neopbx,ou=service,dc=fernhill,dc=example' --bind-password-stdin --enabled true
```

### neopbx ldap show

Show the directory's settings; the bind password is never shown.

```sh
neopbx ldap show [flags]
```

Needs the permission integration.view; only reads. Calls `GET /api/settings/ldap`.

```sh
neopbx ldap show
neopbx ldap show --value enabled
```

### neopbx ldap test

Connect to the directory, bind the service account and look a person up, without saving anything.

The flags given are tried over the saved settings, so a change can be tested before it is saved.

```sh
neopbx ldap test [flags]
```

| Flag | What it is |
|---|---|
| `--enabled` | whether people sign in with their directory password |
| `--host HOST` | host name or address of the directory |
| `--port N` | 389 for none and StartTLS, 636 for LDAPS by default |
| `--security none\|starttls\|ldaps` | how the connection is secured |
| `--skip-verify` | turn certificate verification off (not recommended) |
| `--ca-certificate CA_CERTIFICATE` | PEM certificate of an authority the directory's certificate chains to |
| `--bind-dn BIND_DN` | the service account's DN |
| `--bind-password-stdin` | read the bind password from standard input (its first line), so it stays out of the command line |
| `--bind-password-fd N` | read the bind password from the open file descriptor N, 3 or higher (its first line) |
| `--bind-password BIND_PASSWORD` | the service account's password; "" removes it |
| `--base-dn BASE_DN` | where people are searched |
| `--user-filter USER_FILTER` | finds a person; {username} stands for the typed name |
| `--direct-bind-dn DIRECT_BIND_DN` | a DN with {username} bound directly, without a search |
| `--attr-username ATTR_USERNAME` | the attribute of the username |
| `--attr-email ATTR_EMAIL` | the attribute of the e-mail address |
| `--attr-name ATTR_NAME` | the attribute of the display name |
| `--group-base-dn GROUP_BASE_DN` | where groups are searched |
| `--group-filter GROUP_FILTER` | finds a person's groups; {dn} and {username} stand for the person |
| `--attr-group-name ATTR_GROUP_NAME` | the attribute of a group's name |
| `--attr-entry-id ATTR_ENTRY_ID` | the attribute of an entry's unique id; empty finds entryUUID or objectGUID |
| `--hold-back-percent N` | disable nobody when this share of the directory accounts or more looks gone at once, 1 to 100 |
| `--unchecked-alert-hours N` | tell admins of accounts whose entry could not be checked for longer, 1 to 720 |
| `--timeout-seconds N` | connect and request timeout, 1 to 60 |
| `--allowed-networks A,B` | private addresses and networks the server may reach the directory in |
| `--auto-create` | make an account at the first sign-in |
| `--default-department DEFAULT_DEPARTMENT` | the department id of people no rule matches |
| `--default-role DEFAULT_ROLE` | the department role of people no rule matches |
| `--group-map JSON` | rules as JSON: [{"group":"...","role":"...","department_id":"..."}] |
| `--username USERNAME` | a person to look up, without a password |

Needs the permission integration.edit; changes something, so the token needs read and write access. Calls `POST /api/settings/ldap/test`.

```sh
neopbx ldap test --username lea
```
