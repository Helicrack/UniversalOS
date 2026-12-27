
#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

if [[ "$(id -u)" -eq 0 ]]; then
  echo "Do not run build.sh as root."
  exit 1
fi

if ! command -v apt-get >/dev/null 2>&1; then
  echo "This build requires a Debian/Ubuntu host."
  exit 1
fi

echo "[UniversalOS] Installing build dependencies..."

sudo apt-get update
sudo apt-get install -y \
  live-build \
  debootstrap \
  squashfs-tools \
  xorriso \
  dosfstools \
  mtools \
  ca-certificates \
  curl \
  git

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
  --security true \
  --security-mirror http://security.debian.org/debian-security \
  --bootappend-live "boot=live components username=universal hostname=universalos locales=es_ES.UTF-8 keyboard-layouts=latam"

echo "[UniversalOS] Adding custom configuration..."

if [[ ! -d "$PROJECT_DIR/project-config" ]]; then
  echo "ERROR: project-config directory not found."
  exit 1
fi

cp -a "$PROJECT_DIR/project-config/." "$PROJECT_DIR/config/"

echo "[UniversalOS] Building ISO..."

sudo lb build

ISO="$PROJECT_DIR/live-image-amd64.hybrid.iso"

if [[ ! -f "$ISO" ]]; then
  echo "ERROR: ISO was not generated."
  exit 1
fi

mkdir -p "$PROJECT_DIR/output"

sudo chown "$(id -u):$(id -g)" "$ISO"
mv -f "$ISO" "$PROJECT_DIR/output/live-image-amd64.hybrid.iso"

echo "========================================"
echo " UniversalOS ISO created successfully!"
echo "========================================"
