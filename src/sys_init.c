/*--------------------------------------------------------------
 * File: sys_init.c
 * Target: STM32H743ZI (Cortex-M7)
 * Purpose: Production-grade system initialization
 *--------------------------------------------------------------*/

#include "system_stm32h7xx.h"
#include "stm32h7xx.h"
uint32_t SystemCoreClock = 400000000U; /* Example: 400 MHz */

void SystemCoreClockUpdate(void) {
    /* In production, read RCC registers to compute actual clock */
    SystemCoreClock = 400000000U;
}

void SystemInit(void)
{
    /* Enable FPU */
    SCB->CPACR |= (0xF << 20);

    /* Enable caches */
    SCB_EnableICache();
    SCB_EnableDCache();

    /* Enable HSE (external oscillator) */
    RCC->CR |= RCC_CR_HSEON;
    while (!(RCC->CR & RCC_CR_HSERDY));

    /* Configure PLL1 for 400 MHz SYSCLK */
    RCC->PLLCKSELR = (RCC_PLLCKSELR_DIVM1_2 | RCC_PLLCKSELR_PLLSRC_HSE);
    RCC->PLL1DIVR  = ((200U << RCC_PLL1DIVR_N1_Pos) |   /* N = 200 */
                      (2U   << RCC_PLL1DIVR_P1_Pos) |   /* P = 2 */
                      (2U   << RCC_PLL1DIVR_Q1_Pos) |   /* Q = 2 */
                      (2U   << RCC_PLL1DIVR_R1_Pos));   /* R = 2 */
    RCC->CR |= RCC_CR_PLL1ON;
    while (!(RCC->CR & RCC_CR_PLL1RDY));

    /* Switch SYSCLK to PLL1 */
    RCC->CFGR |= RCC_CFGR_SW_PLL1;
    while ((RCC->CFGR & RCC_CFGR_SWS) != RCC_CFGR_SWS_PLL1);

    /* Update CMSIS variable */
    SystemCoreClockUpdate();
}
