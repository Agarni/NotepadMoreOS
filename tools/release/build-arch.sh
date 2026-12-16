#!/usr/bin/env bash
# Repackage the current Linux x64 portable archive with Arch's makepkg.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
version="$(sed -n 's:.*<Version>\(.*\)</Version>.*:\1:p' Directory.Build.props | head -1)"
archive="NotepadMoreOS-$version-linux-x64.tar.gz"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cp "artifacts/$archive" "$work/"
checksum="$(shasum -a 256 "$work/$archive" | cut -d' ' -f1)"
sed -e "s/@VERSION@/$version/" -e "s/@SHA256@/$checksum/" tools/release/PKGBUILD > "$work/PKGBUILD"

if command -v makepkg >/dev/null && [[ $(uname -m) == x86_64 ]]; then
  (cd "$work" && PKGDEST="$work" SRCDEST="$work" PKGEXT=.pkg.tar.zst makepkg --nodeps)
else
  docker run --rm --platform linux/amd64 -v "$work:/input" archlinux:base-devel bash -euc '
    useradd -m builder
    cp /input/{PKGBUILD,*.tar.gz} /home/builder/
    cd /home/builder
    runuser -u builder -- makepkg --nodeps
    cp *.pkg.tar.zst /input/
  '
fi
cp "$work"/*.pkg.tar.zst artifacts/
echo "Arch Linux: $(basename "$work"/*.pkg.tar.zst)"
