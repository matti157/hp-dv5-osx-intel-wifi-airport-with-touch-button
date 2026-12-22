# Architecture

## Layers

| Path | Role |
| --- | --- |
| `src/WiFiHpDV5Intel5XXXWithButton/` | AirPort controller, interface and request handling |
| `compat/apple80211-sl/`, `compat/apple80211-lion/`, `compat/apple80211/` | IO80211 declarations for each system, and shared ones |
| `src/itl80211/` | net80211, mbuf and task support, cryptography |
| `src/itlwm/hal_iwn/` | Intel 5100 hardware, firmware, RF-kill and the panel light |
| `compat/sl106compat.cpp` | kernel functions missing on Snow Leopard; not linked on Lion |
| `compat/dv5hpwmi.cpp` | HP WLAN software state through WMI |

The other Intel backends (`hal_iwm`, `hal_iwx`) are still compiled because the controller refers to them. They do not add supported cards.

The build scripts choose the headers with `-I`. Lion-only code is under `DV5_LION`.

## ABI and lifecycle

- Snow Leopard uses IO80211Family 320.1: controller size `0x158`, interface size `0x210`. Lion uses 420.3; see [porting notes](PORTING-LION.md). Headers for modern macOS do not fit either one.
- The whole driver is compiled with `AIRPORT`. It changes shared node layouts, so mixing objects built with and without it can corrupt kernel memory.
- In scan results, the IE length is at `0x86` and the pointer at `0x88`. Wrong offsets hide WPA2.
- Snow Leopard reports WPA2 Personal as upper authentication value `8`.
- Power callbacks can arrive during startup, so timers are created before the interface is published.
- Disconnecting or turning the radio off clears the selected network and derived key. OS X keeps its own preferred networks and Keychain entries.
- WPA2 Personal authentication happens in the driver.

## Touch button

The button is not a keyboard key, and its light is not the Intel card's activity LED.

1. The HP embedded controller toggles the hardware radio switch.
2. The card raises an `RF_TOGGLED` interrupt. `ItlIwn::iwn_intr` reads the RF-kill bit in `GP_CNTRL`.
3. The driver drives the light through GPIO24, set as an output, at I/O ports `0x500`, `0x504` and `0x50c`. It changes only bit 24 and restores the saved registers on stop.

Quick touches caused a race: the driver could restart while the old interface still looked running, and then skip the last "radio on". It now stops the old state before it schedules the restart. The network may take a moment to reconnect.

Separately, the HP WMI call `GWLS` reads the WLAN software state, and `SWLS(0x0101)` can re-enable it. These calls do not control the light. The driver uses no `GBBS/NQLB` calls, SMI tricks or Intel LED register `0x94` for the color.

⚠️ The GPIO number, base address and wiring belong to this platform. There is no model check and no discovery. On another laptop, verify them before loading the driver, even if the button looks the same. The same applies before adding other PCI IDs.
