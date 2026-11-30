#include <stdint.h>
#include "logic.h"

/* STM32F103C8 (Blue Pill), PC13 LED is active-low. */
#define RCC_APB2ENR (*(volatile uint32_t *)0x40021018UL)
#define GPIOC_CRH   (*(volatile uint32_t *)0x40011004UL)
#define GPIOC_BSRR  (*(volatile uint32_t *)0x40011010UL)

static void delay(volatile uint32_t loops) {
    while (loops-- != 0U) {
        __asm__ volatile ("nop");
    }
}

int main(void) {
    /* Enable port C clock, configure PC13 as 2 MHz push-pull output. */
    RCC_APB2ENR |= (1UL << 4);
    GPIOC_CRH = (GPIOC_CRH & ~(0xFUL << 20)) | (0x2UL << 20);
    uint32_t state = 0U;
    while (1) {
        state = led_next(state);
        /* GPIO BSRR lower 16 bits set, upper 16 bits reset. */
        GPIOC_BSRR = state ? (1UL << (13 + 16)) : (1UL << 13);
        delay(300000UL);
    }
}
