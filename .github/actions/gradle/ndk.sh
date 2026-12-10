#!/usr/bin/env bash
# Installs the Android NDK that Flutter's Gradle plugin asks for, before
# Gradle does, and tries again when a download breaks. When the Android
# plugin installs it during the build and the download breaks ("Error
# reading Zip content"), it leaves a folder without source.properties, and
# every later build fails on it ("did not have a source.properties file").
#
#   ndk.sh            (flutter on PATH, ANDROID_HOME set)
set -uo pipefail

retry="$(dirname "$0")/../../retry.sh"
sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
if [ -z "$sdk" ]; then
    echo "ndk.sh: ANDROID_HOME is not set" >&2
    exit 2
fi
flutter_root="$(dirname "$(dirname "$(readlink -f "$(command -v flutter)")")")"
ext="$flutter_root/packages/flutter_tools/gradle/src/main/kotlin/FlutterExtension.kt"
version="$(sed -n 's/.*val ndkVersion: String = "\([0-9.]*\)".*/\1/p' "$ext" 2>/dev/null | head -n1)"
if [ -z "$version" ]; then
    echo "::error::ndk.sh: no ndkVersion in $ext"
    exit 1
fi
dir="$sdk/ndk/$version"
if [ -s "$dir/source.properties" ]; then
    echo "NDK $version is installed."
    exit 0
fi
sdkmanager="$sdk/cmdline-tools/latest/bin/sdkmanager"
command -v "$sdkmanager" >/dev/null || sdkmanager=sdkmanager

install() {
    # A folder a broken download left behind makes the next try fail
    rm -rf "$dir"
    log="$(mktemp)"
    if ! yes | "$sdkmanager" --install "ndk;$version" >"$log" 2>&1; then
        tail -n 20 "$log"
        return 1
    fi
    [ -s "$dir/source.properties" ]
}
export -f install
export sdkmanager dir version
echo "Installing NDK $version"
RETRY_WAIT=20 "$retry" 3 900 bash -c install
