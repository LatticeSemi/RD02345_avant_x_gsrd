/**
 * @file
 * Ethernet Interface Skeleton
 *
 */

/*
 * Copyright (c) 2001-2004 Swedish Institute of Computer Science.
 * All rights reserved.
 *
 * Redistribution and use in source and binary forms, with or without modification,
 * are permitted provided that the following conditions are met:
 *
 * 1. Redistributions of source code must retain the above copyright notice,
 *    this list of conditions and the following disclaimer.
 * 2. Redistributions in binary form must reproduce the above copyright notice,
 *    this list of conditions and the following disclaimer in the documentation
 *    and/or other materials provided with the distribution.
 * 3. The name of the author may not be used to endorse or promote products
 *    derived from this software without specific prior written permission.
 *
 * THIS SOFTWARE IS PROVIDED BY THE AUTHOR ``AS IS'' AND ANY EXPRESS OR IMPLIED
 * WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF
 * MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT
 * SHALL THE AUTHOR BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL,
 * EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT
 * OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
 * INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
 * CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING
 * IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY
 * OF SUCH DAMAGE.
 *
 * This file is part of the lwIP TCP/IP stack.
 *
 * Author: Adam Dunkels <adam@sics.se>
 *
 */

/*
 * This file is a skeleton for developing Ethernet network interface
 * drivers for lwIP. Add code to the low_level functions and do a
 * search-and-replace for the word "ethernetif" to replace it with
 * something that better describes your network interface.
 */

#include "lwip/opt.h"

#if 1 /* don't build, this is only a skeleton, see previous comment */ // EIC added function according to our application and taken changes from demo code

#include "lwip/def.h"
#include "lwip/mem.h"
#include "lwip/pbuf.h"
#include "lwip/stats.h"
#include "lwip/snmp.h"
#include "lwip/ethip6.h"
#include "lwip/etharp.h"
#include "netif/ppp/pppoe.h"

#include "ethernet_config.h"
#include "tse_mac_driver.h"
#include "sgdma_app.h"

#include "ethernet.h"
#include "FreeRTOS.h"
#include "task.h"
#include "plic.h"
#include "arch/sys_arch.h"
#include "sgdma_app.h"

#include "lwip/ip.h"
/* Define those to better describe your network interface. */
#define IFNAME0 'J' /* J15 */
#define IFNAME1 '5'

static unsigned int OutputBuffer[(MAC_CFG_MAX_PKT_SIZE >> 2) + 4];

/* Flags */
#define RX_BIT			1
#define TX_BIT			2
#define TSEMAC_BIT		3

extern sgdma_instance_t sgdma_core;
extern err_t ethernet_input(struct pbuf *p, struct netif *netif);

/* Status register, written to during interrupt */
unsigned int s2mm_status;
s2mm_sts_reg_t s2mm_sts;
extern uint8_t pdm_computation_ongoing;

/**
 * Helper struct to hold private data used to operate your ethernet interface.
 * Keeping the ethernet address of the MAC in this struct is not necessary
 * as it is already kept in the struct netif.
 * But this is only an example, anyway...
 */
struct ethernetif {
  struct eth_addr *ethaddr;
  /* Add whatever per-interface state that is needed here. */
  unsigned int gigabit_mode_enabled; /* 0 => 10/100mbps, 1 => 1000mbps */
};

/* Forward declarations. */
void  ethernetif_input(void * netif);
static struct pbuf * low_level_input(struct netif *netif);

TaskHandle_t h_ethif;

#if USE_RX_INTERRUPTS
static void sgdma_rx_isr (void * ctx)
{
   BaseType_t xHigherPriorityTaskWoken = pdFALSE;

   if (h_ethif != NULL)
   {
	   xTaskNotifyFromISR(h_ethif, RX_BIT, eSetBits, &xHigherPriorityTaskWoken);
	   // Read status to clear interrupt
	   get_sgdma_s2mm_reg_status(&sgdma_core, &s2mm_sts);
	   portYIELD_FROM_ISR( xHigherPriorityTaskWoken );
   }
}

