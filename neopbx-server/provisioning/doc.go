// Package provisioning configures desk phones: it turns what NeoPBX knows
// about a phone into the files the phone fetches, and serves those files
// to the phone and to nobody else.
//
// The parts, in the order a request meets them:
//
//   - Profile is the model-independent description of what a phone
//     should do: its lines, the server, codecs, time, language and tones,
//     its passwords, keys, phone book, firmware, syslog, network, paging.
//     Build makes one from a Phone, its device and the server's defaults.
//   - Catalog holds the vendors and their models with their capabilities
//     (lines, keys, expansion modules, codecs, TLS versions) as data, in
//     vendors/<vendor>/vendor.json.
//   - A Driver turns a Profile into the files one vendor's phones fetch:
//     the file names (by MAC or by model), the formats, the user agent the
//     phones send. Drivers are small: the files are text/template
//     templates next to the vendor's data, and the shared templateDriver
//     does the rest.
//   - Handler answers the phones over HTTP(S). It decides who gets a file:
//     the per-phone token, the MAC, the user agent, the vendor's device
//     certificate, the first-contact rules and the limits per address. It
//     logs every fetch.
//   - Service ties them together for the admin API: phones, their URLs,
//     the configuration preview, resync and reboot over SIP NOTIFY, the
//     vendors' redirect services.
//
// docs/provisioning.md describes the whole design, the threat model and
// how to add a vendor.
package provisioning
