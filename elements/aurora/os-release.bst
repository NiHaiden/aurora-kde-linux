# SPDX-License-Identifier: BSD-2-Clause

# Replaces kde-linux's os/os-release.bst (see elements/kde-linux.bst overrides).
# ID, IMAGE_ID, IMAGE_VERSION and the KDE_LINUX_* keys must stay as kde-linux sets them:
# KDE Linux's generators, rootfs-transition, calamares, set-nextroot.sh and kde-linux-sysupdated
# read them. VARIANT_ID is the %W in sysupdate transfers and the path kde-linux-sysupdated asks
# kde-linux-images.s3.kde.org for, so it must not be a KDE Linux edition name.
# build.sh restores this file over the one mkosi.postinst.chroot writes.
kind: manual

(@):
- include/aurora-image.yml

build-depends:
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:public-stacks/runtime-gnu.bst

variables:
  strip-binaries: ''

environment:
  INSTALL_ROOT: '%{install-root}'

config:
  install-commands:
  - |
    install -d "$INSTALL_ROOT/usr/lib"
    install -d "$INSTALL_ROOT/usr/lib/kde-linux"
    install -d "$INSTALL_ROOT/etc"
    cat > "$INSTALL_ROOT/usr/lib/os-release" <<EOF
    NAME="Aurora"
    PRETTY_NAME="Aurora (KDE Linux)"
    ID="kde-linux"
    DEFAULT_HOSTNAME="aurora"
    VERSION="%{aurora-version}"
    VERSION_ID="%{aurora-image-version}"
    BUILD_ID="%{aurora-build-id}"
    ANSI_COLOR="38;2;61;174;233"
    HOME_URL="https://getaurora.dev"
    DOCUMENTATION_URL="https://docs.getaurora.dev"
    SUPPORT_URL="https://github.com/NiHaiden/aurora-kde-linux/issues"
    BUG_REPORT_URL="https://github.com/NiHaiden/aurora-kde-linux/issues"
    LOGO="distributor-logo"
    IMAGE_ID="kde-linux"
    IMAGE_VERSION="%{aurora-image-version}"
    VARIANT="Aurora"
    VARIANT_ID="aurora"
    KDE_LINUX_COMMIT_SHA="%{aurora-commit-sha}"
    KDE_LINUX_COMMIT_SHORT_SHA="%{aurora-commit-short-sha}"
    KDE_LINUX_CI_URL="%{aurora-ci-url}"
    KDE_LINUX_SYSUPDATE_ENDPOINT="sysupdate/v2"
    EOF
    cp "$INSTALL_ROOT/usr/lib/os-release" "$INSTALL_ROOT/usr/lib/kde-linux/os-release"
    ln -sf ../usr/lib/os-release "$INSTALL_ROOT/etc/os-release"
    printf 'Aurora \\n \\l\n' > "$INSTALL_ROOT/etc/issue"
    printf 'Aurora %%h\n' > "$INSTALL_ROOT/etc/issue.net"
