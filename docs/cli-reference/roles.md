## roles

Built-in and custom roles with their permissions.

### neopbx roles catalog

List every permission with its console section, and the sections.

```sh
neopbx roles catalog [flags]
```

Needs the permission role.view; only reads. Calls `GET /api/permissions`.

```sh
neopbx roles catalog
neopbx roles catalog --value name
```

### neopbx roles create

Add a custom role on a built-in base role.

A custom role has its base role's rank, kind and ceiling, and exactly the permissions given.

```sh
neopbx roles create --key KEY --name NAME --base-role system_admin|manager|group_admin|receptionist|user [flags]
```

| Flag | What it is |
|---|---|
| `--key KEY` | the role's key: lower case letters, digits and underscores (required) |
| `--name NAME` | the role's name for people (required) |
| `--description DESCRIPTION` | what the role is for |
| `--base-role system_admin\|manager\|group_admin\|receptionist\|user` | the built-in role it builds on (required) |
| `--permissions A,B` | its permissions, comma-separated, within the base role's ceiling |

Needs the permission role.edit; changes something, so the token needs read and write access; changes who may do what. Calls `POST /api/roles`.

```sh
neopbx roles create --key shift_lead --name "Shift lead" --base-role receptionist --permissions presence.view,call.control,queue.agents
```

### neopbx roles delete

Delete a custom role nobody holds.

```sh
neopbx roles delete <key> [flags]
```

| Argument | What it is |
|---|---|
| `<key>` | the role's key, from neopbx roles list |

Needs the permission role.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; changes who may do what. Calls `DELETE /api/roles/{key}`.

```sh
neopbx roles delete shift_lead --yes
```

### neopbx roles list

List the built-in and custom roles with their rank and permissions.

neopbx roles show <key> shows one role with its permissions and the ceiling it may hold.

```sh
neopbx roles list [flags]
```

Needs the permission role.view; only reads. Calls `GET /api/roles`.

```sh
neopbx roles list
neopbx roles list --value key
```

### neopbx roles permissions-set

Set a role's permissions, replacing the old set.

Within the role's ceiling. Only the owner and roles above the role's rank may; the owner role is fixed.

```sh
neopbx roles permissions-set <key> --permissions A,B [flags]
```

| Argument | What it is |
|---|---|
| `<key>` | the role's key, from neopbx roles list |

| Flag | What it is |
|---|---|
| `--permissions A,B` | the permissions, comma-separated (see neopbx roles catalog) (required) |

Needs the permission role.edit; changes something, so the token needs read and write access; changes who may do what. Calls `PUT /api/roles/{key}/permissions`.

```sh
neopbx roles permissions-set receptionist --permissions presence.view,status.edit,call.control
```

### neopbx roles show

Show one role: its permissions, its ceiling and how many accounts hold it.

```sh
neopbx roles show <key> [flags]
```

| Argument | What it is |
|---|---|
| `<key>` | the role's key, from neopbx roles list |

Needs the permission role.view; only reads. Calls `GET /api/roles/{key}`.

```sh
neopbx roles show manager
neopbx roles show manager --value permissions
```

### neopbx roles update

Rename a custom role or change its description.

```sh
neopbx roles update <key> --name NAME [flags]
```

| Argument | What it is |
|---|---|
| `<key>` | the role's key, from neopbx roles list |

| Flag | What it is |
|---|---|
| `--name NAME` | the new name (required) |
| `--description DESCRIPTION` | the new description |

Needs the permission role.edit; changes something, so the token needs read and write access; changes who may do what. Calls `PATCH /api/roles/{key}`.

```sh
neopbx roles update shift_lead --name "Shift leader"
```
