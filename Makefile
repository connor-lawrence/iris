.PHONY: all clean

# Main directories
TOP_DIRS := $(wildcard */)
BOOTLOADER_DIR := bootloader/
BUILD_DIR := build/
KERNEL_BUILD_DIR := kernel/
INCLUDE_DIR := include/

# Main directories containing kernel source files
KERNEL_SOURCE_TOP_DIRS := $(filter-out $(BOOTLOADER_DIR) $(BUILD_DIR) $(INCLUDE_DIR), $(TOP_DIRS))

# Kernel source files
KERNEL_C_SOURCES := $(shell find $(KERNEL_SOURCE_TOP_DIRS) -type f -name '*.c')
KERNEL_S_SOURCES := $(shell find $(KERNEL_SOURCE_TOP_DIRS) -type f -name '*.s')

# Kernel object file targets
KERNEL_C_OBJECTS := $(patsubst %.c,$(BUILD_DIR)$(KERNEL_BUILD_DIR)%.o,$(KERNEL_C_SOURCES))
KERNEL_S_OBJECTS := $(patsubst %.s,$(BUILD_DIR)$(KERNEL_BUILD_DIR)%.o,$(KERNEL_S_SOURCES))
KERNEL_OBJECTS := $(KERNEL_C_OBJECTS) $(KERNEL_S_OBJECTS)

# Include directories
INCLUDE_DIRS := $(shell find . -type d -name include)

# Flags
INCLUDE_FLAGS := $(addprefix -I, $(INCLUDE_DIRS))
C_WARNINGS := -Wall -Wextra -Wpedantic -Wshadow -Wconversion -Wmissing-prototypes
C_FLAGS := -m64 -ffreestanding -nostdlib -nostartfiles -fno-pie -fno-stack-protector -mno-red-zone $(C_WARNINGS) $(INCLUDE_FLAGS)
S_FLAGS := -m64
LINKER_FLAGS := -nostdlib -nostartfiles -no-pie

# Kernel linker script
KERNEL_LINKER_SCRIPT := arch/x86_64/linker.ld

# Target
KERNEL_ELF_TARGET := $(BUILD_DIR)iris.elf

# ----------------------------------------------------------------

# Bootloader source files
BOOTLOADER_C_SOURCES := $(shell find $(BOOTLOADER_DIR) -type f -name '*.c')

# Bootloader object file targets
BOOTLOADER_C_OBJECTS := $(patsubst %.c,$(BUILD_DIR)%.o,$(BOOTLOADER_C_SOURCES))

# Bootloader C flags
BOOTLOADER_C_FLAGS := $(patsubst -Wpedantic,-Wno-pedantic,$(C_FLAGS))

# Bootloader linker script
BOOTLOADER_LINKER_SCRIPT := bootloader/bootloader.ld

# Target
BOOTLOADER_EFI_TARGET := $(BUILD_DIR)EFI/BOOT/BOOTX64.EFI

# ----------------------------------------------------------------

all: $(KERNEL_ELF_TARGET) $(BOOTLOADER_EFI_TARGET)

# Compile C to object files
$(BUILD_DIR)$(KERNEL_BUILD_DIR)%.o: %.c
	@mkdir -p $(dir $@)
	gcc $(C_FLAGS) -c $< -o $@

# Compile assembly to object files
$(BUILD_DIR)$(KERNEL_BUILD_DIR)%.o: %.s
	@mkdir -p $(dir $@)
	gcc $(S_FLAGS) -c $< -o $@

# Link objects into iris.elf
$(KERNEL_ELF_TARGET): $(KERNEL_OBJECTS)
	@mkdir -p $(dir $@)
	gcc $(LINKER_FLAGS) -T$(KERNEL_LINKER_SCRIPT) -o $@ $^

# ----------------------------------------------------------------

# Compile C to object files
$(BUILD_DIR)$(BOOTLOADER_DIR)%.o: $(BOOTLOADER_DIR)%.c
	@mkdir -p $(dir $@)
	gcc $(BOOTLOADER_C_FLAGS) -I/usr/include/efi -I/usr/include/efi/x86_64 -c $< -o $@

# Link objects into BOOTX64.EFI
$(BOOTLOADER_EFI_TARGET): $(BOOTLOADER_C_OBJECTS)
	@mkdir -p $(dir $@)
	gcc $(LINKER_FLAGS) -T$(BOOTLOADER_LINKER_SCRIPT) -o $@ $^ -lefi

# ----------------------------------------------------------------

clean:
	rm -rf ./$(BUILD_DIR)
