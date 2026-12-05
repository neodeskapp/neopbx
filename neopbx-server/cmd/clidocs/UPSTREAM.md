# Upstream

cmd/clidocs is copied from neodeskapp/neodesk `neodesk-server/cmd/clidocs` at commit 48f6d3f3d.

## What changed

- It reads pbxcli instead of ndcli; the pages come from pbxcli's Table.Reference, which a test
  also compares with the copy in docs/cli-reference.
- -out is required, and the .md and .json files in the folder that are no longer part of the
  reference are removed.
- The output format is NeoDesk's, so the website's cli-reference.ts (a copy of NeoDesk's) reads
  it unchanged.
