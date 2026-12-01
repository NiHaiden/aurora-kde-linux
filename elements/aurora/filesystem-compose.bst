# SPDX-License-Identifier: BSD-2-Clause

# Replaces kde-linux's os/filesystem-compose.bst (see elements/kde-linux.bst overrides).
# Keep build-depends and config in sync with kde-linux/elements/os/filesystem-compose.bst.
kind: compose

build-depends:
- kde-linux.bst:os/btrfs-migrator.bst
- kde-linux.bst:os/run0-sudo-shim.bst
- kde-linux.bst:os/etc-factory.bst
- kde-linux.bst:os/kde-linux-sysupdated.bst
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:os/deps.bst
- kde-linux.bst:os/initial-scripts.bst
- aurora/os-release.bst
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:public-stacks/runtime-gnu.bst
- kde-linux.bst:kde-linux-packages.bst:components/debian.bst
- aurora/deps.bst

config:
  exclude:
  - debug
  - doc
  - tests
  - shells
  - static-blocklist
  include-orphans: True
