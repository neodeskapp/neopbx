# SIP provider templates

The `providers` package embeds product templates. `List("DE")` returns the German
catalog in ID order. `List("")` returns the whole catalog. `Get(id)` looks up a
product by its unique ID. Each call returns its own copy.

The package exposes the catalog and converts account inputs to the fields in
`astconf.Trunk`. Conversion also returns the documented settings that still
need to be applied. NeoPBX has no provider selection screen or trunk setup flow
using this catalog yet.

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

## German products in the catalog

Each file in [the German catalog](../neopbx-server/providers/templates/de)
contains its technical sources and the date they were read.

| Provider | Products in the catalog |
|---|---|
| Plusnet | IPfonie Basic, IPfonie Extended and IPfonie Extended Connect. Basic and Extended register at `sip.ipfonie.de`, and each Extended number block has its own login. Extended Connect has separate SRV-only registration hosts and a fixed-IP variant. |
| Deutsche Telekom | CompanyFlex SIP-Trunk, DeutschlandLAN SIP-Trunk and IP-based fixed lines with email-based digest authentication. DeutschlandLAN has separate RFC 3261, RFC 6140 and fixed-IP variants. It registers the registration number shown in the Telefoniecenter, which the administrator enters separately from the DIDs. |
| Vodafone | Anlagen-Anschluss Plus and IP Anlagen-Anschluss. IP Anlagen-Anschluss covers registration and fixed-IP peering. |
| 1&1 Versatel | 1&1 Voice SIP. |
| sipgate | sipgate trunking and the cloud phone system's individual SIP device accounts. |
| easybell | SIP-Trunk with the same or separate authentication user. |
| Placetel | SIP-Trunking. |
| fonial | SIP-Trunking. |
| M-net | SIP-Trunk Basic and SIP-Trunk Premium, using the documented single-account registration configuration. |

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

## Conversion to an Asterisk trunk

Supply an account-specific `Inputs.ID` that meets `astconf`'s ID rules, the
fields requested by the variant, and the incoming numbers in E.164 form with a
leading `+`. The converter removes spaces, hyphens and parentheses from those
numbers. An empty variant selects the first entry. An empty transport uses the
published recommendation or the only offered transport. A variant with
several transports and no published recommendation needs an explicit choice.

The converter fills `astconf.Trunk` with the selected mode and transport, the
host and port, credentials and SIP identity overrides, extra inbound peers,
DIDs, supported codecs and an explicit registration interval where available.
It keeps the port unset for SRV lookup and enables mandatory SDES-SRTP over TLS.
It turns on SendPAI when the provider accepts PAI. The caller still needs to
apply the provider's identity and routing rules. A successful conversion and
`astconf.Validate` check establish config validity. Provider compatibility
still depends on the account settings and how the remaining rules are applied.

| Setting | What the current trunk type lacks |
|---|---|
| Outbound proxy and DNS | Separate endpoint, AoR and REGISTER `outbound_proxy` settings. A port left unset can use SRV. The model cannot require NAPTR, enforce address-only resolution without a port, or configure a separate proxy's host, port and route parameters. |
| Registration identity | The REGISTER client and From domains share one field. There are no independent client URI port, server URI user, digest realm or SIP URI scheme fields. RFC 6140 bulk registration and its `bnc` parameter cannot be configured. |
| Caller ID and CLIR | `FromUser`, `FromDomain` and `SendPAI` cover some settings. The model has no PPI, separate display and network numbers, caller ID format policy, or per-call Privacy and anonymous From rules. |
| Inbound and outbound numbering | `DIDs` stores the administrator's numbers. It does not choose the SIP location for the incoming number or choose an outbound dialing format. |
| Emergency calling | The system has emergency routing settings. A trunk has no provider-specific short codes, address or caller identity requirements. |
| Media | The model can require SDES-SRTP over TLS. It cannot express optimistic SRTP or a different keying mode, per-trunk T.38, or codecs outside the `astconf` list. DTMF is fixed to `rfc4733`. |
| Keep-alive and timers | The renderer sets AoR qualify to 60 seconds. The model has no per-trunk OPTIONS or CRLF policy, registration interval bounds, or session timer controls. |
| Account limits | The model configures one registration for a registering trunk. It does not enforce provider channel limits or coordinate several registrations for one account. |
| NAT and product quirks | The renderer enables symmetric RTP, contact rewriting and forced rport. The model has no per-trunk overrides for these settings or fields for provider-specific requirements such as connection reuse. |

For the corresponding PJSIP options, see Asterisk 24's
[endpoint and AoR settings](https://docs.asterisk.org/Asterisk_24_Documentation/API_Documentation/Module_Configuration/res_pjsip/)
and [outbound registration settings](https://docs.asterisk.org/Asterisk_24_Documentation/API_Documentation/Module_Configuration/res_pjsip_outbound_registration/).
