## storage

What the server keeps on disk, how long, and how full the disks are.

### neopbx storage measure

Measure every kind of data now.

```sh
neopbx storage measure [flags]
```

Needs the permission server.config; changes something, so the token needs read and write access. Calls `POST /api/system/storage/measure`.

```sh
neopbx storage measure
```

### neopbx storage set-thresholds

Change when a disk counts as low and as full. Give only what changes.

```sh
neopbx storage set-thresholds [flags]
```

| Flag | What it is |
|---|---|
| `--low N` | free percent below which a disk is low, at most 50 |
| `--full N` | free percent below which a disk is full, below --low |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PUT /api/settings/storage`.

```sh
neopbx storage set-thresholds --low 20 --full 5
```

### neopbx storage show

Show the disks and what each kind of data takes, with its retention.

```sh
neopbx storage show [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/system/storage`.

```sh
neopbx storage show
neopbx storage show --json
```

### neopbx storage thresholds

Show when a disk counts as low and as full.

```sh
neopbx storage thresholds [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/settings/storage`.

```sh
neopbx storage thresholds
```
