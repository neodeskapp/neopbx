## settings

Server settings: sign-in, sessions and the lockout.

### neopbx settings accounts

Show the sign-in settings: second factor, sessions, lockout, the console's allow list.

Changing them needs a step-up in the browser (Settings, Sign-in), which API tokens cannot do.

```sh
neopbx settings accounts [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/settings/accounts`.

```sh
neopbx settings accounts
neopbx settings accounts --value session_idle_seconds
```
