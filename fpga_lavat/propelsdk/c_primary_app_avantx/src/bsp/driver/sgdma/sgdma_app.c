/*
 * sgdma_app.c
 *
 *  Created on: 19-Jan-2024
 *      Author: 147016
 */
#include "sgdma_app.h"
#include "lwipopts.h"
#include "FreeRTOS.h"
#include "task.h"
#include <stdint.h>
#include <string.h>
#include "plic.h"
#include <stdio.h>
#include "ethernet.h"
sgdma_instance_t sgdma_core;

uint8_t mm2s_buffer_address[MM2S_BUFFER_SIZE]__attribute__((aligned(32)));
uint8_t s2mm_buffer_address[S2MM_BUFFER_SIZE]__attribute__((aligned(32)));
mm2s_desc_t mm2s_descs[1] __attribute__((aligned(32)));
s2mm_desc_t s2mm_descs[1] __attribute__((aligned(32)));

uint32_t mm2s_addresses[1] = {(uint32_t)mm2s_buffer_address};
uint32_t s2mm_addresses[1] = {(uint32_t)s2mm_buffer_address};
uint32_t mm2s_desc_length[1] = {sizeof(mm2s_buffer_address)};
uint32_t s2mm_desc_length[1] = {sizeof(s2mm_buffer_address)};

void printRegVal(uint32_t offset)
{
	uint32_t *val = sgdma_core.base_addr + offset;
	printf("base address offset: %2x val = %8x\r\n", offset, *val);
}

void sgdmaAppInit(void)
{
	sgdma_core.mm2s_buffer_address = &mm2s_addresses[0];
	sgdma_core.s2mm_buffer_address = &s2mm_addresses[0];
	sgdma_core.axi4_mm_data_width = 32;
	sgdma_core.num_of_mm2s_desc = 1;
	sgdma_core.num_of_s2mm_desc = 1;
	sgdma_core.mm2s_bd_addr = &mm2s_descs[0];
	sgdma_core.s2mm_bd_addr = &s2mm_descs[0];
	sgdma_core.per_mm2s_desc_length = &mm2s_desc_length[0];
	sgdma_core.per_s2mm_desc_length = &s2mm_desc_length[0];
	sgdma_core.fp = 1;

	sgdma_init(&sgdma_core, SGDMA_BASE_ADDR);
	sgdma_reset(&sgdma_core);
	s2mm_enable_interrupt(&sgdma_core);
}

unsigned short sgdmaGetRxLength(unsigned int is_blocking)
{
	unsigned int status = 0;
	unsigned short readbytes = 0;
#if USE_RX_INTERRUPTS
	uint32_t ulNotifiedValue = 0;
	uint8_t ret = 1;


#if 1
	sgdma_sts_reg_t sts_reg;
	get_sgdma_s2mm_reg_status(&sgdma_core, &sts_reg);
	while (sts_reg.status) {
		get_sgdma_s2mm_reg_status(&sgdma_core, &sts_reg);
	}
#endif
	/*extern tsemac_handle_t tsemac_core;
	unsigned int tx_rx_status = 0;
	ethernet_tx_rx_status_reg_read(&tsemac_core, &tx_rx_status);
	printf("tx_rx_status: 0x%08x\n", tx_rx_status);*/
	memset(&s2mm_descs, 0, sizeof(s2mm_descs));
	ret = s2mm_buf_desc_dma(&sgdma_core);
	s2mm_start_transfer(&sgdma_core);

	if (ret == SGDMA_FAILURE)
	{
		printf("\r\nSGDMA_FAILURE\r\n");
		sgdma_reset_s2mm(&sgdma_core);
		return 0;
	}

	/* Wait on flag that is set in sgdma_rx_isr */
	xTaskNotifyWait(pdFALSE,    /* Don't clear bits on entry. */
					RX_BIT,
					&ulNotifiedValue, /* Stores the notified value. */
					portMAX_DELAY );

	cache_invalidate_all();
	extern s2mm_sts_reg_t s2mm_sts;
	if ((s2mm_sts.s_xfer_err != 0))
	{
		printf("\r\nS2MM_RESET\r\n");
		sgdma_reset_s2mm(&sgdma_core);
		readbytes = 0;
	}
	else
	{
		get_s2mm_bd_status(&sgdma_core, 0, &status);
		readbytes = status & 0xffffU;
	}
#else
	if (is_blocking == IS_BLOCKING)
	{
		do
		{
			s2mm_buf_desc_dma(&sgdma_core_rx);
			status = get_s2mm_bd_status(0);
		} while (((status & 0x20000000) != 0) || ((status & 0x2000FFFF) == 0));

		readbytes = s2mm_transferred_size(0);
	}
	else
	{
		s2mm_buf_desc_dma(&sgdma_core_rx);
		status = get_s2mm_bd_status(0);

		if (((status & 0x20000000) != 0) || ((status & 0x2000FFFF) == 0))
		{
			readbytes = 0;
		}
		else
		{
			readbytes = s2mm_transferred_size(0);
		}
	}
#endif

	return readbytes;
}

void sgdmaReadFromMAC(unsigned int *pBuffer, unsigned short readlen)
{
	if (pBuffer != NULL)
	{
		memcpy ((void *)pBuffer, sgdma_core.s2mm_buffer_address[0], readlen);
	}
}

unsigned int TX_SET = 1;

unsigned int sgdmaWritetoMAC(unsigned int *OutputBuffer,  int total_bytes)
{
	unsigned int ret = 0;
	unsigned int mm2s_sts = 0;
	uint32_t ulNotifiedValue = 0;
	unsigned int mm2s_status = 0;
	unsigned int status = 0;

	if (OutputBuffer != NULL)
	{
		memcpy ((void *)sgdma_core.mm2s_buffer_address[0], OutputBuffer, total_bytes);

		memset(&mm2s_descs, 0, sizeof(mm2s_descs));
		sgdma_core.per_mm2s_desc_length[0] = total_bytes;
		ret = mm2s_buf_desc_dma(&sgdma_core);
		mm2s_start_transfer(&sgdma_core);

		if (ret == SGDMA_SUCCESS)
		{
			printf("\r\n");
			sgdma_register_read(&sgdma_core, MM2S_STS, &mm2s_status);

			while (mm2s_status & 0x1) {
				sgdma_register_read(&sgdma_core, MM2S_STS, &mm2s_status);
			}

			if ((mm2s_status & 0x00010000) == 0x00010000)
			{
				return SGDMA_SUCCESS;
			}
			else
			{
				printf("\r\nsgdmaWritetoMAC failed! status: 0x%08x\r\n", mm2s_status);
				sgdma_reset_mm2s(&sgdma_core);
			}
		}
	}

	return SGDMA_FAILURE;
}
