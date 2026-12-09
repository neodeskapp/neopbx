# SIP provider templates

The `providers` package embeds product templates. `List("DE")` returns the German
catalog in ID order. `List("")` returns the whole catalog. `Get(id)` looks up a
product by its unique ID. Each call returns its own copy.

The package exposes the catalog and converts account inputs to the fields in
`astconf.Trunk` and the engine's `Profile`. Conversion also returns the
documented settings that still cannot be applied. Trunks are made from the
catalog through `POST /api/trunks` (docs/calling.md) and the console's Add trunk
sheet (docs/trunks-and-call-rules.md).

## File format

Each product occupies `neopbx-server/providers/templates/<country>/<id>.json`.
Use a lowercase directory such as `de` and the uppercase ISO 3166-1 alpha-2
code `DE` inside the file. The
[JSON Schema](../neopbx-server/providers/template.schema.json) describes format
1. The loader also checks rules that depend on multiple fields, such as whether
the recommended transport is offered and whether a citation names a source.

| Product field | Meaning |
|---|---|
| `format` | Schema version. Use `1`. |
| `id`, `country` | A stable, globally unique product ID and the country where the provider sells this setup. IDs use lowercase letters, digits and hyphens. |
| `provider`, `product` | The provider and product names an administrator sees. |
| `sources` | Public provider documentation. Each entry has a `url` and the `read_date` in YYYY-MM-DD format. |
| `variants` | Connection choices for this product. The first is the default. Each variant has its own `id`, settings and citations. |

| Variant field | Meaning |
|---|---|
| `mode` | `register` uses SIP registration. `address` uses a known peer. |
| `registrar`, `peer` | Service address for the matching mode. Set a published `host` or name the administrator's `input` field. `dns` values are `address` for direct address records, `srv`, `naptr_srv` for NAPTR then SRV, and `via_proxy` when the service name is a SIP domain reached through the outbound proxy. |
| `outbound_proxy` | A separate signaling destination, using the same address fields. |
| `match` | Additional inbound peers. Each entry is a hostname, IP address or CIDR range. |
| `transports` | One entry per offered `protocol` (`udp`, `tcp`, `tls`). `port` and `alternate_ports` describe the service ports. `host` can override the service host. `proxy_port` is the proxy port. `use_outbound_proxy` can turn off the shared proxy for one transport. `scheme` records a SIP URI scheme when specified. |
| `transports[].srtp` | Media encryption for that transport. `mode` is `none`, `optional` or `required`. Set `keying` to `sdes` when the provider specifies SDES. |
| `recommended_transport` | The provider's preferred transport for this variant, when published. |
| `auth` | Bindings for `username`, `auth_username`, `from_user`, `from_domain`, `contact_user`, `client_domain` and `server_user`. The client domain goes in the REGISTER identity and the server user goes in the REGISTER Request-URI. `client_port` sets an explicit port in the REGISTER identity. `realm` is the documented digest realm. |
| `caller_id` | Entries identify the `header` (`from`, `pai` or `ppi`), its accepted number `formats`, optional `purpose` (display, network or either) and optional `use` (required, preferred or accepted). |
| `clir` | Outbound caller ID suppression. `privacy` is the Privacy header value. `anonymous_from` says whether the From URI is anonymous. `notes` carries conditions in plain words. |
| `inbound` | Where the provider delivers the called number. Set `source` to `request_uri`, `to` or `header`. Set `header` to the SIP header name when using that source. `format` describes its number format. |
| `dial_formats` | Accepted number formats for regular outbound destinations. List emergency or service short codes separately. |
| `emergency` | Published `numbers`, whether location or registration is required, and `notes` about location, callback identity or dialing. |
| `media` | Asterisk-style `codecs` in the provider's order. `codec_order` is `preferred` for an explicit preference or `listed` for a published list without a stated preference. `g722`, `opus` and `t38` are capabilities. `dtmf` is the PJSIP mode. RFC 2833 and RFC 4733 RTP telephone events use `rfc4733`. |
| `registration` | REGISTER method (`rfc3261` or `rfc6140`), requested `expiry_seconds`, and documented `min_seconds` and `max_seconds`. |
| `keep_alive` | `method` is `options` for SIP OPTIONS, `crlf`, `stun` or `none`. Use `seconds` for a stated interval and `min_seconds` for a lower bound. |
| `session_timers` | Asterisk's SIP session timer `mode`, minimum `min_seconds` and requested `interval_seconds`. |
| `limits` | `multiple_registrations` and `multiple_channels` say whether the account can have more than one. `max_registrations` and `max_channels` hold published caps. Use `notes` for plan-dependent limits and exceptions. |
| `nat` | `force_rport`, `rewrite_contact`, `symmetric_rtp` and plain-language `notes`. |
| `quirks` | Short sentences about settings that need more context. |
| `fields` | The account inputs. Each entry has a field `id`, a translation `label_key` and a `required` flag. The IDs are `login`, `auth_login`, `password`, `numbers`, `domain`, `host` and `proxy`. |
| `citations` | Maps variant-relative JSON paths to one or more URLs from `sources`. A path can cover a whole group when its sources support every value in that group. Use individual paths when different values come from different sources. The variant ID, field definitions, citations and unknown list are catalog metadata. |
| `unknown` | Variant-relative paths for omitted settings that the sources did not establish. For example, `/media/opus` means the sources did not establish Opus support. An explicit `false` records a documented negative. |

