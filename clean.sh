
#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

if [[ "$(id -u)" -eq 0 ]]; then
  echo "Ejecuta este script como usuario normal."
  exit 1
fi

if command -v lb >/dev/null 2>&1; then
  sudo lb clean --purge || true
fi

rm -rf config cache chroot binary
rm -f live-image-amd64.hybrid.iso
rm -rf output

echo "Archivos de compilación eliminados."
