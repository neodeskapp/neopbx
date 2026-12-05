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

## Third-party material

Fonts, images and the npm packages the web console bundles are listed with their
licences in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Asterisk

NeoPBX runs Asterisk (https://www.asterisk.org, GPL-2.0) as a separate program
and talks to it over its network interfaces. Asterisk is not part of the
NeoPBX server binary.

NeoPBX builds and distributes its own Asterisk binaries (the tarballs and the
neopbx-asterisk container image, recipe in `docker/asterisk/`). They are under
the GPL-2.0 and carry these parts, each with its licence under
`share/licenses/` in the tarball:

- pjproject (GPL-2.0-or-later, with Teluu's linking exception), bundled by Asterisk
- the open-source Opus codec module from traud/asterisk-opus (GPL-2.0)
- libsrtp (BSD-3-Clause)
- Ubuntu's patched libtiff (libtiff licence), rebuilt with JBIG support disabled
- the shared libraries of Ubuntu 22.04 that Asterisk links, listed with their
  packages in `share/neopbx/libraries.txt`; among them OpenSSL (Apache-2.0),
  spandsp (LGPL-2.1), libxcrypt (LGPL-2.1), libgcc_s and libstdc++
  (GPL-3.0-or-later with the GCC Runtime Library Exception), libxml2 and
  Jansson (MIT), ICU (Unicode)

The image adds the packages of its Debian 13 base, under their own licences
(listed in `/usr/share/doc/neopbx-asterisk/debian-packages.txt` in the image).

The complete corresponding source of each tarball and image is one source
bundle per recipe ref, published next to the image as
`ghcr.io/neodeskapp/neopbx-asterisk:<ref>-source` and next to the tarballs in
the workflow run that built them. It holds the build recipe, the upstream
sources, and the Ubuntu and Debian source packages of every bundled library
and of the image's base. `share/neopbx/buildinfo.txt` and `SOURCE.txt` in the
tarball, and the image's labels, name the bundle by reference and SHA-256 and
name the git commit of the recipe.

[The Asterisk build notes](docs/asterisk-build.md#getting-the-source) explain how to get the
source, which licence terms the arrangement uses and what a redistributor must pass on;
[the licence notes](docs/asterisk-build.md#licences-of-the-bundled-libraries) describe the
linking grants.

## Libraries

The libraries NeoPBX uses and their licences are listed in
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