unsigned int mm2s_status = 0;
static void sgdma_tx_isr (void * ctx)
{
   BaseType_t xHigherPriorityTaskWoken = pdFALSE;
   if (h_ethif != NULL)
   {
       printf("\r\nsgdma_tx_isr\r\n");
   }
}

extern tsemac_handle_t tsemac_core;
uint32_t print_tsemac_status, tsemac_status = 0;
void tsemac_isr(void *arg)
{
	BaseType_t xHigherPriorityTaskWoken = pdFALSE;
	xTaskNotifyFromISR(h_ethif, TSEMAC_BIT, eSetBits, &xHigherPriorityTaskWoken);
	ethernet_get_mac_interrupt_status(&tsemac_core, &tsemac_status);
	ethernet_clear_mac_interrupt_status(&tsemac_core, tsemac_status);
	printf("\r\ntsemac isr: 0x%08x, receiving FIFO is filling up fast. Configure the tx_rx_ctrl register to filter out unnecessary packet.\r\n", tsemac_status);
	portYIELD_FROM_ISR( xHigherPriorityTaskWoken );
}
#endif

/**
 * In this function, the hardware should be initialized.
 * Called from ethernetif_init().
 *
 * @param netif the already initialized lwip network interface structure
 *        for this ethernetif
 */
struct netif *netif_ext;
static void
low_level_init(struct netif *netif)
{
  struct ethernetif *ethernetif = netif->state;

  /* set MAC hardware address length */
  netif->hwaddr_len = ETHARP_HWADDR_LEN;

  /* set MAC hardware address */
  /* get MAC hardware address */
  netif->hwaddr[0] = (char)(MAC_CFG_MAC_ADDR_UPPER_16 >> 8);
  netif->hwaddr[1] = (char)(MAC_CFG_MAC_ADDR_UPPER_16);
  netif->hwaddr[2] = (char)(MAC_CFG_MAC_ADDR_LOWER_32 >> 24);
  netif->hwaddr[3] = (char)(MAC_CFG_MAC_ADDR_LOWER_32 >> 16);
  netif->hwaddr[4] = (char)(MAC_CFG_MAC_ADDR_LOWER_32 >> 8);
  netif->hwaddr[5] = (char)(MAC_CFG_MAC_ADDR_LOWER_32);


  /* maximum transfer unit */
  netif->mtu = 1518;

  /* device capabilities */
  /* don't set NETIF_FLAG_ETHARP if this device is not an ethernet one */
  netif->flags = NETIF_FLAG_BROADCAST | NETIF_FLAG_ETHARP | NETIF_FLAG_LINK_UP;
  //netif->flags = NETIF_FLAG_BROADCAST;

#if LWIP_IPV6 && LWIP_IPV6_MLD
  /*
   * For hardware/netifs that implement MAC filtering.
   * All-nodes link-local is handled by default, so we must let the hardware know
   * to allow multicast packets in.
   * Should set mld_mac_filter previously. */
  if (netif->mld_mac_filter != NULL) {
    ip6_addr_t ip6_allnodes_ll;
    ip6_addr_set_allnodes_linklocal(&ip6_allnodes_ll);
    netif->mld_mac_filter(netif, &ip6_allnodes_ll, NETIF_ADD_MAC_FILTER);
  }
#endif /* LWIP_IPV6 && LWIP_IPV6_MLD */

  // Create thread which handle input
  xTaskCreate(ethernetif_input, "EthIf", 512, (void *)netif, (tskIDLE_PRIORITY + 1), &h_ethif);
  netif_ext = netif;

#if USE_RX_INTERRUPTS
  plic_int_register(SGDMA_S2MM_IRQ, 1, ePRIV_M, sgdma_rx_isr, (void *)netif);
  plic_int_register(TSEMAC_IRQ_LINE, 2, ePRIV_M, tsemac_isr, NULL);
#endif

}

