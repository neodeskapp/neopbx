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
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission extension.view; only reads. Calls `GET /api/numbers`.

```sh
neopbx numbers list --all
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
