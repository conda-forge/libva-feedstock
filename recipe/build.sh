#!/bin/bash
set -e -x

mkdir -pm755 build
pushd build

export XDG_DATA_DIRS="${XDG_DATA_DIRS:+${XDG_DATA_DIRS}:}:${PREFIX}/share:${BUILD_PREFIX}/share"
export PKG_CONFIG_PATH="${PKG_CONFIG_PATH:+${PKG_CONFIG_PATH}:}${PREFIX}/lib/pkgconfig:${BUILD_PREFIX}/lib/pkgconfig"

export PKG_CONFIG="$(which pkg-config)"

# Keep environment drivers first, followed by the target's Debian multiarch directory.
driverdir="${PREFIX}/lib/dri"
case "${target_platform}" in
    linux-64)      driverdir+=:/usr/lib/x86_64-linux-gnu/dri ;;
    linux-aarch64) driverdir+=:/usr/lib/aarch64-linux-gnu/dri ;;
    linux-ppc64le) driverdir+=:/usr/lib/powerpc64le-linux-gnu/dri ;;
    linux-riscv64) driverdir+=:/usr/lib/riscv64-linux-gnu/dri ;;
esac

# Fedora loads optional drivers before the default driver with the same name.
driverdir+=:/usr/lib64/dri-nonfree:/usr/lib64/dri-freeworld:/usr/lib64/dri
driverdir+=:/usr/lib/dri

meson setup ${MESON_ARGS} -Ddriverdir="${driverdir}" ..

ninja
ninja install

popd
