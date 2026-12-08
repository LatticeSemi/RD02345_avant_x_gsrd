#include "hal.h"
#include "FreeRTOS.h"
#include "task.h"
#include "osmacro.h"

typedef struct {
	/* ignore x0 sp gp tp*/
	reg_t mepc;
	reg_t ra;
	reg_t t0;
	reg_t t1;
	reg_t t2;
	reg_t s0;
	reg_t s1;
	reg_t a0;
	reg_t a1;
	reg_t a2;
	reg_t a3;
	reg_t a4;
	reg_t a5;
	reg_t a6;
	reg_t a7;
	reg_t s2;
	reg_t s3;
	reg_t s4;
	reg_t s5;
	reg_t s6;
	reg_t s7;
	reg_t s8;
	reg_t s9;
	reg_t s10;
	reg_t s11;
	reg_t t3;
	reg_t t4;
	reg_t t5;
	reg_t t6;
	size_t xCriticalNesting;
	reg_t mstatus;
} port_context_t;

void *this_context();
#if 0
void *this_context()
{
	return (void *)pxCurrentTCB->pxTopOfStack;
}
#endif


static uint32_t esr_envcall(uint32_t mcause, uint32_t mepc, void *param)
{
	context_t *ctx = NULL;
	port_context_t *port_ctx = NULL;
    uint32_t syscall_num = 0;
	if (param)
	{
		ctx = (context_t *)param;
    	syscall_num = ctx->a7;
	}
	else
	{
		port_ctx = (port_context_t *)this_context();
		syscall_num = port_ctx->a7;
//    	asm volatile("mv %0, a7" : "=r" (syscall_num) );
	}

    switch (syscall_num) {
    case SYS_secured_write:
        {
        	if(param)
        	{
        		*(uint32_t *)(ctx->a0) = (uint32_t)(ctx->a1);
        	}
        	else
        	{
        		*(uint32_t *)(port_ctx->a0) = (uint32_t)(port_ctx->a1);
        	}
            break;
        }
    case SYS_secured_read:
        {
        	if(param)
        	{
        		*(uint32_t *)(ctx->a1) = *(uint32_t *)(ctx->a0);
        	}
        	else
        	{
        		*(uint32_t *)(port_ctx->a1) = *(uint32_t *)(port_ctx->a0);
        	}
            break;
        }
    default:
        {
            //ctx->a0 = -1;
            break;
        }
    }

	return mepc + 4;
}

/*interrupt handle*/
static uint32_t isr_irqcall(uint32_t mcause, uint32_t mepc, void *param)
{
	port_context_t *port_ctx = NULL;

	port_ctx = (port_context_t *)this_context();

	/*application interrupt handle code*/
	external_interrupt_handler(ePRIV_M);
	return 0;
}

static void panic()
{
    while (1)
    {
        __asm volatile("wfi");
    }    
}


static void handle_software_error()
{
    if (trap_depth() >= 2)
    {
        printf("* hanging cpu due to nested trap, depth=%d\n", trap_depth());
        panic();
    }
    else
    {
        printf("* exception ignored\n");
    }
}


static uint32_t esr_inst_addr_misaligned(uint32_t mcause, uint32_t mepc, void *ctx)
{
    printf("* enter instruction address misaligned handler, mepc=0x%08x\n", mepc);
    handle_software_error();
    return mepc + 4;
}

static uint32_t esr_load_addr_misaligned(uint32_t mcause, uint32_t mepc, void *ctx)
{
    printf("* enter load address misaligned handler, mepc=0x%08x\n", mepc);
    handle_software_error();
    return mepc + 4;
}

static uint32_t esr_store_addr_misaligned(uint32_t mcause, uint32_t mepc, void *ctx)
{
    printf("* enter store address misaligned handler, mepc=0x%08x\n", mepc);
    handle_software_error();
    return mepc + 4;
}


static uint32_t esr_illegal_inst(uint32_t mcause, uint32_t mepc, void *ctx)
{
    printf("* enter illegal instruction exception handler, mepc=0x%08x\n", mepc);
    handle_software_error();
    return mepc + 4;
}


static uint32_t esr_inst_access_fault(uint32_t mcause, uint32_t mepc, void *ctx)
{
    printf("* load access fault exception, mepc=0x%08x\n", mepc);
    handle_software_error();
    return mepc + 4;
}


static uint32_t esr_load_access_fault(uint32_t mcause, uint32_t mepc, void *ctx)
{
    printf("* enter load access fault exception handler, mepc=0x%08x\n", mepc);
    handle_software_error();
    return mepc + 4;
}


static uint32_t esr_store_access_fault(uint32_t mcause, uint32_t mepc, void *ctx)
{
    printf("* enter store access fault exception handler, mepc=0x%08x\n", mepc);
    handle_software_error();
    return mepc + 4;
}


