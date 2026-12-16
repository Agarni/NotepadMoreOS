#!/usr/bin/env bash
# Generate the AUR metadata from the exact tarball published by GitHub Actions.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
version="$(sed -n 's:.*<Version>\(.*\)</Version>.*:\1:p' Directory.Build.props | head -1)"
archive="NotepadMoreOS-$version-linux-x64.tar.gz"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
curl -fLsS "https://github.com/Agarni/NotepadMoreOS/releases/download/v$version/$archive" -o "$work/$archive"
checksum="$(shasum -a 256 "$work/$archive" | cut -d' ' -f1)"
sed -e "s/@VERSION@/$version/" -e "s/@SHA256@/$checksum/" \
    -e 's/^pkgname=.*/pkgname=notepadmoreos-bin/' \
    -e '/^pkgrel=/a\
provides=("notepadmoreos=$pkgver")\
conflicts=("notepadmoreos")
' tools/release/PKGBUILD > "$work/PKGBUILD"
docker run --rm --platform linux/amd64 -v "$work:/input" archlinux:base-devel bash -euc '
  useradd -m builder
  cd /home/builder
  cp /input/{PKGBUILD,*.tar.gz} .
  runuser -u builder -- makepkg --nodeps
  runuser -u builder -- makepkg --printsrcinfo > /input/.SRCINFO
'
mkdir -p artifacts/aur/notepadmoreos-bin
cp "$work/PKGBUILD" "$work/.SRCINFO" artifacts/aur/notepadmoreos-bin/
