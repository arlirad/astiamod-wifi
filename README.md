# astiamod-wifi

The Astia Wi-Fi control-plane module (`wifi.km`): the radio registry,
netlink control plane, WPA2 supplicant helpers, and the simulated `hwsim`
radio.

Hardware drivers are separate modules that depend on `wifi` and register a
`astia::wifi::device`:

- [astiamod-intel8265](https://github.com/arlirad/astiamod-intel8265)
- [astiamod-rtl8188cu](https://github.com/arlirad/astiamod-rtl8188cu)

The driver-facing API is in `src/include/wifi.hpp`.  Drivers include it
through `ASTIA_WIFI_INCLUDE_DIR` pointing at `src/include`.  The module has no
load-time dependencies of its own; each hardware driver declares the network
stack and bus modules it needs.

## Building

As part of an Astia build (picked up automatically as a sibling checkout, or
explicitly):

    cmake -S <astia> -B build \
          -DASTIA_EXTERNAL_MODULE_REPOS=$PWD

Standalone against an Astia kernel checkout:

    ASTIA_KERNEL_SOURCE_DIR=../astiakrn ./build.sh

Host unit tests:

    ASTIA_KERNEL_SOURCE_DIR=../astiakrn tests/host.sh

## Layout

- `module.yaml` - devd module manifest
- `wifi/` - kernel CMake integration
- `src/` - control plane, WPA2/EAPOL helpers, hwsim, and `include/wifi.hpp`
- `tests/` - host unit tests

The kernel must provide the public module and netlink headers under
`include/astia`.
