/*--------------------------------------------------------------
 * File: startup.s
 * Target: STM32H743ZI (Cortex-M7)
 * Purpose: Startup code
 *--------------------------------------------------------------*/

.syntax unified
.cpu cortex-m7
.thumb

/* Vector Table at Flash origin */
.section .isr_vector,"a",%progbits
g_pfnVectors:
    .word _estack
    .word Reset_Handler
    .word NMI_Handler
    .word HardFault_Handler
    .word MemManage_Handler
    .word BusFault_Handler
    .word UsageFault_Handler
    .word 0
    .word 0
    .word 0
    .word 0
    .word SVC_Handler
    .word DebugMon_Handler
    .word 0
    .word PendSV_Handler
    .word SysTick_Handler

/* Reset Handler */
.section .text.Reset_Handler
.global Reset_Handler
.type Reset_Handler, %function
Reset_Handler:
    /* Copy .data from Flash to DTCM RAM */
    ldr r0, =_sidata
    ldr r1, =_sdata
    ldr r2, =_edata
copy_data:
    cmp r1, r2
    ittt lt
    ldrlt r3, [r0], #4
    strlt r3, [r1], #4
    blt copy_data

    /* Zero .bss in DTCM RAM */
    ldr r1, =_sbss
    ldr r2, =_ebss
    movs r3, #0
zero_bss:
    cmp r1, r2
    itt lt
    strlt r3, [r1], #4
    blt zero_bss

    /* Call system initialization */
    bl SystemInit

    /* Call main application */
    bl main

    /* Infinite loop if main returns */
hang:
    b hang

/*--------------------------------------------------------------
 * Default Handlers
 *--------------------------------------------------------------*/
.global Default_Handler
.type Default_Handler, %function
Default_Handler:
    b .

/* Weak aliases for exception handlers */
.weak NMI_Handler, HardFault_Handler, MemManage_Handler, BusFault_Handler
.weak UsageFault_Handler, SVC_Handler, DebugMon_Handler, PendSV_Handler, SysTick_Handler
NMI_Handler:          b .
HardFault_Handler:    b .
MemManage_Handler:    b .
BusFault_Handler:     b .
UsageFault_Handler:   b .
SVC_Handler:          b .
DebugMon_Handler:     b .
PendSV_Handler:       b .
SysTick_Handler:      b .
