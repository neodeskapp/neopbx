# A line's state and its connection test

How the console says what state a line to a provider (a trunk) is in, and what Test connection
tries. Package `lines` (`neopbx-server/lines`) decides both. A trunk's status, the Lines pages and
Admin home read it from there, so they say the same thing. The pages are described in
[trunks-and-call-rules.md](trunks-and-call-rules.md).

## States

| State | Reason | The console says | When |
|---|---|---|---|
| `up` | `registered` | Registered | the provider took the line's sign-in |
| `up` | `reached` | Connected | the line does not sign in and the provider answers Asterisk's checks |
| `down` | `rejected` | Down: the provider refused the sign-in | Asterisk's registration says Rejected and the provider answers Asterisk's checks (user name or password) |
| `down` | `unreachable` | Down: the provider does not answer | the provider is not reached, with or without a sign-in; Asterisk also says Rejected when it gave up on a provider that never answered or whose name does not resolve |
| `down` | `not_registered` | Down: no answer to the sign-in | the registration lapsed and nothing says the provider is unreachable |
| `off` | | Off | the line is turned off; it carries no calls |
| `waiting` | | Waiting for the phone engine | Asterisk has said nothing about the line yet |
| `no_engine` | `engine_off`, `engine_lost` | Not known | the phone engine is off (`NEOPBX_ASTERISK`) or not connected; an old registration is not shown as the line's state |

`since` is when the server first saw the line in its state since it started (the live hub keeps
it); it is null for `off`, `waiting` and `no_engine`. A server restart starts it again. `calls_up`
counts the live calls on the line.

A number whose line is off or carries no incoming calls refuses its calls
(`lines.RefusesIncoming`); `GET /api/incoming-paths` shows that as "line off".

| Route | Permission | Answer |
|---|---|---|
| `GET /api/trunks/states` | trunk.view | the state of every line `GET /api/trunks` lists |
| `GET /api/trunks/{id}/status` | trunk.view | the state with Asterisk's own words and the line's address |
| `POST /api/trunks/{id}/test` | trunk.edit (system role) | the connection test |
| `GET /api/trunks/{id}/history` | trunk.view | when the line went down and came back up, from the event log |

The live events `trunk.state` and `trunk.calls` ([live-events.md](live-events.md)) carry each
change; the pages load the states again on `trunk.state`, `pbx.link` and `resync` and take the
calls from `trunk.calls`. They never ask on a timer.

## Test connection

`POST /api/trunks/{id}/test` names the first thing that failed:

1. The phone engine: `engine_off` or `engine_lost`.
2. The line is on: `line_off`.
3. The provider's address resolves, unless it is an IP address: `address_unknown`.
4. For a line that signs in, Asterisk sends the registration again and the server waits up to
   eight seconds for the provider: `signed_in`, `rejected` or `no_answer`.
5. For a line that does not sign in: `answers`, `no_answer`, or `not_checked` when Asterisk does not
   check the provider (a contact without qualify); only a call shows more then.

Nothing is dialled. The test writes `trunk.connection_tested` to the audit log.

## Emergency calls

`GET /api/emergency` answers `order`, the lines an emergency call of the server's route tries in
the engine's order (`engine.Routing.EmergencyOrder`, the order the engine dials), naming only the
lines the person sees and counting the others in `hidden_lines`, and `gap`
(`lines.EmergencyGap`): `none` when no line is on, `no_trunk_set` when no line is chosen,
`trunk_off` when the chosen one is off or gone. Admin home turns a gap into the attention item
`emergency` (critical for `none`) for people with route.view, once the server has a line at all.
