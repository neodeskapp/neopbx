# Read data from 3CX V20

The Go package `neopbx-server/import3cx` reads files for migration review. It returns an in-memory
`Model` and a `Report`. A later importer can use them to prepare changes to a NeoPBX installation.

## What the public sources establish

3CX documents backup and restore, including an optional encryption password. The command-line
examples name `.zip` files and list optional call history, voice prompts, recordings and voicemail.
The V20 XAPI `BackupContents` schema also names phone provisioning, FQDN and licence data. These
sources describe backup options. They give no layout, schema or encryption method for V20 backups.
[Backup and restore][backup] · [Backup command-line tools][backup-cli] · [V20 OpenAPI][openapi]

An independent routing diagram tool looks for a ZIP member ending in `Db.xml` and parses routing
from XML. Its public description does not identify a tested V20 build. Another project documents
reading configuration XML from V18.0.9 and marks its queue and IVR key assumptions as unverified.
A phonebook extractor describes a CSV input from a backup without naming a 3CX version or a member
path. This is evidence for XML and CSV in some workflows. The exact V20 members are still unknown.
[CallRoutingDiagramTool][diagram] · [V18 importer write-up][v18] · [Phonebook extractor][extractor]

3CX documents V20 extension export and bulk import with the same CSV columns. It defines the role
and BLF XML fragments inside cells and describes phone data for the first provisioned phone. The
company phonebook has a separate CSV format. XAPI is OData. The package uses the published OpenAPI
schema for PBX build `20.0.10.1479` as evidence for JSON field shapes. The schema describes the API
contract. It does not define the archive contents or promise that every field is returned.
[Extension CSV][extension-csv] · [Company phonebook CSV][phonebook-csv] · [Configuration API][xapi] · [V20 OpenAPI][openapi]

## Inputs and reports

| Reader | Input | Result |
| --- | --- | --- |
| `ReadExtensionsCSV` | V20 Users CSV with a header. | Users, their main department and role, DIDs, first phone, user-level BLF keys and voicemail settings. A CSV can omit the extension number. The report tells the admin to supply one. |
| `ReadPhonebookCSV` | V20 company phonebook CSV with a header. | Contact names, company, department, email and number fields. The selected phonebook scope in the console is separate from the contact's department text. |
| `ReadXAPI` | A saved response and its endpoint name relative to `/xapi/v1`. | The supported fields from that response. Each call reads one file or page. |
| `ReadArchive` | Single-volume ZIP or ZIP64, using Store or Deflate, from `io.ReaderAt`. | An inventory of members. Recognised audio filename extensions become media references with archive paths and sizes. Opaque members stay in the supplied archive at their reported paths. |

For XAPI, use the `value` array response for collections. The reader accepts the following responses.

- System and voicemail from `SystemStatus`, `Defs/Pbx.GetSystemParameters()`, `E164Settings`,
  `OfficeHours`, `Holidays` and `VoicemailSettings`.
- Users, departments and devices from `Users`, `Groups` and `DeviceInfos`. Phones, rights,
  forwarding profiles, forwarding exceptions and greetings can appear as expanded fields. For
  separate responses, users support `/Groups`, `/ForwardingProfiles` and `/Greetings` below
  `Users(id)`. Departments support `/Members` and `/Rights` below `Groups(id)`.
- Trunks and call rules from `Trunks`, `TrunkTemplates`, `DidNumbers`, `InboundRules`,
  `OutboundRules` and `OutboundRules/Pbx.GetEmergencyOutboundRules()`.
- Ring groups, queues and digital receptionists from `RingGroups`, `Queues`, `Receptionists`
  and `Receptionists(id)/Forwards`.
- Number blacklist, phonebook, custom parameters and emergency locations from `BlackListNumbers`,
  `Contacts`, `Parameters` and `EmergencyGeoLocations`.
- Metadata for `CustomPrompts` and `Recordings`. A filename or URL from XAPI does not identify a
  member in a backup. The reader never fetches it.

Collection and nested object reports distinguish full, partial and unread items. Full means the
reader mapped the source fields it saw. A projection can omit fields. An omitted or null optional
field supplies no value. A pagination link or a count that differs from the rows in the response
is reported. Supply each saved page independently and join references by source ID. There is no
cross-file merge or reference validation. Review every partial list before using it. Skipped items
can affect route order, queue membership and permissions.

