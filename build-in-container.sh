#!/bin/bash
# SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
#
# Run ./build.sh (or any command given as arguments) inside the Arch build container
# from Containerfile.builder, with the repo bind-mounted at /src.
#
#   ./build-in-container.sh                 # full image build (./build.sh --force)
#   ./build-in-container.sh bst show kde-linux.bst:os/filesystem.bst
#
# Env: BST_CACHE (host dir for ~/.cache/buildstream, default ~/.cache/aurora-kde-linux-bst),
#      AURORA_* variables are passed through to the container.

set -euo pipefail
cd "$(dirname "$(readlink --canonicalize "$0")")"

IMAGE=localhost/aurora-kde-linux-builder:latest
BST_CACHE=${BST_CACHE:-$HOME/.cache/aurora-kde-linux-bst}
mkdir --parents "$BST_CACHE"

podman build --file Containerfile.builder --tag "$IMAGE" .

tty_flags=()
[ -t 0 ] && tty_flags=(--interactive --tty)

[ $# -gt 0 ] || set -- ./build.sh --force

# --privileged + /dev/fuse: bubblewrap (bst sandbox), buildbox-fuse, mkosi and unshare need
# to create namespaces and mounts. Rootless podman maps container root to the invoking user.
exec podman run --rm "${tty_flags[@]}" \
    --privileged \
    --security-opt label=disable \
    --device /dev/fuse \
    --volume "$PWD:/src" \
    --volume "$BST_CACHE:/root/.cache/buildstream" \
    --volume "$PWD/buildstream.conf:/root/.config/buildstream.conf:ro" \
    --workdir /src \
    --env 'AURORA_*' \
    --env 'CI_*' \
    "$IMAGE" "$@"