/**
 * This function should do the actual transmission of the packet. The packet is
 * contained in the pbuf that is passed to the function. This pbuf
 * might be chained.
 *
 * @param netif the lwip network interface structure for this ethernetif
 * @param p the MAC packet to send (e.g. IP packet including MAC addresses and type)
 * @return ERR_OK if the packet could be sent
 *         an err_t value if the packet couldn't be sent
 *
 * @note Returning ERR_MEM here if a DMA queue of your MAC is full can lead to
 *       strange results. You might consider waiting for space in the DMA queue
 *       to become available since the stack doesn't retry to send a packet
 *       dropped because of memory failure (except for the TCP timers).
 */
static err_t process_tx(struct netif *netif, struct pbuf *p)
{
  struct ethernetif *ethernetif = netif->state;
  struct pbuf *q;

  char *dst;
  char *src;
  int total_bytes = 0;
  LWIP_DEBUGF(NETIF_DEBUG, ("low_level_output: enter\n"));

#if ETH_PAD_SIZE
  pbuf_remove_header(p, ETH_PAD_SIZE); /* drop the padding word */
#endif
  dst = (char *)OutputBuffer;
  for (q = p; q != NULL; q = q->next) {
	    int i = 0;
    /* Send the data from the pbuf to the interface, one pbuf at a
       time. The size of the data in each pbuf is kept in the ->len
       variable. */
	    if(total_bytes + q->len > MAC_CFG_MAX_PKT_SIZE){
	        LWIP_DEBUGF(NETIF_DEBUG, ("low_level_output: ERR packet truncated!!\n"));
	        break;
	    }else{
	        total_bytes += q->len;
	    }
	    src = q->payload;
	    for(i = 0; i < q->len; i++){
	        *dst++ = *src++;
	    }

  }

  sgdmaWritetoMAC(OutputBuffer, total_bytes);
  LWIP_DEBUGF(NETIF_DEBUG, ("low_level_output: exit\n"));

  return ERR_OK;
}

/**
 * Should allocate a pbuf and transfer the bytes of the incoming
 * packet from the interface into the pbuf.
 *
 * @param netif the lwip network interface structure for this ethernetif
 * @return a pbuf filled with the received packet (including MAC header)
 *         NULL on memory error
 */
static struct pbuf *process_rx(struct netif *netif)
{
  struct ethernetif *ethernetif = netif->state;
  struct pbuf *p, *q;
  u16_t len;
  unsigned int bytesToRead;

  /* Obtain the size of the packet and put it into the "len"
     variable.

     When PDM is ongoing, do not be blocked when reading SGDMA for data,
     so that the function call will return immediately when there is no
     data in the buffer and we switch context back to PDM thread, for optimization.
  */
  if (pdm_computation_ongoing == 1)
  {
    bytesToRead = len = sgdmaGetRxLength(0);

    if (bytesToRead < 4)
    {
      taskYIELD();
      return NULL;
    }
  }
  else
  {
    bytesToRead = len = sgdmaGetRxLength(1);

    /* don't process further if there is no data to read */
    if (bytesToRead < 4)
    {
      return(NULL);
    }
  }

  /* Remove FCS bytes */
  len -= 4;
  bytesToRead -= 4;

#if ETH_PAD_SIZE
  len += ETH_PAD_SIZE; /* allow room for Ethernet padding */
#endif

  /* We allocate a pbuf chain of pbufs from the pool. */
  p = pbuf_alloc(PBUF_RAW, len, PBUF_POOL);
  memset (p->payload, 0, len);

