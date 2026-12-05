# Where the styles comes from

Copied from neodeskapp/neodesk, `web-ui/src/lib/styles`, at commit 48f6d3f3d. Kept as NeoPBX's own code from here on: a fix
that NeoDesk gets later is copied over by hand.

What changed:

- `tokens.css`: the NeoDesk logo colours (`--logo-*`) and the operating system colours (`--os-*`)
  are gone; the NeoPBX logo is drawn from its files. Every other token is NeoDesk's.
- `a11y.css`: the logo colours of the more-contrast mode are gone.
