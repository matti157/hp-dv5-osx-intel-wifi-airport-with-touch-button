# Porting notes — OS X Lion 10.7.5 (IO80211Family 420.3)

The Lion build shares the source tree with Snow Leopard. Differences are selected by `DV5_LION` and by the include path `compat/apple80211-lion/`; `compat/lion_prefix.h` supplies includes missing from Apple's 10.7 headers. Build: `scripts/build-lion.sh` (see [BUILD](BUILD.md)).

## Test status

Hardware-tested on the HP dv5-1170el with the code **before the rename to 2.0.0**: WPA2 on 5 GHz, scanning, DHCP and traffic (about 41 Mbit/s down, 20 up on the LAN), loading at boot, touch button and LED, reconnection after restart. Not tested: sleep/wake, unloading. The renamed binary has not been retested.

## ABI facts read from the installed Lion kext

- IO80211Controller: 434 vtable slots (394 from IOEthernetController), object size 352. New slots 394-417, reserved 418-433. `apple80211Request` (slot 400) is pure.
- Compared with 10.6: added `bpfOutputPacket`, `apple80211VirtualRequest`, `useAppleRSNSupplicant(VirtualInterface*)` and virtual-interface methods; `apple80211_ioctl{,_get,_set}` take `IO80211VirtualInterface*`; `outputRaw80211Packet` and `attachInterfaceWithMacAddress` are gone.
- IO80211Interface: 360 slots (340 from IOEthernetInterface), size 552; `output80211Packet` is gone, `setLinkState(IO80211LinkState, unsigned int)`.
- ioctl numbering 1..114. Buffer lengths of the implemented requests match the structures (static assertions in `AirportSTAIOCTL.cpp`). The supported-channel list has 128 entries.
- Scan results are pulled through `apple80211Request(11)`; IE length and pointer are at `0x86` / `0x88`, as in 320.1.

## Scan-multiple request (86)

`apple80211_scan_multiple_data` is 2312 bytes: ssid_count 8, ssids[16] 12, bssid_count 652, bssids[16] 656, scan_type 752, num_channels 768, channels[128] 772. It is only forwarded to the driver if capability bit 22 is set.

## Other changes

`apple80211VirtualRequest` and the virtual-interface `useAppleRSNSupplicant` return unsupported/false. `static inline` variables in `_if_ether.h` are `static`. `compat/sl106compat.cpp` is not linked: Lion exports those symbols and linking them makes kxld fail with duplicate symbols. The `iwn` interrupt source is disabled and removed on detach, and the scan timer is stopped first.

## Checks without loading

`kextutil -n -t`, a full kxld link (`kextutil -n -s <dir> -a <id>@<address>`), which catches duplicate symbols that compile and link do not, `kextlibs -undef-symbols`, and a comparison of vtable slot counts and object sizes with the system's classes.

## Known limits

- SCANCACHE_CLEAR (90) has no dispatch case; ROAM_THRESH (80) and virtual interfaces are not implemented (no AirDrop/P2P). Scan-multiple sends no directed probe, so hidden networks are not searched.
- Hot unload is untested.
- `apple80211_assoc_data` is 384 bytes on Lion and 388 here: `ad_flags`, never read by the driver, is misplaced.
- Message codes, capability bits and enum values are assumed unchanged from 10.6, except link states.
