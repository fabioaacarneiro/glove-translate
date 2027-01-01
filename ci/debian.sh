#!/bin/sh
# In debian:trixie (the base of Glove OS): builds, packages, installs the package and translates
# one sentence with the model of English to Portuguese (the same files Glove Code downloads).
set -eu
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq build-essential cmake git ca-certificates curl >/dev/null
git config --global --add safe.directory '*'
sh packaging/deb.sh
apt-get install -y -qq ./pacotes/glove-translate_*.deb >/dev/null
cdn=https://firefox-settings-attachments.cdn.mozilla.net/main-workspace/translations-models
m=$(mktemp -d)
curl -fsSL -o "$m/model.bin" "$cdn/357d1004-e004-4f93-bbb5-b6b90641e9b4.bin"
curl -fsSL -o "$m/lex.bin" "$cdn/c4192576-e76a-4edc-9346-1f90af10f6ae.bin"
curl -fsSL -o "$m/vocab.spm" "$cdn/e5688e52-a5c1-458b-9dbb-459fdcec0b7d.spm"
out=$(printf 'Returns the number of elements in this list.\n' | glove-translate "$m" | tail -1)
echo "$out"
echo "$out" | grep -qi "elementos" || { echo "the translation is wrong"; exit 1; }