Unmapped and invalid values carry a reason and a location. XAPI locations use JSON pointers. CSV
locations use a physical line, one-based column and header name where available. Raw fields hold
JSON values or decoded CSV cell text. A BLF issue can preserve the original cell or JSON string
while reporting the key index. The BLF parser uses the documented CSV XML shape and reads XAPI
`Blfs` only when it matches that shape. An opaque ZIP member's bytes are available at the path in
`Location.ArchivePath` when `InArchive` is set. Keep the original ZIP to recover those bytes.

`Secret` fields are redacted during ordinary formatting and JSON output. `Reveal` explicitly
returns the original value. This applies to credentials, raw fields, XAPI media links and system
parameter values. The package does not log the input. The model and report can still contain
private contact data, routing and filenames. Restrict access to both and to the source files.

An encrypted ZIP entry triggers `ErrEncryptedArchive` regardless of the supplied password. The
reader cannot tell a wrong password from a correct one. A file with an unrecognised outer format
fails as invalid input. The archive reader opens no extraction folder. It checks paths in both
headers, rejects links and streams file contents through size and checksum checks. Audio kinds
are based on filename extensions. The archive alone does not establish which files are greetings,
voicemail messages, call recordings or prompts.

Defaults allow 4 MiB per CSV or JSON document, 10,000 records and list elements, 512 MiB of ZIP
input, 128 MiB per expanded member, 512 MiB total expanded data and 10,000 ZIP directory entries.
CSV records have a 64 KiB and 512-column cap. Embedded XML has a 64 KiB cap and JSON objects can
have up to 1,024 properties. ZIP directory metadata is limited to 4 MiB, and member paths to
1,024 bytes excluding a directory's final slash. Callers can set `Limits` to adjust the input,
item and ZIP size and count limits. Fatal errors return an empty model and report.

## Mapping to NeoPBX

Accounts, departments, memberships and roles already have a NeoPBX model. The directory can use
local accounts, LDAP or OIDC. The calling rows below use the planned console terms where there is
no store yet. The trunk catalog and Asterisk configuration cover part of the device, trunk and
emergency settings. [Accounts][accounts] · [Provider templates][providers] · [Asterisk configuration][asterisk] · [Parity plan][parity]

| 3CX concept | NeoPBX destination and admin work |
| --- | --- |
| System version, numbering and language | Keep the 3CX version in the import record for reference. Review extension length and existing numbers. The `E164Settings` country is a dialling setting. Confirm the system country, department time zones and language. Convert time zone identifiers where needed. |
| User and extension | Create an account with an extension. Review disabled state, email, mobile and outbound caller ID. Ask the user to set up sign-in or link the new account to the correct identity source. Create missing extension numbers and resolve number or email collisions. |
| Group or department, roles and rights | Create departments and memberships. Review the intended roles `user`, `receptionist`, `group_admin`, `manager` and `system_admin`. 3CX group owner and per-group rights have no one-to-one mapping. Keep NeoPBX's owner under local control. Review ranks, scopes and any custom role permissions before granting access. |
| Status and forwarding | Map a profile to an extension status and its forwarding rules. Review busy, no answer, unregistered, away and internal versus external targets. Review exceptions, external numbers, timeouts and overrides. Rebuild any status actions without a counterpart. |
| SIP phones, models and BLF | Create a device and choose its provisioning template. Match MACs and confirm the model and network path. Each NeoPBX device has its own new SIP user name and password. Provision the phones again. Review BLF, speed dial, park, profile and queue keys against the features of the destination device. |
| SIP trunks and provider templates | Choose a NeoPBX SIP provider template or set up a generic trunk. The 3CX template name is a hint for choosing the product and connection variant. Confirm registrar, proxy, transport, registration, codecs, separate auth ID and required identity headers with the provider. Obtain a fresh credential if the source concealed it. Replace template bindings or vendor options that NeoPBX cannot express. |
| DIDs and inbound rules | Set up numbers (DIDs) and inbound rules. Assign each DID to the correct trunk. Verify how the provider presents the dialled number and how exact, wildcard and caller ID matches behave. Review destinations for open, closed and holiday hours. |
| Outbound rules | Set up outbound rules with permitted departments or extensions, prefixes, lengths and ordered trunk routes. Check strip, prepend, append and caller ID for each route. Test failover and block unauthorised routes. |
| Ring groups | Map the member order, ring time, strategy and no-answer destination to ring groups. Review paging and multicast separately. |
| Queues | Map agents, managers, polling strategy and time limits to queues. Check agent login, skills, fallback and hold or greeting files. Rebuild callback, announcements, recording and reporting options where needed. |
| Digital receptionists | Create digital receptionists for IVR menus. Attach the prompts, check digits and confirm invalid-input and timeout destinations. Code-based and script-based actions require review and may need a call flow. |
| Office hours and holidays | Set department office hours, breaks and holidays with the correct local time zone. Review system and user schedules, recurring date ranges, holiday prompts and routing exceptions. |
| Voicemail settings and greetings | Create voicemail boxes. Review retention, PIN policy, notifications and recording dates. Set new PINs and upload or record greetings. Retain old voicemail messages separately until their audio can be matched to the correct boxes. |
| Phonebook and number blacklist | Import contacts into the company or department phonebook when available. Choose scope and review duplicates. Add number blacklist entries and check wildcard or formatting rules. |
| Emergency numbers and locations | Review emergency outbound rules and locations alongside NeoPBX's system emergency numbers, designated trunk and emergency caller ID. Confirm location information and provider requirements. Check emergency routing using the provider's test procedure. |
| System parameters, licences and integrations | Apply supported system settings individually. Arbitrary 3CX parameters, licences, FQDNs and integration credentials have no direct mapping. Configure the intended identity, mail and other integrations in NeoPBX. |
| Prompt audio, recordings and call history | Use the prompt library, voicemail boxes, recordings and call log features for new data. Match recovered prompt audio to greetings and routes by hand. Keep historic recordings and call history available separately until supported migration paths exist. |

