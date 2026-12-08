#include "osmacro.h"

# uint32_t sc_secured_write(uint32_t offset, uint32_t val)
.global sc_secured_write
sc_secured_write:
    li a7, SYS_secured_write
    ecall
    ret

# uint32_t sc_secured_read(uint32_t offset, uint32_t *val)
.global sc_secured_read
sc_secured_read:
    li a7, SYS_secured_read
    ecall
    ret

/*-----------------------------------------------------------*/
/*
 *  void *this_context();
 */
.extern pxCurrentTCB
.globl this_context
this_context:
    lw a5, pxCurrentTCB
    lw a0, (a5)
    ret

# void m_switch_to_smode();
.globl m_switch_to_smode
.align 4
m_switch_to_smode:
    # Keep mstatus.MPP as 1, so we will run in S mode after MRET.
    csrr    a1, mstatus
    li      t0, 0x00000800
    or      t0, t0, a1
    li      t0, 0xffffefff
    and     t0, t0, a1
    csrw    mstatus, t0

    la 	    t0, 1f
    csrw    mepc, t0
    mret
1:
    ret

# void m_switch_to_umode();
.globl m_switch_to_umode
.align 4
m_switch_to_umode:
    # Keep mstatus.MPP as 0, so we will run in U mode after MRET.
    csrr    a1, mstatus
    li      t0, 0xffffE7FF
    and     t0, t0, a1
    csrw    mstatus, t0

    la 	    t0, 1f
    csrw    mepc, t0
    mret
1:
    ret
