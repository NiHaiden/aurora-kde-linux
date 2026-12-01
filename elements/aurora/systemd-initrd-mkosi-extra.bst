# SPDX-License-Identifier: BSD-2-Clause
# SPDX-FileCopyrightText: 2026 Aleix Pol <aleixpol@kde.org>
# SPDX-FileCopyrightText: 2026 Harald Sitter <sitter@kde.org>

# Replaces kde-linux's os/systemd-initrd-mkosi-extra.bst (see elements/kde-linux.bst overrides) so the
# initrd's plymouth theme shows Aurora's watermark. Keep in sync with
# kde-linux/elements/os/systemd-initrd-mkosi-extra.bst; only the kde-linux.bst: prefixes, the source path
# and the last install command differ.
kind: manual

build-depends:
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:public-stacks/runtime-gnu.bst
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:bootstrap/stripper.bst
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:components/binutils.bst # for objdump
- aurora/post-mkosi-overrides.bst # Aurora's plymouth watermark

depends:
- kde-linux.bst:os/btrfs-migrator.bst
- kde-linux.bst:os/etc-factory.bst
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:components/btrfs-progs.bst # runtime dep of btrfs stuff

config:
  install-commands:
  - |
    install -d "%{install-root}/usr/lib"
    install -d "%{install-root}/usr/lib/udev/rules.d"
    install -d "%{install-root}/usr/lib/systemd/system-generators"
    install -d "%{install-root}/usr/lib/systemd/system/local-fs-pre.target.wants"
    install -d "%{install-root}/etc/plymouth"
    install -d "%{install-root}/usr/share/plymouth/themes"
    cp -a mkosi-extra-src/usr/lib/rootfs-transition "%{install-root}/usr/lib/rootfs-transition"
    cp -a mkosi-extra-src/usr/lib/systemd/system-generators/00-kde-linux-os-release "%{install-root}/usr/lib/systemd/system-generators/00-kde-linux-os-release"
    cp -a mkosi-extra-src/usr/lib/systemd/system-generators/kde-linux-live-generator "%{install-root}/usr/lib/systemd/system-generators/kde-linux-live-generator"
    cp -a mkosi-extra-src/usr/lib/systemd/system-generators/kde-linux-mount-generator "%{install-root}/usr/lib/systemd/system-generators/kde-linux-mount-generator"
    cp -a mkosi-extra-src/usr/lib/systemd/system/local-fs-pre.target.wants/etc-factory.service "%{install-root}/usr/lib/systemd/system/local-fs-pre.target.wants/etc-factory.service"
    cp -a mkosi-extra-src/usr/share/plymouth/plymouthd.defaults "%{install-root}/etc/plymouth/plymouthd.conf"
    cp -a mkosi-extra-src/usr/share/plymouth/themes/breeze-bgrt "%{install-root}/usr/share/plymouth/themes/breeze-bgrt"
    install -m644 /usr/share/aurora/post-mkosi/usr/share/plymouth/themes/breeze-bgrt/watermark.png "%{install-root}/usr/share/plymouth/themes/breeze-bgrt/watermark.png"

sources:
- kind: local
  path: kde-linux/mkosi.extra
  directory: mkosi-extra-src
