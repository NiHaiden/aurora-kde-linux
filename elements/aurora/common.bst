# SPDX-License-Identifier: BSD-2-Clause

# Aurora's shared system files (ujust, motd, setup services, Plasma look-and-feel and defaults,
# logos, presets) from the kde-linux branch of NiHaiden/common, installed by its kde-linux/install.sh.
# The base image only; install.sh --dx adds the developer edition files.
kind: manual

build-depends:
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:public-stacks/buildsystem-make.bst
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:components/python3.bst
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:components/librsvg.bst
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:components/gzip.bst

# Tools the installed scripts call that KDE Linux does not ship.
depends:
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk-extra.bst:components/just.bst
- aurora/gum.bst
- aurora/glow.bst
- aurora/nerd-fonts-symbols.bst

config:
  install-commands:
  # install.sh only warns without rsvg-convert; the logo PNGs (system-logo.png, plymouth watermark) are required.
  - command -v rsvg-convert
  - bash kde-linux/install.sh '%{install-root}'
  # KDE Linux seeds /var/lib/flatpak from /usr/share/factory/var/lib/flatpak (tmpfiles C), and
  # mkosi.finalize.d/99-var.sh.chroot fills that from /var/lib/flatpak. Aurora's tmpfiles L lines link
  # /var/lib/flatpak/overrides/* to the factory copies, so that copy fails ("are the same file").
  # Ship the overrides as real files in /var/lib/flatpak instead.
  - |
    mkdir -p '%{install-root}/var/lib/flatpak'
    mv '%{install-root}/usr/share/factory/var/lib/flatpak/overrides' '%{install-root}/var/lib/flatpak/overrides'
    rmdir -p --ignore-fail-on-non-empty '%{install-root}/usr/share/factory/var/lib/flatpak'
    for app in steam krita firefox bazaar; do
      rm '%{install-root}/usr/lib/tmpfiles.d/'"$app"'-flatpak.conf'
    done
    ! grep -rs '/var/lib/flatpak/overrides' '%{install-root}/usr/lib/tmpfiles.d'

sources:
- kind: git_repo
  url: github:NiHaiden/common.git
  track: kde-linux
  ref: v2026.11-44-ga3e28d58b3490f2e5edd71341bc8676d07a60410
- kind: git_repo
  # The branding submodule; git_repo does not check out submodules.
  # Keep ref at the commit common's kde-linux branch pins (git -C common ls-tree HEAD branding).
  url: github:get-aurora-dev/branding.git
  directory: branding
  ref: 0063d5ca18e2b7dfddd8af05af86e63604dbb737
