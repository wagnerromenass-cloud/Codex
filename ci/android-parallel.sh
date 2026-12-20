#!/usr/bin/env bash
# Requer o projeto importado por ci/check.sh e o ambiente de ci/android.sh.
# Mesmo jogo, dados e nome de instalação independentes para testar sem apagar o original.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${ANDROID_HOME:?}" "${JAVA_HOME:?}" "${XDG_CONFIG_HOME:?}"
tools="$ANDROID_HOME/build-tools/36.0.0"
mkdir -p build
stage=$(mktemp -d "$PWD/build/parallel.XXXXXX")
git archive HEAD game/ | tar -xf - -C "$stage"
sed -i 's/^package\/unique_name=.*/package\/unique_name="com.wagnerromenass.ecos.travessias"/;s/^package\/name=.*/package\/name="Ecos Travessias"/' "$stage/game/export_presets.cfg"
apk="$PWD/build/Ecos-Travessias.apk"
godot --headless --path "$stage/game" --import > "$stage/import.log" 2>&1
godot --headless --path "$stage/game" --export-debug Android "$apk" > "$stage/export.log" 2>&1
if grep -E 'ERROR:|SCRIPT ERROR:' "$stage/"*.log; then exit 1; fi
"$tools/apksigner" verify --verbose "$apk"
"$tools/aapt" dump badging "$apk" > "$stage/manifest.log"
grep -Fx "native-code: 'arm64-v8a'" "$stage/manifest.log"
grep -F "package: name='com.wagnerromenass.ecos.travessias'" "$stage/manifest.log"
(cd build && sha256sum Ecos-Travessias.apk > Ecos-Travessias.apk.sha256)