A binding sets exactly one of `input` and `literal`. The inputs for SIP users
are `login`, `auth_login` and `primary_number`. Domain bindings use `domain`
or `service_host`. The service host comes from the chosen registrar or peer
and any transport override. The primary number is the first entered number. Its
binding can set `format` to `e164` (leading `+`), `e164_no_plus` (country code
without `+`) or `international_00` (international access prefix `00`). Other
number format fields also accept `national` (including the national prefix)
and `subscriber` (local number without the area code).

## Add a product

1. Read the provider's specification or official setup guide. Check that the
   page names the product and connection mode.
2. Copy the shape of an existing variant. Use the actual provider data and
   cite it. Use an input binding for a setting the provider assigns per
   account. Leave out settings the sources do not publish and list their paths
   in `unknown`. Keep credentials and assigned phone numbers out of the file.
3. Save the file in the corresponding country directory. Set stable product
   and variant IDs and label keys for the required account inputs.
4. From `neopbx-server`, run `go test ./providers` and `go vet ./providers`.
   Every embedded file goes through the schema and the catalog checks. The
   conversion tests use example values and check each variant and transport
   with `astconf.Validate`.

## Products in the catalog

Each template file contains its technical sources and the date they were read. This list is
generated from the templates (`go run ./cmd/repotool provider-docs --write` in `neopbx-server`);
the providers package's tests fail when it is not what the templates say.

<!-- catalogue: generated by `go run ./cmd/repotool provider-docs --write`, do not edit -->

### Germany

16 products of 9 providers.

