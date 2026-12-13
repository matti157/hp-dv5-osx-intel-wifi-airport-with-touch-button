/* Snow Leopard / HP dv5 adaptation by matti157, 2026-12-12.
 * Original authors and licenses are retained below. */
// HP dv5: si presenta al BIOS come driver WMI chiamando \_SB.WMID.GWLS (imposta WAOK=1),
// come fanno il driver HP di Windows e hp-wmi su Linux. Con WAOK=0 il tasto Wi-Fi (_Q15)
// spegne la radio ma la spia resta blu (README sez. 10.7).
#include <IOKit/IOLib.h>
#include <IOKit/acpi/IOACPIPlatformDevice.h>

extern "C" void dv5_hp_wmi_swls(int radio_on);

extern "C" void dv5_hp_wmi_init(void)
{
    IORegistryEntry *e = IORegistryEntry::fromPath("IOACPIPlane:/_SB/WMID");
    IOACPIPlatformDevice *wmid = OSDynamicCast(IOACPIPlatformDevice, e);
    if (!wmid) {
        IOLog("itlwm: dv5 WMID non trovato\n");
        if (e) e->release();
        return;
    }
    OSObject *res = NULL;
    IOReturn r = wmid->evaluateObject("GWLS", &res);
    OSArray *a = OSDynamicCast(OSArray, res);
    OSData *d = a ? OSDynamicCast(OSData, a->getObject(2)) : NULL;
    if (d && d->getLength() >= 4) {
        const UInt8 *b = (const UInt8 *)d->getBytesNoCopy();
        IOLog("itlwm: dv5 WMID.GWLS 0x%x WAB0-3 %02x %02x %02x %02x\n", r, b[0], b[1], b[2], b[3]);
        wmid->setProperty("dv5-GWLS-WAB", d);
        if (!(b[1] & 0x02))
            dv5_hp_wmi_swls(1);
    } else {
        IOLog("itlwm: dv5 WMID.GWLS 0x%x\n", r);
    }
    wmid->setProperty("dv5-GWLS-ret", (unsigned long long)r, 32);
    if (res) res->release();
    e->release();
}

// Sincronizza lo stato software con lo stato hardware del tasto.
// Codifica hp-wmi: maschera nel byte 1, stato nel byte 0.
extern "C" void dv5_hp_wmi_swls(int radio_on)
{
    IORegistryEntry *e = IORegistryEntry::fromPath("IOACPIPlane:/_SB/WMID");
    IOACPIPlatformDevice *wmid = OSDynamicCast(IOACPIPlatformDevice, e);
    if (wmid) {
        OSNumber *arg = OSNumber::withNumber(radio_on ? 0x0101ULL : 0x0100ULL, 32);
        OSObject *params[1] = { arg };
        OSObject *res = NULL;
        IOReturn r = wmid->evaluateObject("SWLS", &res, params, 1);
        if (res) res->release();
        if (arg) arg->release();
        res = NULL;
        IOReturn r2 = wmid->evaluateObject("GWLS", &res);
        OSArray *a = OSDynamicCast(OSArray, res);
        OSData *d = a ? OSDynamicCast(OSData, a->getObject(2)) : NULL;
        if (d) wmid->setProperty(radio_on ? "dv5-WAB-dopo-on" : "dv5-WAB-dopo-off", d);
        wmid->setProperty("dv5-SWLS-ret", (unsigned long long)r, 32);
        IOLog("itlwm: dv5 SWLS(%s) 0x%x radio %s, GWLS 0x%x\n",
            radio_on ? "0x0101" : "0x0100", r, radio_on ? "on" : "off", r2);
        if (res) res->release();
    }
    if (e) e->release();
}
