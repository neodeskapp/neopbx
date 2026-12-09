#!/bin/sh
# Sets up the JSON merge driver (jsonmerge.py) in this clone, once: then a
# plain git merge of main merges openapi.json, commands.json and the
# language files by name. The setting is in the clone's .git/config, so it
# holds for all its worktrees. Run from the repository's root:
#
#   sh .github/merge/setup.sh
set -eu
git config merge.neopbx-json.name "NeoPBX JSON by name (.github/merge/jsonmerge.py)"
git config merge.neopbx-json.driver "python3 -I .github/merge/jsonmerge.py %O %A %B %P"
echo "The JSON merge driver is set up for $(git rev-parse --git-common-dir)."
