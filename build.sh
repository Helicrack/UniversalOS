
#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

if [[ "$(id -u)" -eq 0 ]]; then
  echo "No ejecutes build.sh como root. Usa tu usuario normal."
  exit 1
fi

if ! command -v apt-get >/dev/null 2>&1; then
  echo "Este script necesita Debian o Ubuntu."
  exit 1
fi

echo "[UniversalOS] Instalando dependencias..."
sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  live-build debootstrap squashfs-tools xorriso dosfstools mtools \
  ca-certificates curl git

echo "[UniversalOS] Comprobando archivos..."
if [[ ! -d project-config ]]; then
  echo "ERROR: falta project-config/"
  exit 1
fi

required_files=(
  "package-lists/universalos.list.chroot"
  "hooks/normal/0100-universalos.hook.chroot"
  "includes.chroot/usr/local/bin/universalos-welcome"
  "includes.chroot/usr/share/applications/universalos-welcome.desktop"
  "includes.chroot/usr/share/backgrounds/universalos/universalos.svg"
)

for file in "${required_files[@]}"; do
  if [[ ! -f "project-config/$file" ]]; then
    echo "ERROR: falta project-config/$file"
    exit 1
  fi
done

echo "[UniversalOS] Limpiando compilaciones anteriores..."
sudo lb clean --purge || true
rm -rf config
mkdir -p config

echo "[UniversalOS] Configurando Debian 13 Trixie..."
lb config \
  --mode debian \
  --distribution trixie \
  --architectures amd64 \
  --binary-images iso-hybrid \
  --debian-installer none \
  --archive-areas "main contrib non-free non-free-firmware" \
  --mirror-bootstrap "http://deb.debian.org/debian/" \
  --mirror-chroot "http://deb.debian.org/debian/" \
  --mirror-chroot-security "http://security.debian.org/debian-security/" \
  --mirror-binary "http://deb.debian.org/debian/" \
  --mirror-binary-security "http://security.debian.org/debian-security/" \
  --security true \
  --updates true \
  --bootappend-live "boot=live components username=universal hostname=universalos locales=es_ES.UTF-8 keyboard-layouts=latam"

echo "[UniversalOS] Aplicando personalizaciones..."
cp -a project-config/. config/

echo "[UniversalOS] Compilando ISO..."
sudo lb build

ISO="live-image-amd64.hybrid.iso"

if [[ ! -s "$ISO" ]]; then
  echo "ERROR: no se generó la ISO."
  exit 1
fi

mkdir -p output
sudo chown "$(id -u):$(id -g)" "$ISO"
mv -f "$ISO" output/UniversalOS-1.0-amd64.iso

echo "ISO creada: output/UniversalOS-1.0-amd64.iso"
