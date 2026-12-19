#include <stdint.h>
#include <limine.h>

#include "limine_requests.h"

// Limine base revision.
__attribute__((used, section(".limine_requests")))
static volatile uint64_t base_revision[] =
    LIMINE_BASE_REVISION(6);

// Request markers.
__attribute__((used, section(".limine_requests_start")))
static volatile uint64_t requests_start[] =
    LIMINE_REQUESTS_START_MARKER;

__attribute__((used, section(".limine_requests_end")))
static volatile uint64_t requests_end[] =
    LIMINE_REQUESTS_END_MARKER;

// Request framebuffer from Limine.
__attribute__((used, section(".limine_requests")))
static volatile struct limine_framebuffer_request framebuffer_request = {
    .id = LIMINE_FRAMEBUFFER_REQUEST_ID,
    .revision = 0
};

void limine_init(void) {
    if (!LIMINE_BASE_REVISION_SUPPORTED(base_revision)) {
        for (;;) {
            __asm__ volatile ("hlt");
        }
    }

    if (framebuffer_request.response == 0 ||
        framebuffer_request.response->framebuffer_count == 0) {
        for (;;) {
            __asm__ volatile ("hlt");
        }
    }
}

struct limine_framebuffer *limine_get_framebuffer(void) {
    if (framebuffer_request.response == 0 ||
        framebuffer_request.response->framebuffer_count == 0) {
        return 0;
    }

    return framebuffer_request.response->framebuffers[0];
}