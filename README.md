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
- `build.sh`: adapted `kde-linux/build.sh`. `build-in-container.sh` runs it in the Arch builder
  image from `Containerfile.builder`.

## Building

Requires rootless podman and `/dev/fuse`.

```sh
git submodule update --init
AURORA_UPDATE_URL=https://example.org/aurora/sysupdate/ ./build-in-container.sh
```

Outputs end up in `_build/kde-linux/mkosi.output/`: `kde-linux_<version>.iso`,
`_root-x86-64.erofs`, `_root-x86-64.caibx` and the UKI `.efi`. The internal artifact names are
still KDE Linux's.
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
