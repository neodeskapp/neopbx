# Snom's certificate authority

Every Snom desk phone except the old 3xx series has a certificate built into its firmware, issued by
Snom's certificate authority, with the phone's MAC address in its subject. NeoPBX checks a phone's
certificate against these files when the phone fetches its configuration over HTTPS
([docs/provisioning.md](../../../../../docs/provisioning.md)).

| File | Certificate | Downloaded from | SHA-256 of the certificate (DER) |
|---|---|---|---|
| `snom-sha256-ca.crt` | snom technology AG SHA-256 CA (root, valid until 2037-12-31) | https://downloads.snom.com/documentation/ca-256.crt | `74:6D:74:35:7F:0A:00:EC:C6:15:D5:95:14:FF:BA:DF:7C:AA:06:ED:8A:66:F3:3A:AE:A6:A1:A1:51:A2:1D:40` |
| `snom-sha256-phone1.crt` | Snom Phone 1 SHA-256 (intermediate, issued by the root above) | https://downloads.snom.com/documentation/phone1-256.crt | `AC:6B:0E:FA:80:C1:F9:2D:AE:01:AD:D8:4C:C8:CE:06:9E:45:DD:34:F7:A0:A2:54:B4:B2:DC:BB:D0:F4:DE:88` |

Snom links both files from its page "TLS Support" (https://service.snom.com/display/wiki/TLS+Support,
page of 2024-11-20, read on 2026-12-05). The files were downloaded on 2026-12-05 and written as PEM
without the text part; `openssl verify` confirms that the intermediate chains to the root.

Not included: the SHA-1 root (`ca.crt`) and its SHA-1 intermediates (`certs.crt`). Go refuses
SHA-1 signatures in a certificate chain, so a phone with a SHA-1 certificate cannot be verified.
Snom's page says such phones can get a SHA-2 certificate through SRAPS; until then they are treated
like a phone that sends no certificate.
