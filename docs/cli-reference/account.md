## account

You: the account the token acts as.

### neopbx account show

Show the account the token acts as, with its departments and roles.

The profile, the system role, the memberships and whether a second factor is on. neopbx whoami shows the token itself and what it may do.

```sh
neopbx account show [flags]
```

Needs a signed-in account; only reads. Calls `GET /api/me`.

```sh
neopbx account show
neopbx account show --value username
```
