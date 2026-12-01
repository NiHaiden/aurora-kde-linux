# SPDX-License-Identifier: BSD-2-Clause

# tmux, built from the release tarball (configure is pre-generated).
kind: manual

build-depends:
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:public-stacks/buildsystem-autotools.bst
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:components/pkg-config.bst
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:components/bison.bst

depends:
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:public-stacks/runtime-minimal.bst
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:components/libevent.bst
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:bootstrap/ncurses.bst

config:
  configure-commands:
  - ./configure --prefix=%{prefix} --sysconfdir=%{sysconfdir} --mandir=%{mandir}
  build-commands:
  - make -j%{max-jobs}
  install-commands:
  - make -j1 DESTDIR='%{install-root}' install
  - install -Dm644 COPYING '%{install-root}%{datadir}/licenses/tmux/COPYING'

sources:
- kind: tar
  url: github:tmux/tmux/releases/download/3.8/tmux-3.8.tar.gz
  ref: e79c699c7e949dccd0a4a125e17b8d1261e311b16979dbc8eb34542f3966d82e
