#!/bin/sh
# Host-side unit tests for the Wi-Fi control plane and RTL8188CU driver.
set -eu

root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
kernel=${ASTIA_KERNEL_SOURCE_DIR:-$root/../astiakrn}
build=${WIFI_HOST_BUILD:-$root/build-host}
cxx=${CXX:-g++}
cxxflags=${CXXFLAGS:-}

if [ ! -f "$kernel/include/astia/common.hpp" ]; then
    echo "Astia kernel headers missing: $kernel" >&2
    exit 1
fi

set -- \
    -DASTIA_KERNEL_SOURCE_DIR="$kernel" \
    -DARCH="${ARCH:-x86_64}" \
    -DASTIA_BUILD_TESTS=ON \
    -DCMAKE_CXX_COMPILER="$cxx"

if [ -n "$cxxflags" ]; then
    flags=$(printf '%s\n' "$cxxflags" | sed 's/ /;/g')
    set -- "$@" \
        -DASTIA_HOST_SANITIZER_COMPILE_OPTIONS="$flags" \
        -DASTIA_HOST_SANITIZER_LINK_OPTIONS="$flags"
fi

cmake -S "$root" -B "$build" -G Ninja "$@"
cmake --build "$build" --parallel \
    "${JOBS:-$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 1)}" \
    --target \
    wifi_unit_target \
    wifi_wpa2_unit_target \
    rtl8188cu_chip_unit_target \
    rtl8188cu_firmware_unit_target \
    rtl8188cu_loader_unit_target \
    rtl8188cu_mac_init_unit_target \
    rtl8188cu_phy_init_unit_target \
    rtl8188cu_efuse_unit_target \
    rtl8188cu_usb_data_unit_target

ctest --test-dir "$build" --output-on-failure -R '^(wifi_|rtl8188cu_)'
