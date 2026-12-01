# SPDX-License-Identifier: BSD-2-Clause

# Aurora wallpapers from ublue-os/artwork, laid out like ../Containerfile in NiHaiden/common:
# /usr/share/backgrounds/aurora/<name> linked into /usr/share/wallpapers, aurora-wallpaper-1 and Aurora
# pointing at the default (aurora-wallpaper-6), default{,-dark}.jxl and default.xml in /usr/share/backgrounds.
# aurora.xml (the target of default.xml) comes from aurora/common.bst.
kind: manual

build-depends:
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:public-stacks/buildsystem-make.bst

variables:
  default-wallpaper: aurora-wallpaper-6

config:
  install-commands:
  - |
    backgrounds='%{install-root}%{datadir}/backgrounds'
    wallpapers='%{install-root}%{datadir}/wallpapers'
    install -d "$backgrounds/aurora" "$wallpapers"
    for dir in */; do
      dir=${dir%/}
      cp -r "$dir" "$backgrounds/aurora/"
      rm -rf "$backgrounds/aurora/$dir/gnome-background-properties"
      ln -s "../backgrounds/aurora/$dir" "$wallpapers/$dir"
    done
    test -f "$backgrounds/aurora/%{default-wallpaper}/contents/images/3840x2160.jxl"
    ln -s %{default-wallpaper} "$backgrounds/aurora/aurora-wallpaper-1"
    ln -s ../backgrounds/aurora/aurora-wallpaper-1 "$wallpapers/aurora-wallpaper-1"
    ln -s ../backgrounds/aurora/%{default-wallpaper} "$wallpapers/Aurora"
    ln -s aurora/%{default-wallpaper}/contents/images/3840x2160.jxl "$backgrounds/default.jxl"
    ln -s aurora/%{default-wallpaper}/contents/images/3840x2160.jxl "$backgrounds/default-dark.jxl"
    ln -s aurora/aurora.xml "$backgrounds/default.xml"

sources:
# The GitHub archive is ~1 GB; only wallpapers/aurora is staged.
- kind: tar
  url: github:ublue-os/artwork/archive/7ef7107b6925ee7d64af4dba978659defe019d6a.tar.gz
  base-dir: '*/wallpapers/aurora'
  ref: 02f1b8f9d3ef221797c36ac555da875dd7c6b6daf114f162a75ef51cfc0b3043
