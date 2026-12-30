.PHONY: all clean

# Main directories
TOP_DIRS := $(wildcard */)
BOOTLOADER_DIR := bootloader/
BUILD_DIR := build/

# Main directories that contain kernel source files
KERNEL_SOURCE_TOP_DIRS := $(filter-out $(BOOTLOADER_DIR) $(BUILD_DIR) include/,$(TOP_DIRS))

# Kernel source files
KERNEL_C_SOURCES := $(shell find $(KERNEL_SOURCE_TOP_DIRS) -type f -name '*.c')
KERNEL_S_SOURCES := $(shell find $(KERNEL_SOURCE_TOP_DIRS) -type f -name '*.s')

# Kernel object file targets
KERNEL_C_OBJECTS := $(patsubst %.c,$(BUILD_DIR)%.o,$(KERNEL_C_SOURCES))
KERNEL_S_OBJECTS := $(patsubst %.s,$(BUILD_DIR)%.o,$(KERNEL_S_SOURCES))
KERNEL_OBJECTS := $(KERNEL_C_OBJECTS) $(KERNEL_S_OBJECTS)

# Include directories
INCLUDE_DIRS := $(shell find . -type d -name include)
INCLUDE_FLAGS := $(addprefix -I,$(INCLUDE_DIRS))

# Flags
C_WARNINGS := -Wall -Wextra -Wpedantic -Wshadow -Wconversion -Wmissing-prototypes
C_FLAGS := -m64 -ffreestanding -nostdlib -fno-pie -fno-stack-protector -mno-red-zone $(C_WARNINGS) $(INCLUDE_FLAGS)
S_FLAGS := -m64

# Kernel linker script
KERNEL_LINKER_SCRIPT := arch/x86_64/linker.ld

# Bootloader source files and object file targets
# BOOTLOADER_C_SOURCES := $(shell find $(BOOTLOADER_DIR) -type f -name '*.c')
# BOOTLOADER_C_OBJECTS := $(patsubst %.c,$(BUILD_DIR)%.o,$(BOOTLOADER_C_SOURCES))

# Maybe...? TODO CHECK
# Bootloader linker script
# BOOTLOADER_LINKER_SCRIPT := arch/x86_64/linker.ld

# Targets
KERNEL_ELF_TARGET := $(BUILD_DIR)iris.elf
BOOTLOADER_EFI_TARGET := $(BUILD_DIR)EFI/BOOT/BOOTX64.EFI

################################################################

all: $(KERNEL_ELF_TARGET) $(BOOTLOADER_EFI_TARGET)

# --------------------------------------------------------------

# Compile C to object files
$(BUILD_DIR)%.o: %.c
	mkdir -p $(dir $@)
	gcc $(C_FLAGS) -c $< -o $@

# Compile assembly to object files
$(BUILD_DIR)%.o: %.s
	mkdir -p $(dir $@)
	gcc $(S_FLAGS) -c $< -o $@

# Link .o to iris.elf
$(KERNEL_ELF_TARGET): $(KERNEL_OBJECTS)
	mkdir -p $(dir $@)
	gcc -nostdlib -o $@ -T$(KERNEL_LINKER_SCRIPT) $^

# ==============================================================

clean:
	rm -rf $
