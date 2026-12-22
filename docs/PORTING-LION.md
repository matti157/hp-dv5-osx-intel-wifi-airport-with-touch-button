# Lion porting notes

For developers. The Lion build targets IO80211Family 420.3 (10.7.5, x86_64). It uses the headers in `compat/apple80211-lion/`, the includes in `compat/lion_prefix.h` and the `DV5_LION` define. Test status is in the [README](../README.md#compatibility).

The layouts below were read from the installed Lion kext. No Apple Lion header was used.

## Classes

| Class | vtable slots | Object size |
| --- | --- | --- |
| IO80211Controller | 434 (394 from IOEthernetController; new 394–417, reserved 418–433) | 352 |
| IO80211Interface | 360 (340 from IOEthernetInterface) | 552 |

Changes from 10.6:

- `apple80211Request` (slot 400) is pure virtual.
- Added: `bpfOutputPacket`, `apple80211VirtualRequest`, `useAppleRSNSupplicant(IO80211VirtualInterface*)` and virtual-interface methods.
- `apple80211_ioctl`, `_get` and `_set` take an `IO80211VirtualInterface*`.
- Removed: `outputRaw80211Packet`, `attachInterfaceWithMacAddress`, `output80211Packet`.
- `setLinkState` takes `(IO80211LinkState, unsigned int)`.

The virtual-interface methods of this driver return unsupported or false.

## Requests

- ioctl numbers run from 1 to 114. Static assertions in `AirportSTAIOCTL.cpp` check the buffer sizes.
- The supported-channel list has 128 entries.
- Scan results are read with `apple80211Request(11)`; IE offsets are the same as on 10.6.
- Scan-multiple (86) is sent only if capability bit 22 is set. Its structure is 2312 bytes: `ssid_count` 8, `ssids[16]` 12, `bssid_count` 652, `bssids[16]` 656, `scan_type` 752, `num_channels` 768, `channels[128]` 772.

## Other differences

- `static inline` variables in `_if_ether.h` are plain `static`.
- `compat/sl106compat.cpp` is not linked. Lion exports the same symbols, and kxld rejects the duplicates.
- On detach, the scan timer is stopped and the `iwn` interrupt source is removed.

## Checking a change without loading it

Run `kextutil -n -t`, then a full link with `kextutil -n -s <dir> -a <id>@<address>`. The second finds duplicate symbols that compiling misses. Also run `kextlibs -undef-symbols`, and compare vtable slot counts and object sizes with the system classes.

## Open points

- `SCANCACHE_CLEAR` (90) has no dispatch case. `ROAM_THRESH` (80) and virtual interfaces are not implemented.
- Scan-multiple sends no directed probe.
- `apple80211_assoc_data` is 384 bytes on Lion and 388 here. Only `ad_flags`, which the driver never reads, is misplaced.
- Message codes, capability bits and enum values are assumed to match 10.6, except link states.
