# Build environment for aurora-kde-linux, mirroring KDE Linux's CI VM
# (kde-linux/bootstrap.sh + the before_script in kde-linux/.gitlab-ci.yml).
FROM docker.io/library/archlinux:latest

# The docker image ships a pacman.conf with NoExtract rules (no man pages, locales, ...);
# restore the stock one like bootstrap.sh does. Keep pacman's download sandbox off, it needs
# Landlock which container builds don't allow.
RUN pacman-key --init && pacman-key --populate \
 && pacman --sync --refresh --noconfirm --downloadonly pacman \
 && mkdir /tmp/pacman \
 && tar --extract --file "$(printf '%s\n' /var/cache/pacman/pkg/pacman-[0-9]*.pkg.tar.zst | sort -V | tail -n 1)" --directory /tmp/pacman \
 && cp /tmp/pacman/etc/pacman.conf /etc/pacman.conf \
 && sed -i '/^\[options\]/a DisableSandbox' /etc/pacman.conf \
 && rm -rf /tmp/pacman

# Package list from kde-linux/bootstrap.sh (minus mkosi, installed from git below),
# plus mtools (CI before_script) and bubblewrap/fuse3 for BuildStream's buildbox sandbox.
RUN pacman --sync --refresh --noconfirm --sysupgrade \
    arch-install-scripts \
    base-devel \
    btrfs-progs \
    bubblewrap \
    clang \
    compsize \
    cpio \
    dosfstools \
    duperemove \
    erofs-utils \
    flatpak \
    fuse3 \
    git \
    go \
    lzip \
    mtools \
    openssh \
    python-pip \
    qemu-base \
    qemu-img \
    rsync \
    rust \
    squashfs-tools \
    systemd \
    transmission-cli \
    tree \
    ukify \
    wget \
    zstd \
 && pacman --sync --clean --clean --noconfirm

# requests: needed by buildstream-plugins-community (preinstalled on the KDE CI VM).
RUN pip install --break-system-packages --no-cache-dir \
    git+https://github.com/systemd/mkosi.git \
    'BuildStream>=2.7' buildstream-plugins dulwich tomlkit requests \
 && mkosi --version && bst --version

RUN GOBIN=/usr/local/bin go install github.com/folbricht/desync/cmd/desync@latest \
 && rm -rf /root/go /root/.cache/go-build

WORKDIR /src
