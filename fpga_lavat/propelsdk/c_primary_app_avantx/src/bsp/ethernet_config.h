
/*
 * This file defines constants that control
 * application-configuration
 */

#ifndef ETHERNET_CONFIG_H_
#define ETHERNET_CONFIG_H_
//#include "lwip/opt.h"

/*
 * MAC Address (Software configured)
 * (e.g. 00-01-02-03-04-05)
 */
// TODO : EIC needs to chanage mac addr as per our mac
#define MAC_CFG_MAC_ADDR_UPPER_16	(0x12EF)
#define MAC_CFG_MAC_ADDR_LOWER_32	(0xCDAA5634)


/*
 * IP Addresses when not using DHCP
 */
#if !LWIP_DHCP
/* Host ip-address: 192.168.1.4 */

#define HST_IP_ADDR_0	(192)
#define HST_IP_ADDR_1	(168)
#define HST_IP_ADDR_2	(1)
#define HST_IP_ADDR_3	(4)

/* Gateway IP Address: 192.168.1.1 */
#define GW_IP_ADDR_0	(192)
#define GW_IP_ADDR_1	(168)
#define GW_IP_ADDR_2	(1)
#define GW_IP_ADDR_3	(1)

/* Subnet: 255.255.255.0 */
#define SUBNET_MASK_0	(255)
#define SUBNET_MASK_1	(255)
#define SUBNET_MASK_2	(255)
#define SUBNET_MASK_3	(0)

#endif
#endif /*ETHERNET_CONFIG_H_*/

