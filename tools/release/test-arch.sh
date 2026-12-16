#!/usr/bin/env bash
# Install the package and wait for an editor window in a disposable Arch environment.
set -euo pipefail
if [[ $# != 1 || ! -f "$1" ]]; then
  echo "Usage: $0 path/to/notepadmoreos-<version>-1-x86_64.pkg.tar.zst" >&2
  exit 1
fi
package="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
docker run --rm --platform linux/amd64 -v "$package:/tmp/editor.pkg.tar.zst:ro" archlinux:base-devel bash -euc '
  pacman -Syu --noconfirm xorg-server-xvfb xorg-xwininfo ttf-dejavu
  pacman -U --noconfirm /tmp/editor.pkg.tar.zst
  pacman -Qk notepadmoreos
  test -x /usr/bin/notepadmoreos
  test -s /usr/share/applications/notepadmoreos.desktop
  test -s /usr/share/icons/hicolor/512x512/apps/notepadmoreos.png

  export DISPLAY=:99
  Xvfb "$DISPLAY" -screen 0 1280x800x24 -nolisten tcp &
  for i in {1..30}; do
    xwininfo -root >/dev/null 2>&1 && break
    sleep 1
  done
  notepadmoreos &
  editor=$!
  for i in {1..60}; do
    kill -0 "$editor"
    if xwininfo -root -tree | grep -i notepadmoreos; then
      exit 0
    fi
    sleep 1
  done
  echo "No NotepadMoreOS window detected" >&2
  exit 1
'
