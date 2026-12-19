#include <stdint.h>

#include "graphics.h"
#include "limine/limine_requests.h"
#include "kernel_utils.h"
#include "font.h"

static struct limine_framebuffer *framebuffer = 0;

// Convert an 8-bit color channel into the framebuffer format.
static uint32_t color_channel(
    uint8_t value,
    uint8_t mask_size,
    uint8_t mask_shift
) {
    uint32_t max_value = (1u << mask_size) - 1;

    return ((uint32_t)value * max_value / 255) << mask_shift;
}

// Combine RGB channels into one framebuffer pixel.
static uint32_t make_color(
    uint8_t red,
    uint8_t green,
    uint8_t blue
) {
    return
        color_channel(red, framebuffer->red_mask_size,
                      framebuffer->red_mask_shift) |
        color_channel(green, framebuffer->green_mask_size,
                      framebuffer->green_mask_shift) |
        color_channel(blue, framebuffer->blue_mask_size,
                      framebuffer->blue_mask_shift);
}

// Initialize graphics.
void graphics_init(void) {
    framebuffer = limine_get_framebuffer();

    if (framebuffer == 0 ||
        framebuffer->memory_model != LIMINE_FRAMEBUFFER_RGB ||
        framebuffer->bpp != 32 ||
        framebuffer->pitch % 4 != 0 ||
        framebuffer->pitch < framebuffer->width * 4) {
        hcf();
    }
}

// Draw one pixel.
void draw_pixel(uint64_t x, uint64_t y, uint32_t color) {
    if (framebuffer == 0 ||
        x >= framebuffer->width ||
        y >= framebuffer->height) {
        return;
    }

    volatile uint32_t *pixels = framebuffer->address;
    uint64_t pixels_per_row = framebuffer->pitch / 4;

    pixels[y * pixels_per_row + x] = color;
}

// Fill the entire screen.
void fill_screen(uint32_t color) {
    if (framebuffer == 0) {
        return;
    }

    for (uint64_t y = 0; y < framebuffer->height; y++) {
        for (uint64_t x = 0; x < framebuffer->width; x++) {
            draw_pixel(x, y, color);
        }
    }
}

// Draw one character using an 8x8 bitmap.
static void draw_char(
    uint64_t x,
    uint64_t y,
    char character,
    uint32_t color
) {
    if ((uint8_t)character >= 128) {
        return;
    }

    const uint8_t *glyph = font8x8[(uint8_t)character];

    for (uint64_t row = 0; row < 8; row++) {
        for (uint64_t col = 0; col < 8; col++) {

            // Check whether the current pixel is set.
            if ((glyph[row] >> col) & 1) {
                draw_pixel(x + col, y + row, color);
            }
        }
    }
}

// Print a text string.
void print_text(uint64_t x, uint64_t y, const char *text) {
    if (framebuffer == 0 || text == 0) {
        return;
    }

    uint64_t start_x = x;

    // White text.
    uint32_t color = make_color(255, 255, 255);

    while (*text) {
        if (*text == '\n') {
            x = start_x;
            y += 8;
        } else {
            draw_char(x, y, *text, color);
            x += 8;
        }

        text++;
    }
}