#include <am.h>
#include <stdint.h>

#define TIMER_LO_ADDR 0x20000000u
#define TIMER_HI_ADDR 0x20000004u

static inline uint32_t timer_read(uint32_t addr) {
    return *(volatile uint32_t *)(uintptr_t)addr;
}

void __am_timer_init() {
}

void __am_timer_uptime(AM_TIMER_UPTIME_T *uptime) {
	uint32_t hi1, lo, hi2;
	// Read high-low-high to avoid inconsistent 64-bit reads
	do {
        	hi1 = timer_read(TIMER_HI_ADDR);
        	lo = timer_read(TIMER_LO_ADDR);
        	hi2 = timer_read(TIMER_HI_ADDR);
    	} while (hi1 != hi2);
    	
	uptime->us = ((uint64_t)hi1 << 32) | lo;
}

void __am_timer_rtc(AM_TIMER_RTC_T *rtc) {
  rtc->second = 0;
  rtc->minute = 0;
  rtc->hour   = 0;
  rtc->day    = 0;
  rtc->month  = 0;
  rtc->year   = 1900;
}