  if (p != NULL) {

#if ETH_PAD_SIZE
    pbuf_remove_header(p, ETH_PAD_SIZE); /* drop the padding word */
#endif

    /* We iterate over the pbuf chain until we have read the entire
	 * packet into the pbuf. */
    for (q = p; q != NULL; q = q->next)
    {
      int size;

     /* Read enough bytes to fill this pbuf in the chain. The
  	   * available data in the pbuf is given by the q->len
  	   * variable.
  	   read data into(q->payload, q->len);*/
      size = (bytesToRead > q->len)?q->len:bytesToRead;
      bytesToRead-=size;

      sgdmaReadFromMAC(q->payload, size);
    }
  }
  return p;
}

/**
 * This function should be called when a packet is ready to be read
 * from the interface. It uses the function low_level_input() that
 * should handle the actual reception of bytes from the network
 * interface. Then the type of the received packet is determined and
 * the appropriate input function is called.
 *
 * @param netif the lwip network interface structure for this ethernetif
 */
//static void
//ethernetif_input(void * arg)
void
ethernetif_input(void * arg)
{
    struct netif *netif = (struct netif *)arg;

    while(1) {
        struct ethernetif *ethernetif;
        struct eth_hdr *ethhdr;
        struct pbuf *p;

        ethernetif = netif->state;

        /* move received packet into a new pbuf */
          p = process_rx(netif);

        /* if no packet could be read, silently ignore this */
        if (p != NULL) {
#if (defined TCP_ECHO_SERVER_ENABLED)
            /* pass all packets to ethernet_input, which decides what packets it supports */
            if (netif->input(p, netif) != ERR_OK) {
                LWIP_DEBUGF(NETIF_DEBUG, ("ethernetif_input: IP input error\n"));
                pbuf_free(p);
                p = NULL;
            }
#else
            if (ethernet_input(p, netif) != ERR_OK) {
                pbuf_free(p);
            }

#endif
        }
    }
}

/**
 * Should be called at the beginning of the program to set up the
 * network interface. It calls the function low_level_init() to do the
 * actual setup of the hardware.
 *
 * This function should be passed as a parameter to netif_add().
 *
 * @param netif the lwip network interface structure for this ethernetif
 * @return ERR_OK if the loopif is initialized
 *         ERR_MEM if private data couldn't be allocated
 *         any other err_t on error
 */
err_t
ethernetif_init(struct netif *netif)
{
  struct ethernetif *ethernetif;

  LWIP_ASSERT("netif != NULL", (netif != NULL));

  ethernetif = mem_malloc(sizeof(struct ethernetif));
  if (ethernetif == NULL) {
    LWIP_DEBUGF(NETIF_DEBUG, ("ethernetif_init: out of memory\n"));
    return ERR_MEM;
  }

#if LWIP_NETIF_HOSTNAME
  /* Initialize interface hostname */
  netif->hostname = "lwip";
#endif /* LWIP_NETIF_HOSTNAME */

  /*
   * Initialize the snmp variables and counters inside the struct netif.
   * The last argument should be replaced with your link speed, in units
   * of bits per second.
   */
  MIB2_INIT_NETIF(netif, snmp_ifType_ethernet_csmacd, LINK_SPEED_OF_YOUR_NETIF_IN_BPS);

  netif->state = ethernetif;
  netif->name[0] = IFNAME0;
  netif->name[1] = IFNAME1;
  /* We directly use etharp_output() here to save a function call.
   * You can instead declare your own function an call etharp_output()
   * from it if you have to do some checks before sending (e.g. if link
   * is available...) */
#if LWIP_IPV4
  netif->output = etharp_output;
#endif /* LWIP_IPV4 */
#if LWIP_IPV6
  netif->output_ip6 = ethip6_output;
#endif /* LWIP_IPV6 */
	netif->linkoutput = process_tx;

  ethernetif->ethaddr = (struct eth_addr *) & (netif->hwaddr[0]);

  /* initialize the hardware */
  low_level_init(netif);
  return ERR_OK;
}

#endif /* 0 */
