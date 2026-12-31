#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../game"
: "${ANDROID_HOME:?}" "${JAVA_HOME:?}" "${XDG_CONFIG_HOME:?use a dedicated temporary directory}"
settings="$XDG_CONFIG_HOME/godot/editor_settings-4.7.tres"
test -f "$settings"
sed -i "s|^export/android/java_sdk_path = .*|export/android/java_sdk_path = \"$JAVA_HOME\"|;s|^export/android/android_sdk_path = .*|export/android/android_sdk_path = \"$ANDROID_HOME\"|" "$settings"
tools="$ANDROID_HOME/build-tools/36.0.0"
godot --headless --export-debug Android ../build/Ecos.apk 2>&1 | tee ../build/export.log
if grep -q 'ERROR:' ../build/export.log; then exit 1; fi
cd ../build
"$tools/apksigner" verify --verbose Ecos.apk | tee signature.log
"$tools/aapt" dump badging Ecos.apk > manifest.log
grep -Fx "native-code: 'arm64-v8a'" manifest.log
grep -F "package: name='com.wagnerromenass.ecos.sinos044'" manifest.log
sha256sum Ecos.apk > Ecos.apk.sha256
