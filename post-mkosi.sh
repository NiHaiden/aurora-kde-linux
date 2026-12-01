#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
#
# Put Aurora's branding back over the files KDE Linux's mkosi stage overwrites
# (mkosi.extra and mkosi.postinst.chroot run after the BuildStream rootfs):
#   /usr/share/icons/default/index.theme, the breeze-bgrt plymouth watermark,
#   /etc/xdg/kcm-about-distrorc, /etc/issue and /usr/share/pixmaps/kde-linux-logo.png.
# It also adds fish (aurora/deps.bst) to KDE Linux's /etc/shells, so chsh accepts it.
# The Aurora versions come from aurora/post-mkosi-overrides.bst, stashed in the rootfs under
# usr/share/aurora/post-mkosi/ with their final paths. /etc files also go to usr/share/factory/etc,
# which mkosi.finalize.d/99-etc.sh.chroot has already filled from /etc.
# os-release is not handled here; build.sh restores it.
#
# build.sh must run this right after mkosi and before the UKI moves, the ESP and the erofs steps:
#   "$ROOT/post-mkosi.sh" "$OUTPUT"
# Idempotent.
#
# Usage: post-mkosi.sh ROOTFS | post-mkosi.sh --self-test

set -euo pipefail

STASH=usr/share/aurora/post-mkosi

apply() {
    local root=$1
    [ -d "$root/$STASH" ] || { echo "post-mkosi.sh: $root/$STASH missing (aurora/post-mkosi-overrides.bst)" >&2; exit 1; }
    [ -d "$root/usr/share/factory/etc" ] || { echo "post-mkosi.sh: $root/usr/share/factory/etc missing; run after mkosi" >&2; exit 1; }
    cp --recursive --no-preserve=ownership --remove-destination "$root/$STASH/." "$root/"
    if [ -d "$root/$STASH/etc" ]; then
        cp --recursive --no-preserve=ownership --remove-destination "$root/$STASH/etc/." "$root/usr/share/factory/etc/"
    fi
    local shells
    for shells in "$root/etc/shells" "$root/usr/share/factory/etc/shells"; do
        [ -f "$shells" ] || continue
        grep -qx /usr/bin/fish "$shells" || printf '/bin/fish\n/usr/bin/fish\n' >> "$shells"
    done
}

self_test() {
    local t
    t=$(mktemp --directory)
    trap 'rm -rf "$t"' RETURN
    mkdir -p "$t/$STASH/etc/xdg" "$t/$STASH/usr/share/icons/default" "$t/etc/xdg" \
        "$t/usr/share/factory/etc/xdg" "$t/usr/share/icons/default"
    echo 'Name=Aurora' > "$t/$STASH/etc/xdg/kcm-about-distrorc"
    echo 'Inherits=breeze_cursors,breeze-dark' > "$t/$STASH/usr/share/icons/default/index.theme"
    echo 'UseOSReleaseVersion=true' > "$t/etc/xdg/kcm-about-distrorc"
    echo 'UseOSReleaseVersion=true' > "$t/usr/share/factory/etc/xdg/kcm-about-distrorc"
    echo 'Inherits=breeze_cursors' > "$t/usr/share/icons/default/index.theme"
    ln -s /nonexistent "$t/etc/issue" # a symlink must be replaced, not followed
    echo 'Aurora \n \l' > "$t/$STASH/etc/issue"
    echo /usr/bin/zsh | tee "$t/etc/shells" > "$t/usr/share/factory/etc/shells"

    apply "$t"
    apply "$t" # idempotent

    grep -qx 'Name=Aurora' "$t/etc/xdg/kcm-about-distrorc"
    grep -qx 'Name=Aurora' "$t/usr/share/factory/etc/xdg/kcm-about-distrorc"
    grep -qx 'Inherits=breeze_cursors,breeze-dark' "$t/usr/share/icons/default/index.theme"
    [ ! -L "$t/etc/issue" ] && grep -qx 'Aurora \\n \\l' "$t/etc/issue"
    grep -qx 'Aurora \\n \\l' "$t/usr/share/factory/etc/issue"
    [ "$(grep -cx /usr/bin/fish "$t/etc/shells")" = 1 ] && grep -qx /bin/fish "$t/etc/shells"
    [ "$(grep -cx /usr/bin/fish "$t/usr/share/factory/etc/shells")" = 1 ]
    [ ! -e "$t/usr/share/factory/usr" ] # only etc goes to factory
    if (apply "$t/missing") 2>/dev/null; then echo 'expected failure without a stash' >&2; exit 1; fi
    echo 'post-mkosi.sh self-test passed'
}

case "${1:-}" in
    --self-test) self_test ;;
    ""|-*) echo "Usage: $0 ROOTFS | $0 --self-test" >&2; exit 2 ;;
    *) apply "$1" ;;
esac
