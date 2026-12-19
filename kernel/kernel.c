#include "graphics.h"
#include "kernel_utils.h"
#include "limine/limine_requests.h"

void welcome_screen(void) {
    fill_screen(0x234B91);
    print_text(100, 100,
        " _____                             _      _____   ______\n"
        "|  _  \\                       (_) | |    /     \\ /  ____)\n"
        "| |_) |  ____   _____   ____   _  | | _  |  _  | | (____ \n"
        "|  ___/ /    \\ |  _  \\ /  __| | | | |/ / | |_| | \\____  \\\n"
        "| |     | () | | | | | | (__  | | |   |  |     |  ____) |\n"
        "|_|     \\____/ |_| |_| \\____| |_| |_|\\_\\ \\_____/ (______/ ");

    print_text(100, 180, "Hello from PonchikOS!");
    print_text(100, 196, "Powered by Donuts.");
}

void kernel_init(void) {
    limine_init();
    graphics_init();
}

void kernel_main(void) {
    welcome_screen();
    hcf();
}