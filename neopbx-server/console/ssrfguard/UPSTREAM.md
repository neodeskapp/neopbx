# Upstream

Written for NeoPBX after NeoDesk's `neodesk-server/console/ssrfguard` at NeoDesk commit
48f6d3f3d. NeoDesk's package reproduces the checks and messages of its old JavaScript server
(`lib/ssrfGuard.js`) and parses URLs the way JavaScript does; none of that was taken over.

Taken from NeoDesk: the ranges (private, local, link-local, the metadata addresses of AWS, Google
and Alibaba Cloud) and the reading of IPv4 addresses inside IPv6 ones (mapped, NAT64, 6to4).

Changed:

- The check runs in the dialer's Control step on the address each connection goes to, instead of
  a lookup before the request. Redirects and names that answer with another address are covered
  by that.
- Instead of one "allow private" switch, a target has a list of allowed networks. An address in
  one passes even when it is this host; the metadata addresses never pass.
- `HTTPClient` uses no proxy and follows at most three redirects.
