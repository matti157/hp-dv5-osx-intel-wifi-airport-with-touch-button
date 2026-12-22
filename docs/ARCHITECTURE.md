# Architecture and port notes

## Layers

1. `src/WiFiHpDV5Intel5XXXWithButton/`: the OS X AirPort controller, interface and station request dispatcher. OS X submits scan, radio and association requests using the historical Apple80211 structures.
2. `compat/apple80211-sl/`, `compat/apple80211-lion/` and the shared `compat/apple80211/`: IO80211 declarations, chosen with `-I` by the build scripts. Lion-only code is selected by `DV5_LION`; see [Lion porting notes](PORTING-LION.md). The tested IO80211Family 320.1 x86_64 controller size is `0x158`, interface size `0x210`. Headers for modern macOS are not binary-compatible substitutes.
3. `src/itl80211/`: upstream net80211, mbuf/task compatibility and cryptography. The backend performs WPA2 Personal authentication; OS X recognizes the network port as AirPort.
4. `src/itlwm/hal_iwn/`: Intel 5100 hardware/firmware operations, RF kill and the HP panel GPIO adaptation. Other upstream HAL code is retained because the shared controller's build still references it; it does not expand the supplied plist's hardware match list.
5. `compat/sl106compat.cpp`: substitutions for kernel APIs not exported on Snow Leopard (not linked on Lion, which exports them).
6. `compat/dv5hpwmi.cpp`: HP software WLAN state inspection/restoration through WMI, separate from panel color.

## Important ABI and lifecycle changes

- The complete driver is compiled with `AIRPORT`. That macro changes common node layouts; mixed objects can corrupt kernel memory.
- Snow Leopard scan-result IE length and pointer are at offsets `0x86` and `0x88`. Correct offsets are required to report WPA2 rather than misclassify the scan result.
- Snow Leopard reports WPA2 Personal as upper authentication value `8`; modern enum assumptions must not be substituted.
- Power-management callbacks can arrive while startup is incomplete. Timer initialization precedes interface publication and callbacks guard uninitialized resources. Earlier experimental failures panicked on a null watchdog, not because Intel 5100 lacked firmware.
- The driver clears volatile selection and derived key state on explicit disconnect/radio off. OS X's preferred networks and Keychain remain OS X's responsibility; forgetting a network is not a driver-managed Keychain operation.

## Touch-button path

The tested HP embedded-controller event toggles firmware radio-disable state. `ItlIwn::iwn_intr` observes `IWN_INT_RF_TOGGLED` and `IWN_GP_CNTRL_RFKILL`. The HP GPIO24 output follows physical RF enable. The original three GPIO register values are saved for restoration. Normal updates preserve unrelated bits.

When RF changes, the old running state is stopped before scheduling reinitialization, preventing quick touches from losing the final on state. This does not promise an immediate network association: the OS still has to request a network, and the AP has to respond.

The fixed GPIO I/O base is platform-specific. No portable EC/ACPI discovery mechanism, generic HP product gating or guarantee for other laptops is implemented. Adding other Intel 5XXX matches without separating or validating platform GPIO writes is unsafe.

## Validation boundaries

The original release binary was tested on the named HP laptop, including boot, AirPort recognition, WPA2/DHCP/traffic and physical radio toggles. The public source cleanup removes compile-disabled diagnostic and bisection code and adds explanatory comments. A fresh source build is not automatically a new hardware-verified release. Static linkage validation cannot prove runtime correctness. Release 1.0.1 additionally removes direct experimental logs and suppresses upstream verbose XYLog, including sensitive key diagnostics; explicit failure IOLog messages remain. The cleaned release passed the owner's physical touch-button test and wireless WPA2/traffic validation on the named laptop.
