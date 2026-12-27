#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname -- "${BASH_SOURCE[0]}")"
if [[ "$(id -u)" -eq 0 ]]; then
  echo "Run clean.sh as your normal user, not root." >&2
  exit 1
fi
if command -v lb >/dev/null 2>&1 && [[ -d config ]]; then
  sudo lb clean --purge
fi
rm -rf cache chroot binary
rm -f live-image-amd64.hybrid.iso
echo "UniversalOS build artifacts cleaned."
