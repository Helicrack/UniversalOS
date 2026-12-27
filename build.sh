#!/usr/bin/env bash
set -Eeuo pipefail

# ==========================================
# UniversalOS 1.0 - ISO Build Script
# Base: Debian 13 Trixie
# Architecture: amd64
# Desktop: XFCE
# ==========================================

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

on_error() {
    local exit_code=$?
    echo ""
    echo "ERROR: Falló en la línea ${BASH_LINENO[0]} (comando: ${BASH_COMMAND}, código: ${exit_code})."
    exit "$exit_code"
}
trap on_error ERR

if [[ "$(id -u)" -eq 0 ]]; then
    echo "ERROR: No ejecutes este script como root."
    echo "Ejecuta: ./build.sh"
    exit 1
fi

if ! command -v apt-get >/dev/null 2>&1 || ! command -v sudo >/dev/null 2>&1; then
    echo "ERROR: Se necesita Debian/Ubuntu con apt-get y sudo."
    exit 1
fi

echo "=========================================="
echo "       UNIVERSALOS 1.0 BUILD SYSTEM"
echo "=========================================="

# 1. Comprobar archivos del proyecto
echo "[1/6] Comprobando archivos..."
REQUIRED_FILES=(
    "project-config/package-lists/universalos.list.chroot"
    "project-config/hooks/normal/0100-universalos.hook.chroot"
    "project-config/includes.chroot/usr/local/bin/universalos-welcome"
    "project-config/includes.chroot/usr/share/applications/universalos-welcome.desktop"
    "project-config/includes.chroot/usr/share/backgrounds/universalos/universalos.svg"
)

for FILE in "${REQUIRED_FILES[@]}"; do
    if [[ ! -f "$PROJECT_DIR/$FILE" ]]; then
        echo "ERROR: No se encuentra $FILE"
        exit 1
    fi
done

# 2. Instalar dependencias
echo "[2/6] Instalando dependencias..."
sudo apt-get update
sudo apt-get install -y --no-install-recommends \
    live-build \
    debootstrap \
    squashfs-tools \
    xorriso \
    dosfstools \
    mtools \
    ca-certificates \
    curl \
    git

# 3. Limpiar compilaciones anteriores
echo "[3/6] Limpiando compilaciones anteriores..."
if [[ -d "$PROJECT_DIR/config" || -d "$PROJECT_DIR/chroot" || -d "$PROJECT_DIR/binary" ]]; then
    sudo lb clean --purge || true
fi
sudo rm -rf "$PROJECT_DIR/config" "$PROJECT_DIR/.build" "$PROJECT_DIR/chroot" "$PROJECT_DIR/binary" "$PROJECT_DIR/cache"
rm -f "$PROJECT_DIR"/live-image-amd64*.iso

# 4. Configurar Debian Live Build primero (sin pisar con archivos previos)
echo "[4/6] Configurando Debian 13 Trixie..."
lb config \
    --mode debian \
    --distribution trixie \
    --architecture amd64 \
    --binary-image iso-hybrid \
    --archive-areas "main contrib non-free non-free-firmware" \
    --mirror-bootstrap "http://deb.debian.org/debian/" \
    --mirror-chroot "http://deb.debian.org/debian/" \
    --mirror-chroot-security "http://security.debian.org/debian-security/" \
    --mirror-binary "http://deb.debian.org/debian/" \
    --mirror-binary-security "http://security.debian.org/debian-security/" \
    --security true \
    --updates true \
    --bootappend-live "boot=live components username=universal hostname=universalos locales=es_ES.UTF-8 keyboard-layouts=latam"

# 5. Aplicar personalizaciones de UniversalOS después de lb config
echo "[5/6] Aplicando configuración de UniversalOS..."
mkdir -p "$PROJECT_DIR/config/package-lists" \
         "$PROJECT_DIR/config/hooks/normal" \
         "$PROJECT_DIR/config/includes.chroot"

cp -a "$PROJECT_DIR/project-config/package-lists/." "$PROJECT_DIR/config/package-lists/"
cp -a "$PROJECT_DIR/project-config/hooks/normal/." "$PROJECT_DIR/config/hooks/normal/"
cp -a "$PROJECT_DIR/project-config/includes.chroot/." "$PROJECT_DIR/config/includes.chroot/"

chmod +x "$PROJECT_DIR/config/hooks/normal/"*.chroot 2>/dev/null || true
chmod +x "$PROJECT_DIR/config/includes.chroot/usr/local/bin/"* 2>/dev/null || true

# 6. Construir ISO
echo "[6/6] Iniciando compilación..."
sudo lb build

ISO_FOUND="$(find "$PROJECT_DIR" -maxdepth 1 -type f -name 'live-image-amd64*.iso' | head -n 1 || true)"

if [[ -z "$ISO_FOUND" || ! -s "$ISO_FOUND" ]]; then
    echo "ERROR: La compilación terminó sin generar una ISO válida."
    exit 1
fi

mkdir -p "$PROJECT_DIR/output"
sudo chown "$(id -u):$(id -g)" "$ISO_FOUND"
mv -f "$ISO_FOUND" "$PROJECT_DIR/output/UniversalOS-1.0-amd64.iso"

echo ""
echo "=========================================="
echo "       UNIVERSALOS COMPILADO"
echo "=========================================="
echo "ISO: output/UniversalOS-1.0-amd64.iso"
