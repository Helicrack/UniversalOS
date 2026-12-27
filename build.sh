#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

if [[ "$(id -u)" -eq 0 ]]; then
  echo "Do not run build.sh as root. Run it as your normal user." >&2
  exit 1
fi

if ! command -v apt-get >/dev/null 2>&1; then
  echo "This build script currently supports Debian/Ubuntu hosts with apt." >&2
  echo "Install live-build, debootstrap, squashfs-tools, xorriso, dosfstools and mtools manually," >&2
  echo "then adapt this script for your distribution." >&2
  exit 1
fi

echo "[UniversalOS] Installing build dependencies..."
sudo apt-get update
sudo apt-get install -y \
  live-build debootstrap squashfs-tools xorriso dosfstools mtools \
  ca-certificates curl git

echo "[UniversalOS] Configuring Debian Live Build..."
rm -rf config
mkdir -p config

lb config \
  --mode debian \
  --distribution trixie \
  --architectures amd64 \
  --binary-images iso-hybrid \
  --debian-installer none \
  --archive-areas "main contrib non-free non-free-firmware" \
  --bootappend-live "boot=live components username=universal hostname=universalos locales=es_ES.UTF-8 keyboard-layouts=latam"

echo "[UniversalOS] Adding UniversalOS customizations..."
cp -a "$PROJECT_DIR/project-config/." "$PROJECT_DIR/config/"

echo "[UniversalOS] Building ISO. This can take a while..."
sudo lb build

mkdir -p "$PROJECT_DIR/output"
ISO="$PROJECT_DIR/live-image-amd64.hybrid.iso"
if [[ ! -f "$ISO" ]]; then
  echo "Build finished but expected ISO was not found: $ISO" >&2
  echo "Check the live-build output above." >&2
  exit 1
fi

sudo chown "$(id -u):$(id -g)" "$ISO"
mv -f "$ISO" "$PROJECT_DIR/output/live-image-amd64.hybrid.iso"

echo
echo "=============================================="
echo " UniversalOS ISO created successfully!"
echo " $PROJECT_DIR/output/live-image-amd64.hybrid.iso"
echo "=============================================="
