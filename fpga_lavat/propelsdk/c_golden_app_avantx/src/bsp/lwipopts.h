#ifndef LWIPOPTS_H_
#define LWIPOPTS_H_

//#include "lwip/debug.h"
/* Override defaults for LWIP defined in
 * lwip/includes/lwip/opts.h
 * by defining them here as this file is included
 * by opts.h
 */

/* Custom: Use interrupts instead of polling?
 *         Note that as of 24/03/11 this generally results
 *         in worse performance (e.g. more dropped packets).
 */
#define USE_RX_INTERRUPTS      1

/* tcpip_thread options */
#define TCPIP_THREAD_PRIO      1
#define TCPIP_MBOX_SIZE        16
#define TCPIP_THREAD_STACKSIZE (4096)
#define DEFAULT_UDP_RECVMBOX_SIZE TCPIP_MBOX_SIZE

#define NO_SYS              0
#define MEM_ALIGNMENT       4   /* MUST BE 4 */
#define PBUF_LINK_HLEN      16
#define PROFINET_INFO_SIZE  0
#define PBUF_FCS_SIZE       4
#define PBUF_POOL_SIZE      24
#define PBUF_POOL_BUFSIZE   LWIP_MEM_ALIGN_SIZE(1518 + PBUF_FCS_SIZE  + PROFINET_INFO_SIZE)
#define DEFAULT_TCP_RECVMBOX_SIZE   16
#define DEFAULT_ACCEPTMBOX_SIZE     16

#define LWIP_SUPPORT_CUSTOM_PBUF 1

#define LWIP_STATS          0

#define TCP_MSS             1460 /* A *very* conservative default. */



#define LWIP_UDP            1   /* set it to 1 to enable UDP */
#define LWIP_RAW            0   /* set it to 1 to enable raw support */
#define IP_REASSEMBLY       0   /* set it to 1 to enable tcp/ip reassembly */
#define IP_FRAG             0   /* Outgoing fragmentation of IP packets occurs
                                 * when the packet-size exceeds the path maximum
                                 * packet-size (path MTU).  To avoid fragmentation,
                                 * don't allow application OR lwIP to generate packets larger
                                 * than anticipated path maximum transmission unit.
                                 *
                                 * For TCP, setting TCP_MSS to much less than anticipated
                                 * path MTU avoids frag/defrag.  For UDP it depends on app
                                 * and path MTU.  For ping (ICMP), with large payload,
                                 * frag/reass is required.  Some network stacks have
                                 * path MTU discovery capability but not sure if LwIP
                                 * supports it
                                 */
#define IP_OPTIONS          0   /* set it to 1 to allow IP options in hdr */


#define TCP_QUEUE_OOSEQ     1
#define LWIP_COMPAT_SOCKETS  1

#define CHECKSUM_GEN_UDP    0   /* don't generate UDP chksum, if UDP enabled*/
#define CHECKSUM_CHECK_UDP  0   /* check chksum in rx UDP pkts if enabled */



/*
 * TO ENABLE DEBUG YOU NEED TO PERFORM THE FOLLOWING PREPROCESSOR DEFINES
 * IN THE PROJECT SETTINGS (COMPILER SETTINGS) DIALOG):
 *
 * 1. define LWIP_DEBUG preprocessor definition
 *
 * 2. undefine LWIP_NOASSERT preprocessor definition
 *
 * 3. If using JTAG UART (very very slow!), undefine
 *    _MICOCPU_FILESUPPORT_DISABLED_
 *
 * 4. If using RS232 UART (much much fast) undefine
 *    _MICOUART_FILESUPPORT_DISABLED_
 *
 * 5. REMEMBER TO REDIRECT STDIO to RS-232
 *
 */

#ifdef LWIP_DEBUG
/*
 * for a list of options for the flags, please refer to
 * lwip/src/include/lwip/debug.h
 ******************NOTE********************************
 *
 * TO TURN OFF A SPECIFIC DEBUG SOURCE, SET THE VALUE TO
 *   DBG_OFF
 *
 * DO NOT MODIFY DBG_TYPES_ON OR DBG_MIN_LEVEL UNLESS YOU
 * ARE AWARE WHAT YOU'RE DOING!!
 *
 */
//#define DBG_TYPES_ON                    DBG_TRACE
//#define DBG_MIN_LEVEL                   0
#define ETHARP_DEBUG                    LWIP_DBG_ON
//#define NETIF_DEBUG                     LWIP_DBG_ON
//#define PBUF_DEBUG                      LWIP_DBG_ON
//#define API_LIB_DEBUG                   LWIP_DBG_ON
//#define API_MSG_DEBUG                   LWIP_DBG_ON
//#define SOCKETS_DEBUG                   LWIP_DBG_ON
//#define ICMP_DEBUG                      LWIP_DBG_ON
//#define INET_DEBUG                      LWIP_DBG_ON
//#define IP_DEBUG                        LWIP_DBG_ON
//#define IP_REASS_DEBUG                  LWIP_DBG_ON
//#define RAW_DEBUG                       LWIP_DBG_ON
//#define MEM_DEBUG                       LWIP_DBG_ON
//#define MEMP_DEBUG                      LWIP_DBG_ON
//#define SYS_DEBUG                       LWIP_DBG_ON
//#define TCP_DEBUG                       LWIP_DBG_ON
//#define TCP_INPUT_DEBUG                 LWIP_DBG_ON
//#define TCP_FR_DEBUG                    LWIP_DBG_ON
//#define TCP_RTO_DEBUG                   LWIP_DBG_ON
//#define TCP_REXMIT_DEBUG                LWIP_DBG_ON
//#define TCP_CWND_DEBUG                  LWIP_DBG_ON
//#define TCP_WND_DEBUG                   LWIP_DBG_ON
//#define TCP_OUTPUT_DEBUG                LWIP_DBG_ON
//#define TCP_RST_DEBUG                   LWIP_DBG_ON
//#define TCP_QLEN_DEBUG                  LWIP_DBG_ON
//#define UDP_DEBUG                       LWIP_DBG_ON
//#define TCPIP_DEBUG                     LWIP_DBG_ON
//#define PPP_DEBUG                       LWIP_DBG_ON
//#define SLIP_DEBUG                      LWIP_DBG_ON
//#define DHCP_DEBUG                      LWIP_DBG_ON

/* APPLICATION DEBUGGING */
#define HTTPD_DEBUG                     (1)
#endif

// EIC
#define SYS_LIGHTWEIGHT_PROT            1
#define LWIP_SOCKET                     1
#define LWIP_PROVIDE_ERRNO 				1

#define LWIP_NETCONN 					0
#define LWIP_DONT_PROVIDE_BYTEORDER_FUNCTIONS

#define LWIP_NETIF_STATUS_CALLBACK	1
#define LWIP_NETIF_LINK_CALLBACK	1
/* Perform DHCP */
/*#define LWIP_DHCP (1)*/

/* lwIP debug */
#define LWIP_TEST_APPLICATION          0

/* Required by p-net */
#define ETHARP_SUPPORT_VLAN            1
#if LWIP_TEST_APPLICATION
#define LWIP_HOOK_FILENAME             "lwip_test_application.h"
#define LWIP_HOOK_UNKNOWN_ETH_PROTOCOL lwip_test_unknown_eth_proto_hook
#else
//#define LWIP_HOOK_FILENAME             "lwip_hooks.h"
//#define LWIP_HOOK_UNKNOWN_ETH_PROTOCOL lwip_hook_unknown_eth_protocol
#endif
#define SO_REUSE                       1




#endif /*LWIPOPTS_H_*/
