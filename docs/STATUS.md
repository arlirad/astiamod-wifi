# Wi-Fi module status

- `wifi.km` publishes the Wi-Fi control plane over netlink and owns the
  radio registry (`src/core.cpp`, `src/netlink.cpp`).
- The simulated radio (`src/hwsim.cpp`) and WPA2-PSK supplicant
  (`src/eapol.cpp`, `src/handshake.cpp`, `src/wpa2.cpp`) are covered by
  host unit tests.
- Hardware drivers live in separate modules and depend on `wifi`:
  [astiamod-intel8265](https://github.com/arlirad/astiamod-intel8265) and
  [astiamod-rtl8188cu](https://github.com/arlirad/astiamod-rtl8188cu).
- `wifi` has no hardware match and no module dependencies of its own;
  drivers load it as a dependency and provide the radio through
  `src/include/wifi.hpp`.
