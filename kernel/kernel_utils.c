#include "kernel_utils.h"

// Halt and catch fire.
void hcf(void) {
    for (;;) {
        __asm__ volatile ("hlt");
    }
}