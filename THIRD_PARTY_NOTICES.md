# Third-party notices

NeoPBX is under the AGPL-3.0 (see [LICENSE](LICENSE) and [NOTICE.md](NOTICE.md)). The server
binary includes the Go modules and the data listed here. Each licence allows use in an AGPL-3.0
program. The full licence texts ship in each module's source.

## Go modules of neopbx-server

| Module | Licence | Used for |
|---|---|---|
| github.com/coder/websocket | ISC | The server's websockets |
| github.com/jackc/pgx/v5 | MIT | PostgreSQL |
| github.com/jackc/pgpassfile, github.com/jackc/pgservicefile, github.com/jackc/puddle/v2 | MIT | Parts of pgx |
| github.com/prometheus/client_golang, client_model, common, procfs | Apache-2.0 | GET /metrics |
| github.com/beorn7/perks, github.com/cespare/xxhash/v2 | MIT | Parts of the Prometheus client |
| github.com/munnerz/goautoneg | BSD-3-Clause | Part of the Prometheus client |
| google.golang.org/protobuf | BSD-3-Clause | Part of the Prometheus client |
| modernc.org/sqlite, modernc.org/libc, modernc.org/mathutil, modernc.org/memory | BSD-3-Clause | SQLite without cgo |
| github.com/dustin/go-humanize, github.com/mattn/go-isatty, github.com/ncruces/go-strftime | MIT | Parts of modernc.org/sqlite |
| github.com/google/uuid, github.com/remyoudompheng/bigfft | BSD-3-Clause | Parts of modernc.org/sqlite |
| golang.org/x/sync, golang.org/x/sys, golang.org/x/term, golang.org/x/text | BSD-3-Clause | Go's extended packages; x/term reads a token from the terminal without showing it |

## Go modules of the phone farm

The phone farm (`neopbx-server/phonefarm`) is a test harness and is not part of the server binary.

| Module | Licence | Used for |
|---|---|---|
| github.com/emiago/sipgo | BSD-2-Clause | SIP for the virtual phones |
| github.com/icholy/digest | MIT | Digest authentication |
| github.com/gobwas/ws, github.com/gobwas/httphead | MIT | Parts of sipgo |

## Data

| Data | Licence | Where |
|---|---|---|
| Unicode CLDR 48.2 (number, date and plural data) | Unicode License v3 | `neopbx-server/humanize/cldr.json`, `locales.json` |
