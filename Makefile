# PonchikOS - Build Configuration

# Tools
CC = clang

# Target architecture
TARGET = x86_64-unknown-none-elf

# Directories
BUILD_DIR = build
KERNEL_DIR = kernel

# Output
KERNEL = $(BUILD_DIR)/kernel.elf

# Source files
SOURCES = \
    $(KERNEL_DIR)/kernel.c \
    $(KERNEL_DIR)/graphics.c \
    $(KERNEL_DIR)/kernel_utils.c \
    $(KERNEL_DIR)/limine/limine_requests.c

# Object files
OBJECTS = $(patsubst %.c,$(BUILD_DIR)/%.o,$(SOURCES))

# Compiler flags
CFLAGS = \
	--target=$(TARGET) \
	-std=gnu11 \
	-O2 \
	-Wall \
	-Wextra \
	-ffreestanding \
	-fno-builtin \
	-fno-stack-protector \
	-fno-pic \
	-fno-pie \
	-fno-asynchronous-unwind-tables \
	-fno-unwind-tables \
	-mno-red-zone \
	-mno-mmx \
	-mno-sse \
	-mcmodel=kernel

# Include directories
CPPFLAGS = -Ilib/limine

# Linker flags
LDFLAGS = \
	--target=$(TARGET) \
	-fuse-ld=lld \
	-nostdlib \
	-static \
	-Wl,-T,$(KERNEL_DIR)/linker.ld \
	-Wl,-z,max-page-size=0x1000 \
	-Wl,-z,noexecstack \
	-Wl,--gc-sections \
	-Wl,--build-id=none \
	-Wl,-m,elf_x86_64

# Default target
.PHONY: all
all: $(KERNEL)

# Compile C source files
$(BUILD_DIR)/%.o: %.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) $(CPPFLAGS) -c $< -o $@

# Link kernel
$(KERNEL): $(OBJECTS)
	$(CC) $(LDFLAGS) $(OBJECTS) -o $@

# Clean build files
.PHONY: clean
clean:
	rm -rf $(BUILD_DIR)

# Include generated dependencies
-include $(OBJECTS:.o=.d)

# Limine
LIMINE_DIR = tools/limine-binary

# ISO configuration
ISO_ROOT = iso_root
ISO = build/PonchikOS.iso

# Create bootable ISO
$(ISO): $(KERNEL) boot/limine.conf
	rm -rf $(ISO_ROOT)

	mkdir -p $(ISO_ROOT)/boot/limine
	mkdir -p $(ISO_ROOT)/EFI/BOOT

	cp $(KERNEL) $(ISO_ROOT)/boot/kernel.elf
	cp boot/limine.conf $(ISO_ROOT)/boot/limine/limine.conf

	cp $(LIMINE_DIR)/limine-uefi-cd.bin \
		$(ISO_ROOT)/boot/limine/

	cp $(LIMINE_DIR)/BOOTX64.EFI \
		$(ISO_ROOT)/EFI/BOOT/

	xorriso -as mkisofs -R -r -J \
		--efi-boot boot/limine/limine-uefi-cd.bin \
		-efi-boot-part \
		--efi-boot-image \
		--protective-msdos-label \
		$(ISO_ROOT) -o $(ISO)

.PHONY: iso
iso: $(ISO)