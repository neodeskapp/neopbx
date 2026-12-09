#!/usr/bin/env bash
# Installs the Android emulator and its system image before
# reactivecircus/android-emulator-runner starts it, and tries again when a
# download breaks. The runner action installs them too, but it starts the
# emulator after a broken download ("Error reading Zip content"), which then
# fails at once; with the parts in place its own install has nothing to do.
#
#   sdk.sh <api level> <target> <arch>       sdk.sh 34 google_apis x86_64
set -uo pipefail

api="${1:?sdk.sh <api level> <target> <arch>}"
target="${2:?sdk.sh <api level> <target> <arch>}"
arch="${3:?sdk.sh <api level> <target> <arch>}"
sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
if [ -z "$sdk" ]; then
    echo "sdk.sh: ANDROID_HOME is not set" >&2
    exit 2
fi
sdkmanager="$sdk/cmdline-tools/latest/bin/sdkmanager"
command -v "$sdkmanager" >/dev/null || sdkmanager=sdkmanager
image="system-images;android-$api;$target;$arch"
dir="$sdk/system-images/android-$api/$target/$arch"

complete() {
    local f
    for f in source.properties system.img ramdisk.img; do
        [ -s "$dir/$f" ] || return 1
    done
    [ -x "$sdk/emulator/emulator" ]
}

yes | "$sdkmanager" --licenses >/dev/null 2>&1 || true
for i in 1 2 3; do
    started=$SECONDS
    timeout -k 10 600 "$sdkmanager" --install emulator platform-tools "platforms;android-$api" "$image" \
        --channel=0 >"$RUNNER_TEMP/sdkmanager.log" 2>&1
    rc=$?
    if [ "$rc" -eq 0 ] && complete; then
        echo "The emulator and $image are installed ($((SECONDS - started)) s)."
        exit 0
    fi
    grep -i -E 'warning|error' "$RUNNER_TEMP/sdkmanager.log" | grep -v 'SDK XML' | tail -n 5
    if [ "$i" -eq 3 ]; then
        echo "::error::The emulator or $image did not install, three times."
        exit 1
    fi
    echo "::warning::The emulator or $image did not install (sdkmanager $rc, try $i of 3); trying again."
    "$sdkmanager" --uninstall "$image" >/dev/null 2>&1 || true
    rm -rf "$dir"
    sleep $((10 * i))
done
