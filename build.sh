#!/bin/sh
# Build wifi.km against an Astia kernel source tree.
set -eu

root=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
kernel=${ASTIA_KERNEL_SOURCE_DIR:-$root/../astiakrn}
cxx=${CXX:-clang++}
ld=${LD:-ld.lld}
out=${WIFI_BUILD:-$root/build}
arch=${ASTIA_ARCH:-x86_64}

if [ "$arch" != x86_64 ]; then
    echo "wifi: only the x86_64 module ABI is mapped so far (got '$arch')" >&2
    exit 1
fi

if [ ! -f "$kernel/include/astia/module.hpp" ] ||
   [ ! -f "$kernel/include/astia/api/wifi.h" ]; then
    echo "Astia kernel source missing public module/wifi headers: $kernel" >&2
    exit 1
fi

if ! command -v "$ld" >/dev/null 2>&1; then
    echo "linker not found: $ld" >&2
    exit 1
fi

mkdir -p "$out/obj"
objects=
sources="core.cpp hwsim.cpp netlink.cpp wpa2.cpp aes.cpp eapol.cpp handshake.cpp module_main.cpp"
for source in $sources; do
    object=$out/obj/$(basename "$source" .cpp).o
    "$cxx" -std=c++20 -O2 \
        -ffreestanding -fno-builtin -fno-pic -fno-pie \
        -fno-exceptions -fno-rtti -fno-threadsafe-statics \
        -fno-stack-protector -fno-omit-frame-pointer \
        -mno-red-zone -mcmodel=large -mno-sse -mno-mmx -mgeneral-regs-only \
        -fno-asynchronous-unwind-tables -fno-use-cxa-atexit \
        -DASTIA_MODULE_ET_REL=1 -Wall -Wextra -Werror -pedantic \
        -fno-sanitize=all \
        -I"$kernel/include" -I"$kernel/include/arch/$arch" \
        -I"$root/src" -I"$root/src/include" \
        -c "$root/src/$source" -o "$object"
    objects="$objects $object"
done

# shellcheck disable=SC2086
"$ld" -r $objects -o "$out/wifi.km"

echo "built wifi module: $out/wifi.km"
