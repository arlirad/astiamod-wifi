# astiamod-wifi

The Astia Wi-Fi control-plane module (`wifi.km`): the radio registry,
netlink control plane, WPA2 supplicant helpers, the simulated `hwsim` radio,
and the Realtek RTL8188CU USB driver.

The driver-facing API is in `src/include/wifi.hpp`.  Out-of-tree drivers such
as [astiamod-intel8265](https://github.com/arlirad/astiamod-intel8265) include
it through `ASTIA_WIFI_INCLUDE_DIR` pointing at `src/include`.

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

- `wifi/` - module manifest (`module.yaml`) and kernel CMake integration
- `src/` - control plane, WPA2/EAPOL helpers, hwsim, and `include/wifi.hpp`
- `src/rtl8188cu/` - Realtek RTL8188CU USB driver and bring-up notes
- `tests/` - host unit tests (control plane and RTL8188CU)
- `tools/` - PHY table generator

The kernel must provide the public module and netlink headers under
`include/astia` and compatible DI services (`astia/di/context.hpp`).
