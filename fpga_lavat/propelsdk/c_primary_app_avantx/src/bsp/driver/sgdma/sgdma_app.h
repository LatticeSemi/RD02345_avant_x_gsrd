/*
 * sgdma_app.h
 *
 *  Created on: 19-Jan-2024
 *      Author: 147016
 */

#ifndef BSP_DRIVER_SGDMA_SGDMA_APP_H_
#define BSP_DRIVER_SGDMA_SGDMA_APP_H_

#include "sgdma.h"
#include "sys_platform.h"
#include <stdint.h>

/* for backward-compatibility issue with MEM_MAP naming, with previous propel version */
#if (defined ETH_SGDMA_INST_BASE_ADDR)
#define ETH_SGDMA_INST_SGDMA_MEM_MAP_BASE_ADDR	ETH_SGDMA_INST_BASE_ADDR
#endif

#define SGDMA_BASE_ADDR             ETH_SGDMA_INST_SGDMA_MEM_MAP_BASE_ADDR
#if 0
#define MASKING						0
#define BUF_SIZE					(1U)

#define IS_NON_BLOCKING             0
#define IS_BLOCKING                 1

#endif

#define RX_BIT 1
#define TX_BIT 2
#define TSEMAC_BIT 3
#define SGDMA_MM2S_IRQ		(ETH_SGDMA_INST_IRQ - 1)
#define SGDMA_S2MM_IRQ		ETH_SGDMA_INST_IRQ
#define TSEMAC_IRQ_LINE		ETH_TSE_MAC_INST_IRQ

#define MM2S_BUFFER_SIZE			(2 * 1024)
#define S2MM_BUFFER_SIZE			(8 * 1024)

#define SGDMA_FAILURE			FAILURE
#define SGDMA_SUCCESS			SUCCESS

extern sgdma_instance_t sgdma_core;

extern uint8_t mm2s_buffer_address[MM2S_BUFFER_SIZE]__attribute__((aligned(256)));
extern uint8_t s2mm_buffer_address[S2MM_BUFFER_SIZE]__attribute__((aligned(256)));
extern mm2s_desc_t mm2s_descs[1] __attribute__((aligned(256)));
extern s2mm_desc_t s2mm_descs[1] __attribute__((aligned(256)));

extern uint32_t mm2s_addresses[1];   // = {(uint32_t) mm2s_buffer_address};
extern uint32_t s2mm_addresses[1];   // = {(uint32_t) s2mm_buffer_address};
extern uint32_t mm2s_desc_length[1]; // = {sizeof(mm2s_buffer_address)};
extern uint32_t s2mm_desc_length[1]; // = {sizeof(s2mm_buffer_address)};

void sgdmaAppInit();
void sgdmaReadFromMAC(unsigned int *pBuffer, unsigned short readlen);
unsigned int sgdmaWritetoMAC(unsigned int *OutputBuffer, int total_bytes);
unsigned short sgdmaGetRxLength(unsigned int is_blocking);
void printRegVal(uint32_t offset);

#endif /* BSP_DRIVER_SGDMA_SGDMA_APP_H_ */
