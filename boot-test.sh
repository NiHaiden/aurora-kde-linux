#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
#
# Boot the newest ISO headless in QEMU/KVM + OVMF on the host and save screenshots.
#   ./boot-test.sh [ISO] [SECONDS]   (default: newest _build/kde-linux/mkosi.output/*.iso, 240s)
# Screenshots: _build/boot-test/screen-<seconds>.png, serial log: _build/boot-test/serial.log.
# KEEP=1 leaves the VM running; its serial console is the socket _build/boot-test/serial.sock
# (e.g. socat -,raw,echo=0 unix-connect:_build/boot-test/serial.sock). Stop it with kill $(cat _build/boot-test/qemu.pid).

set -euo pipefail
cd "$(dirname "$(readlink --canonicalize "$0")")"

ISO=${1:-$(ls -t _build/kde-linux/mkosi.output/*.iso | head -n1)}
SECONDS_TOTAL=${2:-240}
OUT=_build/boot-test
OVMF_CODE=${OVMF_CODE:-/usr/share/edk2/ovmf/OVMF_CODE.fd}
OVMF_VARS=${OVMF_VARS:-/usr/share/edk2/ovmf/OVMF_VARS.fd}

rm -rf "$OUT"
mkdir -p "$OUT"
cp "$OVMF_VARS" "$OUT/vars.fd"

qemu-system-x86_64 \
    -enable-kvm -machine q35 -cpu host -m 6G -smp 4 \
    -drive if=pflash,format=raw,readonly=on,file="$OVMF_CODE" \
    -drive if=pflash,format=raw,file="$OUT/vars.fd" \
    -drive if=virtio,format=raw,readonly=on,file="$ISO" \
    -device virtio-vga -display none \
    -chardev socket,id=serial0,path="$OUT/serial.sock",server=on,wait=off,logfile="$OUT/serial.log" \
    -serial chardev:serial0 \
    -qmp unix:"$OUT/qmp.sock",server=on,wait=off \
    -pidfile "$OUT/qemu.pid" -daemonize

[ "${KEEP:-0}" = 1 ] || trap 'kill "$(cat "$OUT/qemu.pid")" 2>/dev/null || true' EXIT

for ((t = 30; t <= SECONDS_TOTAL; t += 30)); do
    sleep 30
    printf '{"execute":"qmp_capabilities"}\n{"execute":"screendump","arguments":{"filename":"%s"}}\n' \
        "$PWD/$OUT/screen.ppm" | socat - unix-connect:"$OUT/qmp.sock" > /dev/null
    sleep 1
    magick "$OUT/screen.ppm" "$OUT/screen-$t.png"
done
ls "$OUT"