| Provider | Product | Template | How it connects | Also found as |
|---|---|---|---|---|
| 1&1 Versatel | 1&1 Voice SIP | [`1und1-versatel-voice-sip`](../neopbx-server/providers/templates/de/1und1-versatel-voice-sip.json) | `registration` registers over UDP, TCP, TLS with SRTP |  |
| Deutsche Telekom | CompanyFlex SIP-Trunk | [`telekom-companyflex`](../neopbx-server/providers/templates/de/telekom-companyflex.json) | `registration` registers over TLS with SRTP, TCP |  |
| Deutsche Telekom | DeutschlandLAN SIP-Trunk | [`telekom-deutschlandlan`](../neopbx-server/providers/templates/de/telekom-deutschlandlan.json) | `registration` registers over TLS with SRTP, TCP; `bulk-registration` registers over TLS with SRTP, TCP; `fixed-ip` by address over TLS with SRTP, TCP |  |
| Deutsche Telekom | IP-based fixed line | [`telekom-ip-line`](../neopbx-server/providers/templates/de/telekom-ip-line.json) | `digest` registers over UDP |  |
| easybell | SIP-Trunk | [`easybell-sip-trunk`](../neopbx-server/providers/templates/de/easybell-sip-trunk.json) | `registration` registers over UDP, TCP, TLS with SRTP; `separate-auth` registers over UDP, TCP, TLS with SRTP |  |
| fonial | SIP-Trunking | [`fonial-trunking`](../neopbx-server/providers/templates/de/fonial-trunking.json) | `registration` registers over UDP |  |
| M-net | SIP-Trunk Basic | [`mnet-sip-trunk-basic`](../neopbx-server/providers/templates/de/mnet-sip-trunk-basic.json) | `registration` registers over UDP, TCP, TLS with SRTP |  |
| M-net | SIP-Trunk Premium | [`mnet-sip-trunk-premium`](../neopbx-server/providers/templates/de/mnet-sip-trunk-premium.json) | `registration` registers over UDP, TCP, TLS with SRTP |  |
| Placetel | SIP-Trunking | [`placetel-sip-trunking`](../neopbx-server/providers/templates/de/placetel-sip-trunking.json) | `registration` registers over UDP |  |
| Plusnet | IPfonie Basic | [`plusnet-ipfonie-basic`](../neopbx-server/providers/templates/de/plusnet-ipfonie-basic.json) | `registration` registers over UDP |  |
| Plusnet | IPfonie Extended | [`plusnet-ipfonie-extended`](../neopbx-server/providers/templates/de/plusnet-ipfonie-extended.json) | `ipfonie-domain` registers over UDP |  |
| Plusnet | IPfonie Extended Connect | [`plusnet-ipfonie-extended-connect`](../neopbx-server/providers/templates/de/plusnet-ipfonie-extended-connect.json) | `registration` registers over UDP, TCP; `registration-tls` registers over TLS with SRTP; `fixed-ip` by address over TCP |  |
| sipgate | Cloud phone system SIP device | [`sipgate-cloud-phone`](../neopbx-server/providers/templates/de/sipgate-cloud-phone.json) | `sip-device` registers over TLS with SRTP, TCP, UDP |  |
| sipgate | trunking | [`sipgate-trunking`](../neopbx-server/providers/templates/de/sipgate-trunking.json) | `tls` registers over TLS with SRTP; `udp` registers over UDP |  |
| Vodafone | Anlagen-Anschluss Plus | [`vodafone-anlagen-anschluss-plus`](../neopbx-server/providers/templates/de/vodafone-anlagen-anschluss-plus.json) | `registration` registers over TCP, UDP |  |
| Vodafone | IP Anlagen-Anschluss | [`vodafone-ip-anlagen-anschluss`](../neopbx-server/providers/templates/de/vodafone-ip-anlagen-anschluss.json) | `registration` registers over TCP, UDP, TLS with SRTP; `fixed-ip` by address over TCP, UDP, TLS with SRTP |  |

<!-- catalogue: end -->

## Products without a template

