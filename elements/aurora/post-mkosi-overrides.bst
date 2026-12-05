# SPDX-License-Identifier: BSD-2-Clause

# Aurora versions of files that KDE Linux's mkosi stage (mkosi.extra, mkosi.postinst.chroot) overwrites
# after the BuildStream rootfs. They are stashed under %{stash} with their final paths;
# post-mkosi.sh copies them back over the mkosi output.
kind: manual

build-depends:
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:public-stacks/buildsystem-make.bst
- aurora/common.bst
- aurora/os-release.bst

variables:
  stash: '%{datadir}/aurora/post-mkosi'

config:
  install-commands:
  - |
    stash='%{install-root}%{stash}'
    for f in etc/issue etc/xdg/kcm-about-distrorc usr/share/icons/default/index.theme; do
      install -Dm644 "/$f" "$stash/$f"
    done
    # mkosi.postinst.chroot deletes every plymouth theme but breeze-bgrt, including the spinner one Aurora's watermark is in.
    install -Dm644 /usr/share/plymouth/themes/spinner/watermark.png "$stash/usr/share/plymouth/themes/breeze-bgrt/watermark.png"
    # KDE Linux's logo pixmap; Aurora's os-release uses LOGO=distributor-logo, this covers anything using the path.
    install -Dm644 /usr/share/pixmaps/system-logo.png "$stash/usr/share/pixmaps/kde-linux-logo.png"
    grep -q '^Name=Aurora$' "$stash/etc/xdg/kcm-about-distrorc"
    grep -q '^Aurora ' "$stash/etc/issue"
