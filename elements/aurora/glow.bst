# SPDX-License-Identifier: BSD-2-Clause

# Terminal markdown renderer; ublue-motd uses it.
# shortcut: prebuilt upstream binary, replace with a source build (cargo2/go_mod_vendor) when upstreaming
# shortcut: x86_64 only, add per-arch sources when another arch is built
kind: manual

build-depends:
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:public-stacks/buildsystem-make.bst

config:
  install-commands:
  - install -Dm755 glow '%{install-root}%{bindir}/glow'
  - install -Dm644 LICENSE '%{install-root}%{datadir}/licenses/glow/LICENSE'

sources:
- kind: tar
  url: github:charmbracelet/glow/releases/download/v3.1.0/glow_3.1.0_Linux_x86_64.tar.gz
  ref: cd7d25a9dda31e658b543b22628838f84fb4752d531ddbef882c3ef8133096d7