| Provider or product | What the public material establishes |
|---|---|
| Plusnet IPfonie Extended on `sip.plusnet.de` | The compatibility list names `sip.plusnet.de` as the counterpart of `sip.qsc.de`. Neither it nor the installation guide says that IPfonie Extended accounts register there, so the template uses only `sip.ipfonie.de`. [Compatibility list](https://www.plusnet.de/go/ipfonieextended.tk.anlagenliste) |
| Plusnet's new SIP-Trunk and IPfonie Extended Link | The newer product page describes encryption but gives no public end-to-end SIP setup. The legacy Extended Link is a separate fixed-IP product. The compatibility list names peers but does not give a complete configuration profile. [SIP-Trunk](https://www.plusnet.de/telefonie/sip-trunk), [Compatibility list](https://www.plusnet.de/go/ipfonieextended.tk.anlagenliste) |
| Deutsche Telekom line-based anonymous authentication | The fixed-line help describes this option with an empty password on eligible Telekom access lines. The current trunk model requires a password to register. [SIP client setup](https://www.telekom.de/hilfe/internet-telefonie/telefonie/voice-over-ip-sip-client) |
| 1&1 Versatel TK-Anlagenanschlüsse | The Voice SIP setup guide covers the registration product. The broader TK-Anlagenanschlüsse page does not provide equivalent connection settings for its other products. [TK-Anlagenanschlüsse](https://www.1und1.net/internet-telefonie/tk-anlagen-anschluesse) |
| O2 Business All-IP Voice SIP | The product page describes the connection and scalable channels. It gives no registrar or peer setup, authentication mapping or codec profile for the business trunk. [Business Voice SIP](https://www.o2business.de/internet-vernetzung/festnetz-internet/all-ip/voice/voice-sip/) |
| dus.net DUStel business flex | The SIP guide gives transport and registration settings. The product page names G.722 and G.711 without specifying the G.711 variant. The DDI description does not identify the SIP header or URI that carries the called number. [SIP settings](https://www.dus.net/de/sip), [DUStel business flex](https://www.dus.net/de/sip-trunk) |
| peoplefone Germany | The product page describes registration and IP peering. The detailed German setup guide returned HTTP 403. The product page does not supply the registrar, peer and media configuration. [SIP-Trunk](https://www.peoplefone.com/de-de/sip-trunk), [German support guide](https://support.peoplefone.com/deu/peoplefone-sip-trunk/) |
| HFO / Gamma | The current provider site returned HTTP 403. No public HFO/Gamma connection guide with verified endpoints, authentication and media settings was available in this review. [Gamma](https://www.gammacommunications.de/) |
| reventix / sipbase | The public wiki describes creating accounts and direct IP delivery. The text guide does not publish a SIP endpoint, transport and codec profile for the trunk. [SIP-Trunk setup help](https://wiki.reventix.de/kundenakademie:sip-trunk-konfigurationshilfen:einrichtung_sip-trunk) |
| NetCologne | The public interface specification covers residential access. The business materials reviewed did not establish the authentication and endpoint settings for a PBX trunk. [Interface description](https://www.netcologne.de/privatkunden/schnittstellenbeschreibung/), [Business site](https://www.netcologne.de/geschaeftskunden/) |
| M-net Static Mode and Teams | The provider gives fixed peers and describes separate redundancy and project setup for Static Mode. The Teams profile assumes a Microsoft SBC deployment. [Technical instructions](https://www.m-net.de/fileadmin/0_Allgemein/9_Hilfe_Service/Dokumente/Aktuell/SIP-Trunk_Technische_Hinweise.pdf) |
| EWE business | The business site describes the telecom service. The material reviewed did not supply the trunk registrar or peer, authentication mapping or codec profile. [EWE business](https://business.ewe.de/) |

## Setting up a provider that has no template

A provider without a template, or a variant the public material does not describe (such as
Plusnet's trunk that registers at `sip.plusnet.de` through a `proxyNN.sip.plusnet.de` host), is
set up as a generic trunk. What the provider hands out:

| Value | Generic setting | Note |
|---|---|---|
| Registrar | `mode: "register"`, `host` | A SIP domain or a host; `port` only when the provider names one |
| Outbound proxy | `outbound_proxy`, `outbound_proxy_port` | Every request goes there; the registrar can then be a domain that resolves to no server |
| User | `username` | The user of the registration and of From |
| Auth user | `auth_username` | Only when it differs from the user |
| Password | `--password-stdin` | Never on the command line; the settings, which hold the login, come with `--settings-stdin` |
| The DIDs | `--numbers`, `--main-number` | In E.164 |
| From domain | `from_domain` | Usually the registrar's domain |
| How the caller ID goes out | `caller_id_mode` (`from`, `pai`, `ppi`), `number_format` | Found by test 3 |
| Where the dialled number arrives | `inbound_source` (`request_uri`, `to`, `header`), `inbound_header` | Found by test 2 |

Then run these tests in order. Each needs the one before it.

1. **Register.** `neopbx trunks status ID` says `registered: true`. If not: the login, the
   password, the proxy and the registrar's domain; Asterisk's log names the provider's answer
   (401 or 403 is the login, a timeout the address or the proxy).
2. **An inbound call shows where the dialled number arrives.** Call one of the trunk's numbers
   with the DID sent to an extension and the trunk's default destination set to the same
   extension. The call journal's inbound record (`neopbx calls list`, field `did`) shows the number
   the trunk read. When it is not the DID, set `inbound_source` to `to`, then to `header` with
   `inbound_header` `P-Called-Party-ID`, and call again.
3. **An outbound call to an own number shows which caller ID form the provider accepts.** From an
   extension that presents one of the trunk's numbers other than its main number, call another
   of its numbers. The caller ID that arrives back on the DID is the presented number when the
   provider took the form, its main number when it replaced it, and nothing when it refused the
   call (a 403 in the journal's cause). Try `caller_id_mode` `pai`, `ppi` and `from`, each with
   `number_format` `national`, `e164`, `e164_no_plus` and `international_00`.

`neopbx-server realnet probe` runs tests 2 and 3 by itself against the trunk's own numbers only,
within the daily cap, and prints the settings that worked without any login
([real-network-test.md](real-network-test.md)). Settings that worked are what a new template
variant needs, with the provider's public documentation as its source.

## Conversion to an Asterisk trunk

Supply an account-specific `Inputs.ID` that meets `astconf`'s ID rules, the
fields requested by the variant, and the incoming numbers in E.164 form with a
leading `+`. The converter removes spaces, hyphens and parentheses from those
numbers. An empty variant selects the first entry. An empty transport uses the
published recommendation or the only offered transport. A variant with
several transports and no published recommendation needs an explicit choice.

`ToTrunk` fills `astconf.Trunk`; `Profile` gives the call engine what is not
Asterisk configuration (docs/calling.md). Together they cover the settings of
the format:

| Setting | Where it goes |
|---|---|
| Registrar, peer, DNS | Host and port. A port is left unset for SRV and NAPTR then SRV; an address-only service gets the transport's port, so PJSIP looks up no SRV records. |
| Outbound proxy | `OutboundProxy`, on the endpoint, the AoR and the registration, as a loose-routing URI. Its port is left to DNS for SRV and NAPTR. |
| Registration identity | `ClientDomain` and `ClientPort` (the address of record), `ServerUser` (the Request-URI user), `Realm` (the digest realm). |
| Registration interval | `RegistrationSeconds`, kept within the published minimum and maximum. |
| Caller ID | `Profile.NetworkHeader` (P-Asserted-Identity, P-Preferred-Identity or From) and its format; `SendPAI` for P-Asserted-Identity. |
| CLIR | `Profile.PrivacyID` and `AnonymousFrom`. Asterisk sends both for a call whose presentation is restricted. |
| Dialled numbers | `Profile.DialFormat`, the first format of the list the engine can write. |
| Inbound number | `Profile.InboundSource`, `InboundHeader` and `InboundFormat`. |
| Emergency, limits, NAT notes, quirks | `Profile.EmergencyNumbers`, `CallLimit` and `Notes` for the admin. |
| Media | `Codecs`, `T38` (UDPTL with redundancy), `DTMF`, `SRTP` (required) or `SRTPOptional`, both SDES over TLS. |
| Keep-alive | `QualifySeconds` for OPTIONS; `KeepAliveSeconds` for CRLF on TCP and TLS, with OPTIONS off. |
| Session timers | `SessionTimers`, `SessionMinSeconds`, `SessionExpiresSeconds`. |
| NAT | `NATOff` when the provider wants forced rport, contact rewriting or symmetric RTP off. |

What is left, reported as unsupported:

| Setting | Why |
|---|---|
| `/registration/method` rfc6140 | Bulk number registration needs a `bnc` parameter in the Contact URI; Asterisk 24's registration has no option for it. Telekom's DeutschlandLAN `bulk-registration` variant. |
| `/media/codecs` | AMR, AMR-WB, EVS, clear channel, G.726 AAL2 and G.728 are not in the Asterisk build. |
| `/transports/<n>/srtp` | SRTP without SDES, or over another transport than TLS. |
| `/transports/<n>/scheme` | The `sips` URI scheme. |
| `/keep_alive` stun | STUN keep-alives. |

Every Plusnet and Telekom variant converts with nothing left over, except the
bulk registration (`TestPlusnetAndTelekomTemplatesHaveNoGaps`).

For the corresponding PJSIP options, see Asterisk 24's
[endpoint and AoR settings](https://docs.asterisk.org/Asterisk_24_Documentation/API_Documentation/Module_Configuration/res_pjsip/)
and [outbound registration settings](https://docs.asterisk.org/Asterisk_24_Documentation/API_Documentation/Module_Configuration/res_pjsip_outbound_registration/).
