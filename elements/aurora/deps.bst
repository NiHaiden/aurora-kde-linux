# SPDX-License-Identifier: BSD-2-Clause

# The Aurora layer. Everything listed here ends up in the rootfs via aurora/filesystem-compose.bst.
kind: stack

depends:
- aurora/common.bst
- aurora/wallpapers.bst
- aurora/post-mkosi-overrides.bst
- aurora/tailscale.bst
- aurora/tmux.bst
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk-extra.bst:components/fish.bst
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:components/squashfs-tools.bst
