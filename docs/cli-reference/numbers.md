## numbers

The number space: which internal numbers are taken and which are free.

### neopbx numbers free

Suggest free internal numbers.

```sh
neopbx numbers free [flags]
```

| Flag | What it is |
|---|---|
| `--department DEPARTMENT` | the department; the default one when left out |
| `--count N` | how many, 1 to 100 |

Needs the permission extension.view; only reads. Calls `GET /api/numbers/free`.

```sh
neopbx numbers free --count 3
```

### neopbx numbers list

List the taken internal numbers and what owns them.

```sh
neopbx numbers list [flags]
```

| Flag | What it is |
|---|---|
| `--search SEARCH` | only numbers that start with this, or whose owner's name holds it |
| `--kind KIND` | only numbers of this kind, such as extension |
| `--department DEPARTMENT` | only this department's |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission extension.view; only reads. Calls `GET /api/numbers`.

```sh
neopbx numbers list --all
neopbx numbers list --search 2
```

### neopbx numbers show

Say whether an internal number is free and what owns it.

```sh
neopbx numbers show <number> [flags]
```

| Argument | What it is |
|---|---|
| `<number>` | the internal number |

Needs the permission extension.view; only reads. Calls `GET /api/numbers/{number}`.

```sh
neopbx numbers show 210
```

### neopbx numbers space

Show a department's number space: how many numbers are taken and free, and the free runs.

```sh
neopbx numbers space [flags]
```

| Flag | What it is |
|---|---|
| `--department DEPARTMENT` | the department; the default one when left out |

Needs the permission extension.view; only reads. Calls `GET /api/numbers/space`.

```sh
neopbx numbers space
neopbx numbers space --department 3 --json
```
