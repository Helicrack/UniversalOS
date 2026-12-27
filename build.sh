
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

# Comprobar que no se ejecute como root.
if [[ "$(id -u)" -eq 0 ]]; then
    echo "ERROR: No ejecutes este script como root."
    echo "Ejecuta: ./build.sh"
    exit 1
fi

# Comprobar sistema compatible.
if ! command -v apt-get >/dev/null 2>&1; then
    echo "ERROR: Se necesita Debian o Ubuntu como sistema anfitrión."
    exit 1
fi

# Comprobar sudo.
if ! command -v sudo >/dev/null 2>&1; then
    echo "ERROR: sudo no está instalado."
    exit 1
fi

echo "=========================================="
echo "       UNIVERSALOS 1.0 BUILD SYSTEM"
echo "=========================================="

# ------------------------------------------
# 1. Comprobar archivos del proyecto
# ------------------------------------------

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

echo "Archivos comprobados correctamente."

# ------------------------------------------
# 2. Instalar dependencias
# ------------------------------------------

echo "[2/6] Instalando dependencias..."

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

# ------------------------------------------
# 3. Limpiar configuración anterior
# ------------------------------------------

echo "[3/6] Limpiando compilaciones anteriores..."

sudo lb clean --purge || true

rm -rf "$PROJECT_DIR/config"

rm -f "$PROJECT_DIR/live-image-amd64.hybrid.iso"

mkdir -p "$PROJECT_DIR/config"

# ------------------------------------------
# 4. Configurar Debian Live Build
# ------------------------------------------

echo "[4/6] Configurando Debian 13 Trixie..."

lb config \
    --ignore-system-defaults \
    --mode debian \
    --distribution trixie \
    --architecture amd64 \
    --binary-image iso-hybrid \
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

# ------------------------------------------
# 5. Aplicar personalizaciones
# ------------------------------------------

echo "[5/6] Aplicando configuración de UniversalOS..."

cp -a "$PROJECT_DIR/project-config/." "$PROJECT_DIR/config/"

# ------------------------------------------
# 6. Construir ISO
# ------------------------------------------

echo "[6/6] Iniciando compilación..."

sudo lb build

ISO="$PROJECT_DIR/live-image-amd64.hybrid.iso"

if [[ ! -s "$ISO" ]]; then
    echo "ERROR: La compilación terminó sin generar la ISO."
    exit 1
fi

mkdir -p "$PROJECT_DIR/output"

sudo chown "$(id -u):$(id -g)" "$ISO"

mv -f "$ISO" "$PROJECT_DIR/output/UniversalOS-1.0-amd64.iso"

echo
echo "=========================================="
echo "       UNIVERSALOS COMPILADO"
echo "=========================================="
echo
echo "ISO: output/UniversalOS-1.0-amd64.iso"
echo
echo "Compilación finalizada correctamente."
