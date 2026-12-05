## departments

Departments and their members, with each member's role.

### neopbx departments create

Add a department.

In multi-company mode a department is a company, and number ranges may not overlap.

```sh
neopbx departments create --name NAME [flags]
```

| Flag | What it is |
|---|---|
| `--name NAME` | the department's name (required) |
| `--language LANGUAGE` | the language code for its prompts and mail (de, en) |
| `--time-zone TIME_ZONE` | its time zone (Europe/Berlin) |
| `--published` | true shows it in the directory of other departments |
| `--number-range-start NUMBER_RANGE_START` | the first extension number of its range |
| `--number-range-end NUMBER_RANGE_END` | the last extension number of its range |

Needs the permission department.create; changes something, so the token needs read and write access; changes who may do what. Calls `POST /api/departments`.

```sh
neopbx departments create --name Sales --time-zone Europe/Berlin
neopbx departments create --name Support --number-range-start 300 --number-range-end 399
```

### neopbx departments delete

Delete an empty department.

A department with members, or the default department, is refused.

```sh
neopbx departments delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the department's id, from neopbx departments list |

Needs the permission department.delete; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; changes who may do what. Calls `DELETE /api/departments/{id}`.

```sh
neopbx departments delete 4 --yes
```

### neopbx departments list

List the departments you may see, with their member count.

```sh
neopbx departments list [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission department.view; only reads. Calls `GET /api/departments`.

```sh
neopbx departments list
neopbx departments list --all --value id --value name
```

### neopbx departments member-remove

Take an account out of a department.

An account keeps at least one department.

```sh
neopbx departments member-remove <id> <user_id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the department's id, from neopbx departments list |
| `<user_id>` | the account's id, from neopbx departments members |

Needs the permission department.members; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; changes who may do what. Calls `DELETE /api/departments/{id}/members/{user_id}`.

```sh
neopbx departments member-remove 2 15 --yes
```

### neopbx departments member-set

Add an account to a department, or change its role there.

You may give only roles below your own rank in that department, and you cannot change your own membership. In multi-company mode an account belongs to one department only.

```sh
neopbx departments member-set <id> <user_id> --role ROLE [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the department's id, from neopbx departments list |
| `<user_id>` | the account's id, from neopbx users list |

| Flag | What it is |
|---|---|
| `--role ROLE` | the role in the department: manager, group_admin, receptionist, user or a custom role's key (required) |

Needs the permission department.members; changes something, so the token needs read and write access; changes who may do what. Calls `PUT /api/departments/{id}/members/{user_id}`.

```sh
neopbx departments member-set 2 15 --role manager
```

### neopbx departments members

List a department's members with their role.

```sh
neopbx departments members <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the department's id, from neopbx departments list |

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission department.view; only reads. Calls `GET /api/departments/{id}/members`.

```sh
neopbx departments members 2
neopbx departments members 2 --all --value username
```

### neopbx departments presence

Show who may pick up a department's calls and who else sees its presence.

```sh
neopbx departments presence <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the department's id, from neopbx departments list |

Needs the permission department.view; only reads. Calls `GET /api/departments/{id}/presence`.

```sh
neopbx departments presence 2
```

### neopbx departments set-presence

Change a department's presence rules. Give only what changes.

```sh
neopbx departments set-presence <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the department's id, from neopbx departments list |

| Flag | What it is |
|---|---|
| `--pickup department\|permission` | who may pick up its calls |
| `--shared-with A,B` | ids of the departments that also see its presence |

Needs the permission department.edit; changes something, so the token needs read and write access; changes who may do what. Calls `PATCH /api/departments/{id}/presence`.

```sh
neopbx departments set-presence 2 --pickup permission
neopbx departments set-presence 2 --shared-with 3,4
```

### neopbx departments show

Show one department.

```sh
neopbx departments show <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the department's id, from neopbx departments list |

Needs the permission department.view; only reads. Calls `GET /api/departments/{id}`.

```sh
neopbx departments show 2
```

### neopbx departments update

Change a department. Give only what changes.

```sh
neopbx departments update <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the department's id, from neopbx departments list |

| Flag | What it is |
|---|---|
| `--name NAME` | the department's name |
| `--language LANGUAGE` | the language code for its prompts and mail (de, en) |
| `--time-zone TIME_ZONE` | its time zone (Europe/Berlin) |
| `--published` | true shows it in the directory of other departments |
| `--number-range-start NUMBER_RANGE_START` | the first extension number of its range |
| `--number-range-end NUMBER_RANGE_END` | the last extension number of its range |

Needs the permission department.edit; changes something, so the token needs read and write access; changes who may do what. Calls `PATCH /api/departments/{id}`.

```sh
neopbx departments update 2 --name "Sales north"
neopbx departments update 2 --published false
```
