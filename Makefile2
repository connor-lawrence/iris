.PHONY: all clean

# dirs
TOP_DIRS := $(wildcard */)
BOOTLOADER_DIR := bootloader/
BUILD_DIR := build/

# Filters dirs to only ones that contain kernel .c and .s
KERNEL_SOURCE_TOP_DIRS := $(filter-out $(BOOTLOADER_DIR) $(BUILD_DIR) include/,$(TOP_DIRS))

# Recursively finds .c and .s in the filtered dirs
KERNEL_C_SOURCES := $(shell find $(KERNEL_SOURCE_TOP_DIRS) -type f -name '*.c')
KERNEL_S_SOURCES := $(shell find $(KERNEL_SOURCE_TOP_DIRS) -type f -name '*.s')

# lists the .o targets
KERNEL_C_OBJECTS := $(patsubst %.c,$(BUILD_DIR)%.o,$(KERNEL_C_SOURCES))
KERNEL_S_OBJECTS := $(patsubst %.s,$(BUILD_DIR)%.o,$(KERNEL_S_SOURCES))
KERNEL_OBJECTS := $(KERNEL_C_OBJECTS) $(KERNEL_S_OBJECTS)

# Includes
INCLUDE_DIRS := $(shell find . -type d -name include)


# Kernel linker
KERNEL_LINKER_SCRIPT := arch/x86_64/linker.ld

# finds Bootloader source files and lists targets
BOOTLOADER_C_SOURCES := $(shell find $(BOOTLOADER_DIR) -type f -name '*.c')
BOOTLOADER_C_OBJECTS := $(patsubst %.c,$(BUILD_DIR)%.o,$(BOOTLOADER_C_SOURCES))
GNU_EFI_STARTUP_OBJECT := /usr/lib/crt0-efi-x86_64.o

# Bootloader linker
BOOTLOADER_LINKER_SCRIPT := /usr/lib/elf_x86_64_efi.lds


------------------------------------

# Flags
KERNEL_C_COMPILE_FLAGS := -ffreestanding -fno-pie -fno-stack-protector -m64 -mno-red-zone -Wall -Wextra -Wpedantic -Wshadow -Wconversion -Wmissing-prototypes
KERNEL_S_COMPILE_FLAGS := -m64
INCLUDE_FLAGS := $(addprefix -I,$(INCLUDE_DIRS))

# BOOTLOADER_C_COMPILE_FLAGS := -m64 -ffreestanding -fpic -fshort-wchar -fno-stack-protector -fno-stack-check -mno-red-zone -maccumulate-outgoing-args -DGNU_EFI_USE_MS_ABI -Wall -Wextra

BOOTLOADER_INCLUDE_FLAGS := -I/usr/include/efi -I/usr/include/efi/x86_64
BOOTLOADER_OBJCOPY_FLAGS := --target=efi-app-x86_64 -j .text -j .sdata -j .data -j .rodata -j .dynamic -j .dynsym -j .rel -j .rela -j .reloc

---------------------------------------

# Targets


KERNEL_ELF_TARGET := $(BUILD_DIR)iris.elf
BOOTLOADER_EFI_TARGET := $(BUILD_DIR)EFI/BOOT/BOOTX64.EFI

----------------------------------------

all: $(KERNEL_ELF_TARGET) $(BOOTLOADER_EFI_TARGET)

# kernel recipies

# Compile kernel .c to .o
$(BUILD_DIR)%.o: %.c
	mkdir -p $(dir $@)
	gcc $(KERNEL_C_COMPILE_FLAGS) $(INCLUDE_FLAGS) -c $< -o $@

# Compile kernel .s to .o
$(BUILD_DIR)%.o: %.s
	mkdir -p $(dir $@)
	gcc $(KERNEL_S_COMPILE_FLAGS) -c $< -o $@

# Link .o to kernel (iris.elf)
$(KERNEL_ELF_TARGET): $(KERNEL_OBJECTS)
	mkdir -p $(dir $@)
	ld -T $(KERNEL_LINKER_SCRIPT) -o $@ $^

----------------------------------------------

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

-------------------------------------

clean:
	rm -rf $(BUILD_DIR)




# Kernel:

# all-files
# (sort-out-sources)
# files.c
# (compiler)
# files.o
# (linker)
# file.elf

# ---------

# Bootloader:

# all-files
# (sort-out-sources)
# files.c
# (compiler)
# files.o
# (UEFI-linker)
# file.EFI