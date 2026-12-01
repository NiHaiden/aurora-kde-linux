# SPDX-License-Identifier: BSD-2-Clause

# KDE Linux (BuildStream edition) from the kde-linux/ submodule.
# The overrides swap in the Aurora os-release and a rootfs compose that adds the Aurora layer;
# every kde-linux element depending on them (filesystem, initrd, systemd-initrd, ...) picks them up.
kind: junction

sources:
- kind: local
  path: kde-linux

config:
  overrides:
    os/os-release.bst: aurora/os-release.bst
    os/filesystem-compose.bst: aurora/filesystem-compose.bst
    os/systemd-initrd-mkosi-extra.bst: aurora/systemd-initrd-mkosi-extra.bst
