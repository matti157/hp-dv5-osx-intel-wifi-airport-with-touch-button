/* Forced include for the Lion 10.7 SDK build (scripts/build-lion.sh).
 * MacKernelSDK pulls these in transitively; Apple's 10.7 Kernel.framework does not. */
#ifndef DV5_LION_PREFIX_H
#define DV5_LION_PREFIX_H
#include <stdint.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <net/ethernet.h>
typedef struct ether_header ether_header_t;
/* link status bit added after 10.7 SDK (value as in MacKernelSDK); Lion ignores it */
#define kIONetworkLinkNoNetworkChange 0x00000004
#ifndef SIZE_MAX
#define SIZE_MAX (~(size_t)0)
#endif
#ifndef offsetof
#define offsetof(type, member) __builtin_offsetof(type, member)
#endif
#endif
