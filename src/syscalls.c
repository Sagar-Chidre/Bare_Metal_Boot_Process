/*--------------------------------------------------------------
 * File: syscalls.c
 * Target: STM32H743ZI (Cortex-M7)
 * Purpose: Minimal stubs for newlib syscalls in bare-metal
 *--------------------------------------------------------------*/

#include <sys/stat.h>
#include <stdint.h>
#include <errno.h>

extern int _end;   /* Defined in linker script */
static char *heap_end;

/* Write stub */
int _write(int file, char *ptr, int len) {
    (void)file;   /* Silence unused parameter warning */
    (void)ptr;
    return len;
}

/* Read stub */
int _read(int file, char *ptr, int len) {
    (void)file;
    (void)ptr;
    (void)len;
    return 0;
}

/* Close stub */
int _close(int file) {
    (void)file;
    return -1;
}

/* Lseek stub */
int _lseek(int file, int ptr, int dir) {
    (void)file;
    (void)ptr;
    (void)dir;
    return 0;
}

/* Fstat stub */
int _fstat(int file, struct stat *st) {
    (void)file;
    st->st_mode = S_IFCHR;
    return 0;
}

/* Isatty stub */
int _isatty(int file) {
    (void)file;
    return 1;
}

/* Sbrk stub (heap management) */
caddr_t _sbrk(int incr) {
    if (heap_end == 0) {
        heap_end = (char *)&_end;
    }
    char *prev_heap_end = heap_end;
    heap_end += incr;
    return (caddr_t) prev_heap_end;
}

/* Exit stub */
void _exit(int status) {
    (void)status;
    while (1) { }
}
