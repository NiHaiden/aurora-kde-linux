# SPDX-License-Identifier: BSD-2-Clause

# Nerd Fonts Symbols Only: the glyphs the motd and fastfetch config use.
# shortcut: prebuilt upstream release, replace with a source build when upstreaming
kind: manual

build-depends:
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:public-stacks/buildsystem-make.bst

config:
  install-commands:
  - install -Dm644 -t '%{install-root}%{datadir}/fonts/nerd-fonts' SymbolsNerdFont-Regular.ttf SymbolsNerdFontMono-Regular.ttf
  - install -Dm644 LICENSE '%{install-root}%{datadir}/licenses/nerd-fonts-symbols/LICENSE'

sources:
- kind: tar
  url: github:ryanoasis/nerd-fonts/releases/download/v3.5.1/NerdFontsSymbolsOnly.tar.xz
  base-dir: ''
  ref: 01172f37db8543edb102e5cb5c64101c9f4686630804d49b419aa07b23a69996
