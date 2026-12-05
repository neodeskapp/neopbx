NeoPBX licensing information
=====================

Copyright (c) 2026 the NeoPBX authors

This program is free software: you can redistribute it and/or modify it under
the terms of the GNU Affero General Public License as published by the Free
Software Foundation, either version 3 of the License, or (at your option) any
later version.

This program is distributed in the hope that it will be useful, but WITHOUT
ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
FOR A PARTICULAR PURPOSE. See the GNU Affero General Public License in
[LICENSE](LICENSE) for more details.

## Code taken from NeoDesk

Parts of NeoPBX are copies of code from NeoDesk
(https://github.com/neodeskapp/neodesk), which is under the AGPL-3.0 too.
NeoDesk is a modified version of BetterDesk by UNITRONIX
(Krzysztof Nienartowicz), Copyright (c) 2025-2026 UNITRONIX.

Every folder that holds copied code has an `UPSTREAM.md` that names the NeoDesk
commit it was copied from and what was changed.

## Asterisk

NeoPBX runs Asterisk (https://www.asterisk.org, GPL-2.0) as a separate program
and talks to it over its network interfaces. Asterisk is not part of the
NeoPBX server binary.

## Go libraries

The server binary contains these libraries. Their licences allow use in an
AGPL-3.0 program.

| Library | Licence |
|---|---|
| github.com/coder/websocket | ISC |

## Go libraries of the phone farm

The phone farm (`neopbx-server/phonefarm`, a test harness) uses these
libraries. All allow use in AGPL-3.0 software.

| Module | Licence |
|---|---|
| github.com/emiago/sipgo | BSD-2-Clause |
| github.com/icholy/digest | MIT |
| github.com/gobwas/ws, github.com/gobwas/httphead, github.com/gobwas/pool | MIT |
| github.com/google/uuid | BSD-3-Clause |
| golang.org/x/sync | BSD-3-Clause |
