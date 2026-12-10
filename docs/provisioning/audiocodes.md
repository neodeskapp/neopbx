<!-- written by `go run ./cmd/phonedocs` from provisioning/vendors, do not edit -->
# AudioCodes models

Firmware is the firmware line the files are written for. Tested is the firmware a real phone of the
model ran when NeoPBX set it up; a model without it is built from the vendor's documents alone. How
NeoPBX provisions these phones: [provisioning.md](../provisioning.md).

| Model | Family | Firmware | Lines | Keys | Expansion modules | Codecs | TLS | SRTP | Tested |
|---|---|---|---|---|---|---|---|---|---|
| 425HD | 400HD | 3.5.1 | 8 | 8 |  | g722, pcma, pcmu, g729 | 1.2 | yes | no |
| 445HD | 400HD | 3.5.1 | 30 | 33 |  | g722, pcma, pcmu, g729 | 1.2 | yes | no |
| C450HD | 400HD | 3.5.1 | 30 | 8 | 1 C450HD expansion module, 40 keys each | g722, pcma, pcmu, g729 | 1.2 | yes | no |
