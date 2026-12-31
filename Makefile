.PHONY: all clean

# Main directories
TOP_DIRS := $(wildcard */)
BOOTLOADER_DIR := bootloader/
BUILD_DIR := build/
INCLUDE_DIR := include/

# Main directories containing kernel source files
KERNEL_SOURCE_TOP_DIRS := $(filter-out $(BOOTLOADER_DIR) $(BUILD_DIR) $(INCLUDE_DIR), $(TOP_DIRS))

# Kernel source files
KERNEL_C_SOURCES := $(wildcard $(KERNEL_SOURCE_TOP_DIRS)**/*.c)

# Kernel object file targets
KERNEL_C_OBJECTS := $(patsubst %.c, $(BUILD_DIR)%.o, $(KERNEL_C_SOURCES))
KERNEL_OBJECTS := $(KERNEL_C_OBJECTS)

# Include directories
INCLUDE_DIRS := $(wildcard **/include)

# Compiler Flags
INCLUDE_FLAGS := $(addprefix -I, $(INCLUDE_DIRS))
C_WARNINGS := -Wall -Wextra -Wpedantic -Wshadow -Wconversion -Wmissing-prototypes
C_FLAGS := -m64 -ffreestanding -nostdlib -fno-pie -fno-stack-protector -mno-red-zone $(C_WARNINGS) $(INCLUDE_FLAGS)

# Kernel linker script
KERNEL_LINKER_SCRIPT := arch/x86_64/linker.ld

# Linker flags
LINKER_FLAGS := -T$(KERNEL_LINKER_SCRIPT) -nostdlib -no-pie

# Targets
KERNEL_ELF_TARGET := $(BUILD_DIR)iris.elf

# ----------------------------------------------------------------

all: $(KERNEL_ELF_TARGET)

# Compile C to object files
$(KERNEL_C_OBJECTS): $(BUILD_DIR)%.o: %.c
	mkdir -p $(dir $@)
	gcc $(C_FLAGS) -c $< -o $@

# Link objects into iris.elf
$(KERNEL_ELF_TARGET): $(KERNEL_OBJECTS)
	mkdir -p $(dir $@)
	gcc $(LINKER_FLAGS) -o $@ $^

# ----------------------------------------------------------------

clean:
	rm -rf ./$(BUILD_DIR)



# If assembly is needed:

# KERNEL_S_SOURCES := $(wildcard $(KERNEL_SOURCE_TOP_DIRS)**/*.s)
# KERNEL_S_OBJECTS := $(patsubst %.s, $(BUILD_DIR)%.o, $(KERNEL_S_SOURCES))
# KERNEL_OBJECTS += $(KERNEL_S_OBJECTS)
# S_FLAGS := -m64

# # Compile assembly to object files
# $(BUILD_DIR)%.o: %.s
# 	mkdir -p $(dir $@)
# 	gcc $(S_FLAGS) -c $< -o $@

# ----------------------------------------------------------------

# TODO Bootloader stuff:

# BOOTLOADER_C_SOURCES := $(shell find $(BOOTLOADER_DIR) -type f -name '*.c')
# BOOTLOADER_C_OBJECTS := $(patsubst %.c,$(BUILD_DIR)%.o,$(BOOTLOADER_C_SOURCES))
# BOOTLOADER_EFI_TARGET := $(BUILD_DIR)EFI/BOOT/BOOTX64.EFI
# all: $(KERNEL_ELF_TARGET) $(BOOTLOADER_EFI_TARGET)