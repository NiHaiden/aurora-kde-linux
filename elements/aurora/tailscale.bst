# SPDX-License-Identifier: BSD-2-Clause

# Tailscale client and daemon. Aurora enables tailscaled.service by default (its 89-aurora.preset);
# `ujust toggle-tailscale` writes /etc/systemd/system-preset/50-aurora-tailscale.preset, which sorts first.
# shortcut: prebuilt upstream binary, replace with a source build (cargo2/go_mod_vendor) when upstreaming
# shortcut: x86_64 only, add per-arch sources when another arch is built
kind: manual

build-depends:
- kde-linux.bst:kde-linux-packages.bst:kde-buildstream.bst:freedesktop-sdk.bst:public-stacks/buildsystem-make.bst

# dwz can't handle the Go DWARF in the upstream binaries.
variables:
  strip-binaries: ''

config:
  install-commands:
  - install -Dm755 -t '%{install-root}%{bindir}' tailscale tailscaled
  # The unit and the env file it requires come from the tarball; tailscaled lives in /usr/bin here.
  - |
    sed 's|/usr/sbin/tailscaled|%{bindir}/tailscaled|g' systemd/tailscaled.service > tailscaled.service
    grep -q '^ExecStart=%{bindir}/tailscaled ' tailscaled.service
    install -Dm644 -t '%{install-root}%{indep-libdir}/systemd/system' tailscaled.service
    install -Dm644 systemd/tailscaled.defaults '%{install-root}%{sysconfdir}/default/tailscaled'
    install -d '%{install-root}%{indep-libdir}/systemd/system-preset'
    echo 'enable tailscaled.service' > '%{install-root}%{indep-libdir}/systemd/system-preset/89-aurora-tailscale.preset'
  - install -Dm644 LICENSE '%{install-root}%{datadir}/licenses/tailscale/LICENSE'

sources:
- kind: tar
  url: https://pkgs.tailscale.com/stable/tailscale_1.104.7_amd64.tgz
  ref: e56693ff74a64f2591b7e819c280635a100aae1ddfb0ef058fcd052b7cd8d16c
# The release tarball ships no license file.
- kind: remote
  url: https://raw.githubusercontent.com/tailscale/tailscale/v1.104.7/LICENSE
  ref: a7ca6186a7963a0a60740f6047760eecd7a0234e8c38bd7e1e0bbcb324bda45b
