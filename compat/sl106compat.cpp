/* Snow Leopard / HP dv5 adaptation by matti157, 2026-12-12.
 * Original authors and licenses are retained below. */
// Compatibilita' di itlwm con Mac OS X 10.6.x (simboli assenti nei KPI di 10.6.8)
#include <sys/kpi_mbuf.h>
#include <IOKit/network/IONetworkController.h>

// XNU (uipc_mbuf.c): mbuf_get_minclsize() == MHLEN + MLEN
extern "C" u_int32_t mbuf_get_minclsize(void)
{
    return (u_int32_t)(mbuf_get_mhlen() + mbuf_get_mlen());
}

// IONetworkController 10.6 non sovrascrive message(): stesso slot di IOService
IOReturn IONetworkController::message(UInt32 type, IOService *provider, void *argument)
{
    return IOService::message(type, provider, argument);
}
