# SPDX-License-Identifier: BSD-2-Clause

# Interactive prompts for shell scripts; ujust recipes use it.
# shortcut: prebuilt upstream binary, replace with a source build (cargo2/go_mod_vendor) when upstreaming
# shortcut: x86_64 only, add per-arch sources when another arch is built
kind: manual

build-depends:
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:public-stacks/buildsystem-make.bst

config:
  install-commands:
  - install -Dm755 gum '%{install-root}%{bindir}/gum'
  - install -Dm644 LICENSE '%{install-root}%{datadir}/licenses/gum/LICENSE'

sources:
- kind: tar
  url: github:charmbracelet/gum/releases/download/v2.0.2/gum_2.0.2_Linux_x86_64.tar.gz
  ref: d842e06d93dbed90af48cb8dd10698db6f22e331fc40346bb37bbc753109edc2
