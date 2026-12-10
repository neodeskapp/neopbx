#!/bin/sh
# Formats the app's own Dart files; the generated ones stay as their
# generators write them (their tests compare them byte for byte).
#   tool/format.sh            format
#   tool/format.sh --check    fail when a file is not formatted (CI)
set -eu
cd "$(dirname "$0")/.."
files=$(find lib test tool hook integration_test -name '*.dart' 2>/dev/null | grep -v -e '\.g\.dart$' -e '^lib/l10n/gen/' | sort)
if [ "${1:-}" = "--check" ]; then
  dart format --output=none --set-exit-if-changed $files
else
  dart format $files
fi