## Open format questions

| Unknown | Evidence needed |
| --- | --- |
| Exact V20 configuration representation and schema | A public V20 specification or an authorised synthetic fixture with a build number and checksums, plus a manifest. This would establish whether V20 uses `Db.xml`, PostgreSQL dump files, JSON, or a combination. For a database dump it would also establish the table names and dump format. |
| Configuration objects and references in the backup | Build-numbered synthetic fixtures that change one feature at a time. Include users, department roles and overrides, trunks and templates, inbound and outbound rules, queues, IVRs, schedules, forwarding, voicemail, phones, contact lists and system parameters. Pair them with their exchange-format exports to verify identifiers and relationships. |
| Encryption and password handling | A vendor specification or paired public synthetic unencrypted and encrypted V20 fixtures with a known test password. Identify the ZIP flags or outer envelope, cipher, derivation and integrity check. Test correct and wrong passwords and damaged encrypted input against that format. |
| Member names and optional data | A public manifest or synthetic fixtures with each backup option on and off. Include recordings, voicemail, greetings, prompts, provisioning and call history. Include matching media metadata and one example of an external repository reference. |
| Version drift and XAPI omissions | Versioned schemas and public synthetic responses for each supported build. Include pagination, hidden credentials, expanded members and rights, phone model and key data, and all routing and schedule variants. |

The tests use invented Fernhill IT data. The password test uses a generic encrypted ZIP made from
hand-written text. It checks safe refusal and supplies no evidence about V20 encryption.

[backup]: https://www.3cx.com/docs/manual/backup/
[backup-cli]: https://www.3cx.com/docs/backup-restore-command-line/
[extension-csv]: https://www.3cx.com/docs/bulk-extension-import/
[phonebook-csv]: https://www.3cx.com/docs/manual/phonebook/
[xapi]: https://www.3cx.com/docs/configuration-rest-api/
[openapi]: https://github.com/3cx/xapi-tutorial/blob/9f00c39bc02dbc488d24d523bab2178788c7eb79/swagger.yaml
[diagram]: https://github.com/atgfw/CallRoutingDiagramTool/blob/main/src/parser.js
[v18]: https://github.com/qentrasolutions/centralexchange/pull/43
[extractor]: https://github.com/michael-cs/project3cx_personalpbextractor
[accounts]: accounts.md
[providers]: provider-templates.md
[asterisk]: asterisk-config.md
[parity]: PARITY.md
