## phonebook

The personal and the company phonebooks: people and companies outside the phone system.

### neopbx phonebook add

Add an entry to your own or the company phonebook.

Numbers may be written as you dial them; the server stores them in E.164. The company book needs phonebook.edit in the department.

```sh
neopbx phonebook add --scope personal|company --numbers JSON [flags]
```

| Flag | What it is |
|---|---|
| `--scope personal\|company` | the book (required) |
| `--department DEPARTMENT` | the department of a company entry |
| `--first-name FIRST_NAME` | the first name |
| `--last-name LAST_NAME` | the last name |
| `--company COMPANY` | the company |
| `--email EMAIL` | the mail address |
| `--numbers JSON` | the numbers, as JSON: [{"kind":"work","number":"030 23125000"}] (required) |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `POST /api/phonebook`.

```sh
neopbx phonebook add --scope company --company "Fernhill Supplies" --numbers '[{"kind":"work","number":"030 23125200"}]'
```

### neopbx phonebook delete

Delete a phonebook entry.

```sh
neopbx phonebook delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the entry's id, from neopbx phonebook list |

Needs a signed-in account; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/phonebook/{id}`.

```sh
neopbx phonebook delete 12 --yes
```

### neopbx phonebook export

Save a phonebook as CSV or vCard (use --output).

```sh
neopbx phonebook export [flags]
```

| Flag | What it is |
|---|---|
| `--scope personal\|company` | the book (default personal) |
| `--department DEPARTMENT` | only the company entries of this department |
| `--format csv\|vcard` | csv (default) or vcard |

Needs a signed-in account; only reads. Calls `GET /api/phonebook/export`.

```sh
neopbx phonebook export --scope company --format vcard -o phonebook.vcf
```

### neopbx phonebook import

Import a CSV or vCard file into a phonebook.

Up to 1000 entries. Entries that do not check out, or whose number the book has already, are listed with their line and left out.

```sh
neopbx phonebook import --file PATH [flags]
```

| Flag | What it is |
|---|---|
| `--scope personal\|company` | the book (default personal) |
| `--department DEPARTMENT` | the department of the company book |
| `--format csv\|vcard` | the file's format, read from its content without it |
| `--file PATH` | the file to upload |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `POST /api/phonebook/import`.

```sh
neopbx phonebook import --scope company --file contacts.csv
neopbx phonebook import --file contacts.vcf
```

### neopbx phonebook list

List the phonebook entries you see, by name.

Your own entries and the company entries of the departments you see.

```sh
neopbx phonebook list [flags]
```

| Flag | What it is |
|---|---|
| `--scope personal\|company` | only this book |
| `--search SEARCH` | part of a name, the company or digits of a number |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs a signed-in account; only reads. Calls `GET /api/phonebook`.

```sh
neopbx phonebook list --scope company
neopbx phonebook list --search 030 2312
```

### neopbx phonebook lookup

Look up a number from one of your live or recent calls.

```sh
neopbx phonebook lookup --number NUMBER [flags]
```

| Flag | What it is |
|---|---|
| `--number NUMBER` | an internal number, E.164 or a national number (required) |

Needs a signed-in account; only reads. Calls `GET /api/phonebook/lookup`.

```sh
neopbx phonebook lookup --number 030 23125200
```

### neopbx phonebook show

Show one phonebook entry.

```sh
neopbx phonebook show <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the entry's id, from neopbx phonebook list |

Needs a signed-in account; only reads. Calls `GET /api/phonebook/{id}`.

### neopbx phonebook update

Change a phonebook entry. Give only what changes.

--numbers replaces all numbers of the entry.

```sh
neopbx phonebook update <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the entry's id, from neopbx phonebook list |

| Flag | What it is |
|---|---|
| `--first-name FIRST_NAME` | the first name |
| `--last-name LAST_NAME` | the last name |
| `--company COMPANY` | the company |
| `--email EMAIL` | the mail address |
| `--numbers JSON` | all numbers, as JSON: [{"kind":"mobile","number":"+493023125501"}] |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `PATCH /api/phonebook/{id}`.

```sh
neopbx phonebook update 12 --email info@fernhill.example
```
