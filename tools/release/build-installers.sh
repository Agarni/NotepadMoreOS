#!/usr/bin/env bash
# Builds macOS, Windows and Linux packages in artifacts/.
# Usage: tools/release/build-installers.sh [--macos-only|--windows-only|--linux-only]
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$root"

build_linux_packages() {
  tools/release/build-linux.sh x64
  tools/release/build-arch.sh
}

case "${1:-}" in
  --macos-only) tools/release/build-macos.sh ;;
  --windows-only) tools/release/build-windows.sh ;;
  --linux-only) build_linux_packages ;;
  "")
    tools/release/build-macos.sh
    tools/release/build-windows.sh
    build_linux_packages
    ;;
  *)
    echo "Unknown option: $1" >&2
    exit 1
    ;;
esac

echo "Artifacts:"
ls -lh artifacts | sed -n '2,20p'
