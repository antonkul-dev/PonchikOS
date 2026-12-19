#!/usr/bin/env bash

set -e

# Switch to project root.
cd "$(dirname "$0")/.."

echo "Building PonchikOS..."

make iso

echo
echo "Starting PonchikOS in QEMU..."
echo

# Prepare UEFI variables.
if [ ! -f build/OVMF_VARS_4M.fd ]; then
    cp /usr/share/OVMF/OVMF_VARS_4M.fd build/OVMF_VARS_4M.fd
fi

# Start QEMU.
exec qemu-system-x86_64 \
    -machine q35 \
    -m 256M \
    -drive if=pflash,format=raw,unit=0,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd \
    -drive if=pflash,format=raw,unit=1,file=build/OVMF_VARS_4M.fd \
    -cdrom build/PonchikOS.iso \
    -boot order=d \
    -display sdl \
    -serial stdio