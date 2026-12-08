#ifndef _ETHERNET_FRAME_H_
#define _ETHERNET_FRAME_H_

#include <stdint.h>
#include <stdio.h>
#include <string.h>

#ifdef IP_CONFIG_BYTE_LITTLE_ENDIAN
#define IPV4_TYPE  0x0008
#define IPARP_TYPE 0x0608
#define IPV6_TYPE  0xDD86
#else
#define IPV4_TYPE  0x0800
#define IPARP_TYPE 0x0806
#define IPV6_TYPE  0x86DD
#endif

#define PAYLOAD_SIZE 1500

#ifdef VLAN_TAGGING
struct vlan_tag
{
    uint16_tpid;
    uint16_tci;
};
#define MINIMUM_PAYLOAD_LEN 42
#elseif
#define MINIMUM_PAYLOAD_LEN 46
#endif

#define MAXIMUM_PACKET_SIZE 1536

struct ethernet_header
{
    uint8_t destination_address[6];
    uint8_t source_address[6];
#ifdef VLAN_TAGGING
    struct vlan_tag vlan_tagging;
#endif
    uint16_t ether_type;
};


void ethernet_header_set_source_address(struct ethernet_header *header,
                                        uint8_t *source_address);
void ethernet_header_set_destination_address(struct ethernet_header *header,
                                            uint8_t *destination_address);
void ethernet_header_set_addresss(struct ethernet_header *header,
		                          uint8_t *source_address, uint8_t *destination_address);
void ethernet_header_set_IPv4_type(struct ethernet_header *header);
void ethernet_header_set_IPv6_type(struct ethernet_header *header);
void ethernet_frame_create(struct ethernet_header *header, uint8_t *payload,
                           uint16_t payload_len, uint8_t *frame_out);



void ethernet_header_set_source_address(struct ethernet_header *header,
                                        uint8_t *source_address)
{
    char i;
    for (i = 0; i < 6; ++i)
    {
        header->source_address[i] = *(source_address + i);
    }
}

void ethernet_header_set_destination_address(struct ethernet_header *header,
                                            uint8_t *destination_address)
{
    char i;
    for (i = 0; i < 6; ++i)
    {
        header->destination_address[i] = *(destination_address + i);
    }
}

void ethernet_header_set_addresss(struct ethernet_header *header,
		                          uint8_t *source_address, uint8_t *destination_address)
{
    ethernet_header_set_destination_address(header, destination_address);
    ethernet_header_set_source_address(header, source_address);
}

void ethernet_header_set_IPv4_type(struct ethernet_header *header)
{
    header->ether_type = IPV4_TYPE;
}

void ethernet_header_set_IPv6_type(struct ethernet_header *header)
{
    header->ether_type = IPV6_TYPE;
}

void ethernet_frame_create(struct ethernet_header *header, uint8_t *payload,
                           uint16_t payload_len, uint8_t *frame_out)
{
    uint16_t memcpy_size = 0;
    if(payload_len > PAYLOAD_SIZE)
        memcpy_size = PAYLOAD_SIZE;
    else
        memcpy_size = payload_len;

    memcpy(frame_out, header, sizeof(struct ethernet_header));

    memcpy(frame_out + sizeof(struct ethernet_header), payload, memcpy_size);
}

#endif
