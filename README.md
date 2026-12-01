# Aurora on KDE Linux

[Aurora](https://getaurora.dev)'s customizations ported onto
[KDE Linux](https://kde.org/linux)'s BuildStream edition. The output is an image, not an OCI container.

- `kde-linux/`: pinned submodule of `invent.kde.org/kde-linux/kde-linux` (`buildstream` branch).
  It is used as a BuildStream junction (`elements/kde-linux.bst`) and its mkosi/repart config
  is used to assemble the image.
- `elements/aurora/`: Aurora layer (branding, system files from
  [NiHaiden/common@kde-linux](https://github.com/NiHaiden/common/tree/kde-linux), tooling).
- Junction overrides put the Aurora layer into KDE Linux's rootfs compose and replace `os-release`.

Status: work in progress.
