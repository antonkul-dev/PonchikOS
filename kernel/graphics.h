#ifndef GRAPHICS_H
#define GRAPHICS_H

#include <stdint.h>

void graphics_init(void);

void draw_pixel(uint64_t x, uint64_t y, uint32_t color);
void fill_screen(uint32_t color);

void print_text(uint64_t x, uint64_t y, const char *text);

#endif