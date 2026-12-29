# Wi-Fi module status

- `wifi.km` publishes the Wi-Fi control plane over netlink and owns the
  radio registry (`src/core.cpp`, `src/netlink.cpp`).
- The simulated radio (`src/hwsim.cpp`) and WPA2-PSK supplicant
  (`src/eapol.cpp`, `src/handshake.cpp`, `src/wpa2.cpp`) are covered by
  host unit tests.
- The RTL8188CU USB driver performs USB bind, firmware load, MAC/BB/RF
  bring-up, and EFUSE identity reads; its host tests live in
  `tests/rtl8188cu/`.
- Real 802.11 hardware bring-up (Intel 8265) lives in
  [astiamod-intel8265](https://github.com/arlirad/astiamod-intel8265) and
  uses `src/include/wifi.hpp`.
