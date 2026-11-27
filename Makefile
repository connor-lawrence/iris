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

# Kernel linker script
KERNEL_LINKER_SCRIPT := arch/x86_64/linker.ld

# Bootloader source files and object file targets
BOOTLOADER_C_SOURCES := $(shell find $(BOOTLOADER_DIR) -type f -name '*.c')
BOOTLOADER_C_OBJECTS := $(patsubst %.c,$(BUILD_DIR)%.o,$(BOOTLOADER_C_SOURCES))

# Targets
KERNEL_ELF_TARGET := $(BUILD_DIR)iris.elf
BOOTLOADER_EFI_TARGET := $(BUILD_DIR)EFI/BOOT/BOOTX64.EFI

# Flags
COMPILE_FLAGS := -ffreestanding -no-pie -nostdlib -m64
S_COMPILE_FLAGS := -f elf64

###########################################################################################

all: $(KERNEL_ELF_TARGET) $(BOOTLOADER_EFI_TARGET)

# Compile C to object files
$(BUILD_DIR)%.o: %.c
	mkdir -p $(dir $@)
	gcc $(COMPILE_FLAGS) $(INCLUDE_FLAGS) -c $< -o $@

# Compile assembly to object files
$(BUILD_DIR)%.o: %.s
	mkdir -p $(dir $@)
	gcc $(COMPILE_FLAGS) $(INCLUDE_FLAGS) $(S_COMPILE_FLAGS) -c $< -o $@

# Link .o to iris.elf
$(KERNEL_ELF_TARGET): $(KERNEL_OBJECTS)
	mkdir -p $(dir $@)
	ld -T$(KERNEL_LINKER_SCRIPT) -o $@ $^

# ----------------------------------------------

# bootloader reciepes

# compile bootloader .c to .o
$(BUILD_DIR)$(BOOTLOADER_DIR)%.o: $(BOOTLOADER_DIR)%.c
	mkdir -p $(dir $@)
	gcc $(BOOTLOADER_C_COMPILE_FLAGS) $(BOOTLOADER_INCLUDE_FLAGS) $(INCLUDE_FLAGS) -c $< -o $@

# link objects to shared object
$(BUILD_DIR)bootloader.so: $(BOOTLOADER_C_OBJECTS) $(GNU_EFI_STARTUP_OBJECT)
	mkdir -p $(dir $@)
	ld $(BOOTLOADER_LINKER_FLAGS) -T $(BOOTLOADER_LINKER_SCRIPT) -o $@ $^ -L/usr/lib -lgnuefi -lefi

# convert
$(BOOTLOADER_EFI_TARGET): $(BUILD_DIR)bootloader.so
	mkdir -p $(dir $@)
	objcopy $(BOOTLOADER_OBJCOPY_FLAGS) $< $@

# -------------------------------------

clean:
	rm -rf $(BUILD_DIR)
