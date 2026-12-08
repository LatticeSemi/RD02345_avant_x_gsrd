/*
 * tse_mac_driver.h
 *
 *  Created on: 02-Jan-2024
 *      Author: 147016
 */

#ifndef BSP_DRIVER_TSE_MAC_TSE_MAC_DRIVER_H_
#define BSP_DRIVER_TSE_MAC_TSE_MAC_DRIVER_H_

#include "ethernet.h"
#include "sys_platform.h"
#include "stdint.h"

/* MAC Maximum Packet Size (Software configurable) */
#ifndef MAC_CFG_MAX_PKT_SIZE
#define MAC_CFG_MAX_PKT_SIZE		(1518)	/* max 8192; read ts_mac documentation */
#endif

extern tsemac_handle_t tsemac_core;

void TSEMAC_init(uint8_t speed_mode);
unsigned int phy_read(tsemac_handle_t *handle,unsigned int phy_addr, unsigned int reg_offset);
uint8_t phy_write (tsemac_handle_t *handle,unsigned int phy_addr,unsigned int reg_offset,unsigned int data);
#endif /* BSP_DRIVER_TSE_MAC_TSE_MAC_DRIVER_H_ */
