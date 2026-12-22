#include "graphics.h"
#include "kernel_utils.h"
#include "limine/limine_requests.h"

void kernel_init(void) {
    limine_init();
    graphics_init();
}

void kernel_main(void) {
    //#TODO
}