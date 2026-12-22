#!/usr/bin/env bash

set -euo pipefail

# Switch to project root.
cd "$(dirname "$0")/.."

echo "================================"
echo " PonchikOS Setup"
echo "================================"
echo

# Check operating system.
if [ ! -f /etc/os-release ]; then
    echo "Error: Cannot identify operating system."
    exit 1
fi

source /etc/os-release

if [[ "$ID" != "ubuntu" && "$ID" != "debian" ]]; then
    echo "Error: Only Ubuntu and Debian are currently supported."
    exit 1
fi

echo "[1/4] Checking system dependencies..."

PACKAGES=(
    clang
    lld
    make
    xorriso
    qemu-system-x86
    ovmf
)

MISSING_PACKAGES=()

for package in "${PACKAGES[@]}"; do
    if ! dpkg-query -W -f='${Status}' "$package" 2>/dev/null | grep -q "install ok installed"; then
        MISSING_PACKAGES+=("$package")
    fi
done

if [ ${#MISSING_PACKAGES[@]} -gt 0 ]; then
    echo "Installing missing packages: ${MISSING_PACKAGES[*]}"

    sudo apt-get update
    sudo apt-get install -y "${MISSING_PACKAGES[@]}"
else
    echo "All required packages are already installed."
fi

echo
echo "[2/4] Checking development tools..."

TOOLS=(
    clang
    ld.lld
    make
    xorriso
    qemu-system-x86_64
)

for tool in "${TOOLS[@]}"; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "Error: $tool is missing."
        exit 1
    fi

    echo "Found: $tool"
done

echo
echo "[3/4] Checking UEFI firmware..."

OVMF_FILES=(
    /usr/share/OVMF/OVMF_CODE_4M.fd
    /usr/share/OVMF/OVMF_VARS_4M.fd
)

for file in "${OVMF_FILES[@]}"; do
    if [ ! -f "$file" ]; then
        echo "Error: Missing firmware file: $file"
        exit 1
    fi

    echo "Found: $file"
done

echo
echo "[4/4] Checking Limine..."

LIMINE_FILES=(
    tools/limine-binary/limine-uefi-cd.bin
    tools/limine-binary/BOOTX64.EFI
)

for file in "${LIMINE_FILES[@]}"; do
    if [ ! -f "$file" ]; then
        echo "Error: Missing Limine file: $file"
        exit 1
    fi

    echo "Found: $file"
done

echo
echo "================================"
echo " PonchikOS setup completed!"
echo "================================"
echo
echo "You can now run PonchikOS using:"
echo "./scripts/run.sh"
