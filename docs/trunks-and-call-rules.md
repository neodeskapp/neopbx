# Trunks, numbers and call rules in the console

The console pages for the lines to providers and for how calls find their way. The model behind
them (trunks, DIDs, rules, the emergency route, the engine's dry run) is in
[calling.md](calling.md); the provider templates are in
[provider-templates.md](provider-templates.md).

| Page | Address | Shown with | Changes need |
|---|---|---|---|
| Providers (trunks) | `/admin/lines`, `/admin/lines/providers/<id>` | trunk.view | trunk.edit from a system role |
| Numbers | `/admin/incoming-calls` | number.view | number.edit |
| Outgoing rules | `/admin/lines/outgoing-rules?tab=outbound\|inbound\|blocked` | route.view | route.edit; server records from a system role |
| Emergency | `/admin/lines/emergency` | route.view | route.edit; server records from a system role |
| Settings › Server, calling | `/admin/settings/server#calling-numbers-group` | server.config | server.config |

A department role sees the trunks its departments may use, and the numbers, rules and blocks of
its departments. It changes those of its departments, and only on trunks they may use; the server
answers `trunk_not_assigned` otherwise and the sheet shows that sentence.

## Trunks

The list shows each trunk with its provider product, whether it is on, and its live state, read
from `GET /api/trunks/{id}/status` every 15 seconds: registered, failing with the last error,
reached by address, or "Without Asterisk" on a server that runs without one. Calls up count next to
it.

**Add trunk** opens a sheet in two steps:

1. The provider. The country starts at Germany, whose templates the catalog has most of; a search
   narrows the templates of the chosen country by every word typed. **Generic SIP trunk** is always there.
2. What the provider needs. For a template: its variant when it has more than one (registration,
   by address, ...), the transport it recommends, and only the fields that variant names, labelled
   in the provider's own words (`providers.fields.*`). The template's notes show as hints in the
   language of the provider's documentation. For a generic trunk: every field, by registration or
   by address, with caller ID mode, number format, DTMF mode and codecs.

Phone numbers go in one per line in any written form; the sheet turns them into E.164, names what
is no number, and makes the first one the main number. The server checks the trunk against
Asterisk before it saves it (`trunk_invalid`).

A trunk's page shows what it is, its state with **Test registration**, its numbers, the
departments that may use it with their call limits, and at the end turning it off and deleting
it. Test registration (`POST /api/trunks/{id}/register`) has Asterisk send the REGISTER again over
the control socket; the state below the button follows once the provider answers. Without
Asterisk the server answers 409 and the page says so next to the button. The edit sheet changes
everything but the template.

## Numbers

The numbers from outside (DIDs) with their trunk, department and destination. The search, the
trunk and department filters and the page are in the address (`?q=&trunk=&department=&page=`), so
one department's numbers are a link of their own. **Add numbers** takes one number or a range
(`POST /api/dids/range`, at most 1000 numbers, all or none). Where calls go is picked from the
destinations the person may see (`GET /api/destinations`). That list reads the number space, so a
destination kind a later feature adds (ring group, queue, voicemail) shows up in every picker
once it reserves numbers.

## Call rules

- **Outbound**: the rules in the order the engine tries them, each with what it matches, what it
  does to the number and its trunks in order. The order changes by dragging a rule or with its
  arrow buttons; the buttons keep the keyboard focus on the moved rule and a status line says
  where it went. `PUT /api/outbound-rules/order` takes the ids of every rule the person sees; an
  order made from an old list is refused (`rule_order_stale`) and the list loads again. **Try a
  number** runs the engine's dry run for an extension and a number and shows the decision, the
  rule, and each trunk with the number and caller ID it would send or why it is skipped. The
  number goes without spaces and dashes, as a keypad sends it.
- **Inbound**: rules per DID by caller pattern (`anonymous`, `*`, or digits with a `*` at the
  start or the end), each sending those callers to a destination.
- **Blocked numbers**: numbers and patterns that never ring or that nobody may call, for the server
  or one department. Refused ranges below are E.164 prefixes no call reaches; they belong to the
  server.
- **Emergency calls**: the country's emergency numbers (read-only, from the number plan), the
  server's emergency trunk and caller ID, each department's own, and a dry run. When no trunk that
  is on and calls out would take an emergency call, the tab says so in a plain warning at the top.

## Settings › Calling

The server's country (its number plan reads every number and names the emergency numbers), the
area code local numbers get, how many days the call journal keeps calls, and the extension the
failsafe rings while the server is down. `GET /api/calling/countries` lists the countries with a
number plan.

## Command line and audit

| Route | Command | Audit entry |
|---|---|---|
| `GET /api/destinations` | `neopbx call-rules destinations` | none |
| `POST /api/dids/range` | `neopbx dids create-range` | `did.range_created` |
| `PUT /api/outbound-rules/order` | `neopbx call-rules order-outbound` | `outbound_rule.reordered` |
| `POST /api/trunks/{id}/register` | `neopbx trunks register` | `trunk.registration_sent` |
| `GET /api/calling/countries` | `neopbx emergency countries` | none |

## Tests

```sh
cd neopbx-server
go test -run 'TestDIDRange|TestDestinations|TestOutboundRulesTakeANewOrder|TestRuleOrder|TestTrunkRegister|TestCountries' ./console/
cd ../web-ui
npx vitest run tests/unit/calling
npx playwright test e2e/calling   # against a seeded stack, docs/test-stack.md
```

`TestRealAsteriskSendsARegisterAgain` (`pbx/register_asterisk_test.go`, build tag `asterisk`) runs
with the Asterisk tests and checks that Test registration makes Asterisk send a REGISTER again. The browser tests
use the seed step `calling-pages` (a backup trunk that is on, the rule Mobile numbers, a block of
hidden callers for Sales) and put back what they change.