void os_init()
{
/*
    MCAUSE_EXC_INST_ADDR_MISALIGNED    = MCAUSE_EXC_MIN,
    MCAUSE_EXC_INST_ACCESS_FAULT       = 1,
    MCAUSE_EXC_ILLEGAL_INST            = 2,
    MCAUSE_EXC_BREAKPOINT              = 3,
    MCAUSE_EXC_LOAD_ADDR_MISALIGNED    = 4,
    MCAUSE_EXC_LOAD_ACCESS_FAULT       = 5,
    MCAUSE_EXC_STORE_ADDR_MISALIGNED   = 6,
    MCAUSE_EXC_STORE_ACCESS_FAULT      = 7,
    MCAUSE_EXC_UMODE_ENV_CALL          = 8,
    MCAUSE_EXC_SMODE_ENV_CALL          = 9,
    MCAUSE_EXC_RESERVED_10             = 10,
    MCAUSE_EXC_MMODE_ENV_CALL          = 11,
    MCAUSE_EXC_INST_PAGE_FAULT         = 12,
    MCAUSE_EXC_LOAD_PAGE_FAULT         = 13,
    MCAUSE_EXC_RESERVED_14             = 14,
    MCAUSE_EXC_STORE_PAGE_FAULT        = 15,
*/

    exception_install(MCAUSE_EXC_INST_ADDR_MISALIGNED, esr_inst_addr_misaligned);
    exception_install(MCAUSE_EXC_LOAD_ADDR_MISALIGNED, esr_load_addr_misaligned);
    exception_install(MCAUSE_EXC_STORE_ADDR_MISALIGNED, esr_store_addr_misaligned);
    exception_install(MCAUSE_EXC_ILLEGAL_INST, esr_illegal_inst);
    exception_install(MCAUSE_EXC_UMODE_ENV_CALL, esr_envcall);
    exception_install(MCAUSE_EXC_SMODE_ENV_CALL, esr_envcall);
    exception_install(MCAUSE_EXC_MMODE_ENV_CALL, esr_envcall);
    exception_install(MCAUSE_EXC_INST_ACCESS_FAULT, esr_inst_access_fault);
    exception_install(MCAUSE_EXC_LOAD_ACCESS_FAULT, esr_load_access_fault);
    exception_install(MCAUSE_EXC_STORE_ACCESS_FAULT, esr_store_access_fault);
}

void freertos_init(void)
{
    // trap handler initialization
#if( MTVEC_MODE_SEL == MTVEC_MODE_DIRECT )
	{
    	extern void freertos_risc_v_trap_handler( void );
		__asm__ volatile( "csrw mtvec, %0" :: "r"( freertos_risc_v_trap_handler ) );
	}
#else
	{
    	extern void freertos_vector_table( void );
		__asm__ volatile( "csrw mtvec, %0" :: "r"( ( uintptr_t )freertos_vector_table | MTVEC_MODE_VECTORED ) );
	}
#endif
}

extern uint32_t g_trap_depth;
void trap_depth_inc(void)
{
	g_trap_depth++;
}

void trap_depth_dec(void)
{
	g_trap_depth--;
}

void exception_check(uint32_t mcause, uint32_t mepc)
{
	trap_depth_inc();
	switch(mcause)
	{
		case MCAUSE_EXC_MMODE_ENV_CALL:
		case MCAUSE_EXC_UMODE_ENV_CALL:
		case MCAUSE_EXC_SMODE_ENV_CALL:
			esr_envcall(mcause,mepc,NULL);
			break;
		case MCAUSE_EXC_INST_ADDR_MISALIGNED:
			esr_inst_addr_misaligned(mcause,mepc,NULL);
			break;
		case MCAUSE_EXC_INST_ACCESS_FAULT:
			esr_inst_access_fault(mcause,mepc,NULL);
			break;
		case MCAUSE_EXC_LOAD_ADDR_MISALIGNED:
			esr_load_addr_misaligned(mcause,mepc,NULL);
			break;
		case MCAUSE_EXC_LOAD_ACCESS_FAULT:
			esr_load_access_fault(mcause,mepc,NULL);
			break;
		case MCAUSE_EXC_STORE_ADDR_MISALIGNED:
			esr_store_addr_misaligned(mcause,mepc,NULL);
			break;
		case MCAUSE_EXC_STORE_ACCESS_FAULT:
			esr_store_access_fault(mcause,mepc,NULL);
			break;
		default:
#if (TASK_MODE == TASK_MODE_M)
			printf("exception: mcause=0x%08x\n", mcause);
			printf("exception: mepc=0x%08x\n", mepc);
#endif
			break;
	}
	trap_depth_dec();
}

void interrupt_check(uint32_t mcause, uint32_t mepc)
{
	switch(mcause & 0xfff)
	{
		case MCAUSE_VAL_MTIP:
			break;
		default:
			printf("interrupt: mcause=0x%08x\n", mcause);
			printf("interrupt: mepc=0x%08x\n", mepc);
			break;
	}
}

uint32_t sc_secured_write(uint32_t offset, uint32_t val);
uint32_t secured_write(uint32_t addr, uint32_t val)
{
	sc_secured_write(addr, val);
    return 0;
}

uint32_t sc_secured_read(uint32_t offset, uint32_t *val);
uint32_t secured_read(uint32_t addr, uint32_t *val)
{
    sc_secured_read(addr, val);
    return 0;
}

void freertos_risc_v_application_interrupt_handler( uint32_t ulMcause )
{
	volatile uint32_t ulMEPC = 0UL, ulMCAUSE = 0UL;
	( void )ulMcause;
	__asm volatile( "csrr %0, mepc" : "=r"( ulMEPC ) );
	__asm volatile( "csrr %0, mcause" : "=r"( ulMCAUSE ) );
	isr_irqcall(ulMCAUSE, ulMEPC, NULL);
}

void freertos_risc_v_application_exception_handler( uint32_t ulMcause)
{
	volatile uint32_t ulMEPC = 0UL, ulMCAUSE = 0UL;
	( void )ulMcause;
	__asm volatile( "csrr %0, mepc" : "=r"( ulMEPC ) );
	__asm volatile( "csrr %0, mcause" : "=r"( ulMCAUSE ) );
	exception_check( ulMCAUSE,  ulMEPC);
}
