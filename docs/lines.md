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

`GET /api/emergency` says what an emergency call does with the engine's own decision
(`engine.Routing.EmergencyTrunks`, which `engine.Decide` and the emergency dry run use), worked out
by `lines.Plan`:

- `routes[0]` is the route of calls without one of their own: the lines in the order the engine
  tries them, the number every line shows (`caller_id`, empty when each line shows its own main
  number) and the gap (`lines.EmergencyGap`): `none` when no line is on, `no_trunk_set` when the
  server's route has no chosen line, `trunk_off` when the chosen one is off or gone.
- Then one route per department that set its own line or number, for the departments the person
  sees with route.view. Its gap is `trunk_off` when its own line is off (`lines.DepartmentGap`).
- `callers` are the extensions and devices whose emergency calls show another number than their
  department's (at most 200, `callers_total` counts them all), in the departments the person sees.

A line the person may not see (`GET /api/trunks` does not list it) keeps its place in a route with
an empty `trunk_id` and is counted in `hidden_lines`. Sites have no emergency route of their own.
The page says the first route as one sentence ("unless" when departments or callers below have
their own), then a sentence per department and the callers behind a disclosure.

Admin home turns the gaps into the attention item `emergency` (`lines.Warning`), once the server
has a line at all: `none` (critical) to everyone with route.view, a gap of the server's route only
to someone with trunk.edit of a system role (the only one who can change it), and
`department_trunk_off` (with the first department's name and the count) to someone with
route.edit in a department whose own line is off.
