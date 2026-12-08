/*
 * tcp_echoserver.h
 *
 *  Created on: 24-Jan-2024
 *      Author: 147016
 */

#ifndef TCP_ECHOSERVER_H_
#define TCP_ECHOSERVER_H_

void tcp_echoserver_init(void);

#define LWIP_IPV4 					1
#define USE_ETHERNET 				1

void test_netif_init(void);
err_t ethernetif_init(struct netif *netif);
err_t ethernet_input(struct pbuf *p, struct netif *netif);

#endif /* TCP_ECHOSERVER_H_ */
