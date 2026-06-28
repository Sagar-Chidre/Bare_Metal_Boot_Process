/*--------------------------------------------------------------
 * File: stm32h743zi.ld
 * Target: STM32H743ZI (Cortex-M7)
 * Purpose: Production-grade linker script
 *--------------------------------------------------------------
 *
 * WHY THIS LAYOUT?
 * - FLASH (0x0800_0000, 2 MB): Code + vector table
 * - DTCM (0x2000_0000, 128 KB): Fastest RAM, used for stack, heap, .data, .bss
 * - AXI SRAM (0x2400_0000, 384 KB): Secondary RAM for buffers, large arrays
 * - SRAM1/2/4 + Backup SRAM: Optional regions, can be mapped later
 * - ITCM (0x0000_0000, 64 KB): For critical routines if needed
 *
 *--------------------------------------------------------------*/

MEMORY
{
  FLASH (rx)  : ORIGIN = 0x08000000, LENGTH = 2048K
  DTCM  (rwx) : ORIGIN = 0x20000000, LENGTH = 128K
  AXI   (rwx) : ORIGIN = 0x24000000, LENGTH = 384K
  SRAM1 (rwx) : ORIGIN = 0x30000000, LENGTH = 32K
  SRAM2 (rwx) : ORIGIN = 0x30020000, LENGTH = 16K
  SRAM4 (rwx) : ORIGIN = 0x38000000, LENGTH = 64K
  BSRAM (rwx) : ORIGIN = 0x38800000, LENGTH = 4K
  ITCM  (rwx) : ORIGIN = 0x00000000, LENGTH = 64K
}

SECTIONS
{
  .isr_vector :
  {
    KEEP(*(.isr_vector))
  } > FLASH

  .text :
  {
    *(.text*)
    *(.rodata*)
    KEEP(*(.init))
    KEEP(*(.fini))
  } > FLASH

  .data :
  {
    _sidata = LOADADDR(.data);
    _sdata = .;
    *(.data*)
    _edata = .;
  } > DTCM AT > FLASH

  .bss :
  {
    _sbss = .;
    *(.bss*)
    *(COMMON)
    _ebss = .;
  } > DTCM

  .stack (NOLOAD):
  {
    . = ALIGN(8);
    _estack = ORIGIN(DTCM) + LENGTH(DTCM);
    . += 0x2000; /* 8 KB stack */
  } > DTCM

  .heap (NOLOAD):
  {
    _sheap = .;
    . += 0x2000; /* 8 KB heap */
    _eheap = .;
    _end = .;    /* Provide _end symbol for _sbrk */
  } > DTCM
}
