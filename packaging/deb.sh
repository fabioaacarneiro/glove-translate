#!/bin/sh
# Builds glove-translate and makes its Debian package (pacotes/glove-translate_<version>_<arch>.deb).
set -eu
cd "$(dirname "$0")/.."
version=$(cat VERSION)
sh build.sh
a=$(dpkg --print-architecture)
tmp=$(mktemp -d)
install -Dm755 build/app/glove-translate "$tmp/usr/bin/glove-translate"
install -Dm644 LICENSE "$tmp/usr/share/doc/glove-translate/copyright"
install -Dm644 src/LICENSE "$tmp/usr/share/doc/glove-translate/bergamot-translator.LICENSE"
install -Dm644 src/3rd_party/marian-dev/LICENSE.md "$tmp/usr/share/doc/glove-translate/marian.LICENSE"
kb=$(du -sk "$tmp/usr" | cut -f1)
mkdir -p "$tmp/DEBIAN"
cat > "$tmp/DEBIAN/control" <<CTL
Package: glove-translate
Version: $version
Architecture: $a
Maintainer: Fabio Carneiro <fabio@Aspire5>
Installed-Size: $kb
Depends: libc6, libstdc++6, libgcc-s1
Section: utils
Priority: optional
Homepage: https://github.com/fabioaacarneiro/glove-translate
Description: offline translations for Glove OS (Bergamot)
 The translator of Glove Code: the documentation of the language servers in
 Portuguese or Spanish, on this computer and offline, with Bergamot (the engine
 of the translations of Firefox). The models are downloaded by Glove Code when
 the option is turned on.
CTL
mkdir -p pacotes
dpkg-deb --root-owner-group -Zxz --build "$tmp" "pacotes/glove-translate_${version}_$a.deb" >/dev/null
rm -rf "$tmp"
ls -l pacotes/
