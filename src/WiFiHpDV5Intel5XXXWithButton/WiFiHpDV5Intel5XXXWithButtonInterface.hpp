/* Snow Leopard / HP dv5 adaptation by matti157, 2026-12-12.
 * Original authors and licenses are retained below. */
//
//  WiFiHpDV5Intel5XXXWithButtonInterface.hpp
//  WiFiHpDV5Intel5XXXWithButton
//
//  Created by qcwap on 2020/9/7.
//  Copyright © 2020 钟先耀. All rights reserved.
//

#ifndef WiFiHpDV5Intel5XXXWithButtonInterface_hpp
#define WiFiHpDV5Intel5XXXWithButtonInterface_hpp

#include "Airport/Apple80211.h"
#include <IOKit/IOLib.h>
#include <libkern/OSKextLib.h>
#include <sys/kernel_types.h>
#include <HAL/ItlHalService.hpp>

class WiFiHpDV5Intel5XXXWithButtonInterface : public IO80211Interface {
    OSDeclareDefaultStructors(WiFiHpDV5Intel5XXXWithButtonInterface)
    
public:
    virtual UInt32   inputPacket(
                                 mbuf_t          packet,
                                 UInt32          length  = 0,
                                 IOOptionBits    options = 0,
                                 void *          param   = 0 ) override;

    bool init(IO80211Controller *controller);
};

#endif /* WiFiHpDV5Intel5XXXWithButtonInterface_hpp */
