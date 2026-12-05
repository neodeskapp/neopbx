## prompt-sets

Prompt sets: recordings admins upload that take the place of the sound packs' prompts.

### neopbx prompt-sets create

Add a prompt set.

```sh
neopbx prompt-sets create --name NAME [flags]
```

| Flag | What it is |
|---|---|
| `--name NAME` | the set's name, unique in its department (required) |
| `--department-id DEPARTMENT_ID` | its department; default the default department |

Needs the permission prompt.edit; changes something, so the token needs read and write access. Calls `POST /api/prompts/sets`.

```sh
neopbx prompt-sets create --name "Christmas"
```

### neopbx prompt-sets delete

Delete a prompt set and its recordings.

The default set stays.

```sh
neopbx prompt-sets delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the prompt set's id, from neopbx prompt-sets list |

Needs the permission prompt.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/prompts/sets/{id}`.

```sh
neopbx prompt-sets delete 2 --yes
```

### neopbx prompt-sets list

List the prompt sets, the default set first.

```sh
neopbx prompt-sets list [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission prompt.view; only reads. Calls `GET /api/prompts/sets`.

```sh
neopbx prompt-sets list
```

### neopbx prompt-sets rename

Rename a prompt set.

```sh
neopbx prompt-sets rename <id> --name NAME [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the prompt set's id, from neopbx prompt-sets list |

| Flag | What it is |
|---|---|
| `--name NAME` | the new name (required) |

Needs the permission prompt.edit; changes something, so the token needs read and write access. Calls `PATCH /api/prompts/sets/{id}`.

```sh
neopbx prompt-sets rename 2 --name "Christmas 2026"
```

### neopbx prompt-sets show

Show one prompt set.

```sh
neopbx prompt-sets show <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the prompt set's id, from neopbx prompt-sets list |

Needs the permission prompt.view; only reads. Calls `GET /api/prompts/sets/{id}`.

```sh
neopbx prompt-sets show 1
```
