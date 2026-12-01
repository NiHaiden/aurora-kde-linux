# Aurora on KDE Linux

[Aurora](https://getaurora.dev)'s customizations ported onto
[KDE Linux](https://kde.org/linux)'s BuildStream edition. The output is an installable ISO plus
systemd-sysupdate artifacts, not an OCI container. The pipeline is KDE Linux's:
BuildStream rootfs → mkosi → erofs → systemd-repart ISO.

## Layout

- `kde-linux/`: pinned submodule of `invent.kde.org/kde-linux/kde-linux` (`buildstream` branch).
  `elements/kde-linux.bst` is a `local` junction over it. Its mkosi/repart config is used to
  assemble the image.
- `elements/kde-linux.bst`: junction overrides replace `os/os-release.bst` with
  `aurora/os-release.bst` and `os/filesystem-compose.bst` with `aurora/filesystem-compose.bst`.
  Every kde-linux element built through `kde-linux.bst:` (filesystem, initrds, ...) uses them.
- `elements/aurora/deps.bst`: the Aurora layer. Add an element to its `depends` and it ends up in
  the rootfs.
- `mkosi.extra/`: copied over kde-linux's `mkosi.extra/` before mkosi runs, so files here
  override KDE Linux's. This includes the sysupdate transfers and a preset that disables
  `kde-linux-sysupdated` (it hard-codes KDE's update server).
- `mkosi.prepare.d/`: extra mkosi prepare scripts, copied into the scratch copy. Currently a
  workaround for upstream breakage: it creates the sysusers groups (utmp) before
  `mkosi.postinst.chroot` runs the fdsdk initial scripts.
- `build.sh`: adapted `kde-linux/build.sh`. `build-in-container.sh` runs it in the Arch builder
  image from `Containerfile.builder`.

## Aurora layer

`elements/aurora/deps.bst` lists everything Aurora adds on top of KDE Linux:

| Element | Installs |
| --- | --- |
| `aurora/common.bst` | Aurora's system files from the `kde-linux` branch of [NiHaiden/common](https://github.com/NiHaiden/common) via its `kde-linux/install.sh`: ujust and the justfiles, motd, the fastfetch config (`/etc/xdg/fastfetch`), the default fish theme (`Aurora.theme`), setup services, presets (`89-aurora.preset`), logos, the Aurora look-and-feel, the branding submodule and Plasma defaults in `/etc/xdg`. It pulls in `just`, `gum`, `glow` and the Nerd Font symbols, which its scripts need |
| `aurora/wallpapers.bst` | `wallpapers/aurora` from [ublue-os/artwork](https://github.com/ublue-os/artwork) in `/usr/share/backgrounds/aurora`, linked into `/usr/share/wallpapers`. The default (`Aurora`, `default.jxl`) is `aurora-wallpaper-6` |
| `aurora/post-mkosi-overrides.bst` | Aurora versions of the files KDE Linux's mkosi stage overwrites, stashed in `/usr/share/aurora/post-mkosi` (see below) |
| `aurora/tailscale.bst` | `tailscale`, `tailscaled` and `tailscaled.service`, enabled by preset like on Aurora |
| `aurora/tmux.bst` | tmux, built from the release tarball |
| `aurora/gum.bst`, `aurora/glow.bst`, `aurora/nerd-fonts-symbols.bst` | Upstream release binaries and fonts |
| fish, squashfs-tools | Existing freedesktop-sdk elements |

`gum`, `glow`, `tailscale` and the Nerd Fonts are prebuilt upstream releases (x86_64 only), marked
`shortcut:` in their elements.

Dropped compared to Aurora: everything Fedora/rpm-ostree/bootc specific (see `kde-linux/exclude.txt` in
common), the developer edition files (`install.sh --dx`), iwd (KDE Linux removes the `af_alg` kernel modules
iwd needs), and the packages from `aurora/build_scripts` that have no element yet.

To add a package, add an element to `deps.bst`. Existing freedesktop-sdk elements are referenced as
`kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:components/<name>.bst`
(or `...:freedesktop-sdk-extra.bst:...`, `...:kde-buildstream.bst:components/...`). For new software, write
an element under `elements/aurora/` and pin its source (`bst source track` or a `ref:` sha256).

KDE Linux's `mkosi.extra` and `mkosi.postinst.chroot` overwrite some Aurora files after BuildStream:
`/usr/share/icons/default/index.theme`, the `breeze-bgrt` plymouth watermark, `/etc/xdg/kcm-about-distrorc`,
`/etc/issue` and `/usr/share/pixmaps/kde-linux-logo.png`. `post-mkosi.sh ROOTFS` copies the stashed Aurora
versions back (and `/etc` files into `/usr/share/factory/etc`). `build.sh` must run it right after mkosi, before the UKI, ESP and erofs steps.
It also adds fish to `/etc/shells`. `./post-mkosi.sh --self-test` tests it on a fake tree.

## Building

Requires rootless podman and `/dev/fuse`.

```sh
git submodule update --init
AURORA_UPDATE_URL=https://example.org/aurora/sysupdate/ ./build-in-container.sh
```

Outputs end up in `_build/kde-linux/mkosi.output/`: `kde-linux_<version>.iso`,
`_root-x86-64.erofs`, `_root-x86-64.caibx` and the UKI `.efi`. The internal artifact names are
still KDE Linux's. Each build deletes the previous build's outputs.
The BuildStream cache goes to `~/.cache/aurora-kde-linux-bst` (override with `BST_CACHE`).
Artifacts are pulled from KDE Linux's cache (`buildstream.conf`).

Environment:

| Variable | Default | Effect |
| --- | --- | --- |
| `AURORA_UPDATE_URL` | `https://updates.invalid/aurora-kde-linux/` (warns) | sysupdate source URL baked into the image. `%W` expands to `VARIANT_ID` (`aurora`) |
| `AURORA_TRACK` | `1` | Track kde-linux's sources like upstream CI does. Keep it on: KDE's cache only has artifacts for the tracked refs, the submodule's pinned refs miss even freedesktop-sdk bootstrap |
| `AURORA_DEBUG_SYSEXT` | `0` | Build the debug symbols sysext |
| `AURORA_TORRENT` | `0` | Create a torrent (webseeds are KDE's mirrors) |

Arguments to `build-in-container.sh` replace the default `./build.sh --force`, e.g.
`./build-in-container.sh bst show kde-linux.bst:os/filesystem.bst`. To run `bst` by hand,
`include/aurora-image.yml` must exist; `build.sh` generates it.

`build.sh` leaves the `kde-linux/` submodule dirty: tracking rewrites refs in its `elements/`
(BuildStream can't track across a junction without `project.refs`), and it writes
`kde-linux/include/kde-linux-image.yml`, which BuildStream parses even though the element using it
is overridden. Don't commit those. Reset with
`git -C kde-linux checkout -- elements && rm kde-linux/include/kde-linux-image.yml`.

mkosi creates files owned by subordinate UIDs. To delete `_build/` use
`podman unshare rm -rf _build`.
