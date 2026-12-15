#include <am.h>
#include <klib-macros.h>

extern char _heap_start;
int main(const char *args);

extern char _pmem_start;
#define PMEM_SIZE (128 * 1024 * 1024)
#define PMEM_END  ((uintptr_t)&_pmem_start + PMEM_SIZE)

#define UART_TX_ADDR 0x10000000ul
#define UART_STATUS_ADDR 0x10000004ul

Area heap = RANGE(&_heap_start, PMEM_END);
static const char mainargs[MAINARGS_MAX_LEN] = TOSTRING(MAINARGS_PLACEHOLDER); // defined in CFLAGS

void putch(char ch) {
	volatile char *uart_tx = (volatile char *)UART_TX_ADDR;
	volatile uint32_t *uart_status = (volatile uint32_t *) UART_STATUS_ADDR;
	// wait for UART is ready
	while(*uart_status == 0){
		;
	}
	*uart_tx = ch;
}

void halt(int code) {
  asm volatile("mv a0, %0; ebreak" : : "r"(code));
  while (1);
}

void _trm_init() {
  int ret = main(mainargs);
  halt(ret);
}
