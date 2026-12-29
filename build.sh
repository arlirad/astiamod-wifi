#!/bin/sh
# Build wifi.km against an Astia kernel source tree.
set -eu

root=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
kernel=${ASTIA_KERNEL_SOURCE_DIR:-$root/../astiakrn}
cxx=${CXX:-clang++}
ld=${LD:-ld.lld}
out=${WIFI_BUILD:-$root/build}
arch=${ASTIA_ARCH:-x86_64}

if [ ! -f "$kernel/include/astia/module.hpp" ] ||
   [ ! -f "$kernel/include/astia/api/wifi.h" ]; then
    echo "Astia kernel source missing public module/wifi headers: $kernel" >&2
    exit 1
fi

if ! command -v "$ld" >/dev/null 2>&1; then
    echo "linker not found: $ld" >&2
    exit 1
fi

mkdir -p "$out"
build=$out/cmake

cmake -S "$root" -B "$build" -G Ninja \
    -DASTIA_KERNEL_SOURCE_DIR="$kernel" \
    -DARCH="$arch" \
    -DASTIA_BUILD_TESTS=OFF \
    -DCMAKE_CXX_COMPILER="$cxx" \
    -DCMAKE_LINKER="$ld"

cmake --build "$build" --target wifi_module --parallel \
    "${JOBS:-$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 1)}"

cp "$build/wifi/wifi.km" "$out/wifi.km"

echo "built wifi module: $out/wifi.km"
