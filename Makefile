# #--------------------------------------------------------------
# # File: Makefile
# # Target: STM32H743ZI (Cortex-M7)
# # Purpose: Build + Static Analysis
# #--------------------------------------------------------------

# CC      = arm-none-eabi-gcc
# OBJCOPY = arm-none-eabi-objcopy
# SIZE    = arm-none-eabi-size

# CFLAGS  = -mcpu=cortex-m7 -mthumb -O0 -g -Wall -Wextra -Werror -DSTM32H743xx $(INCLUDE)
# LDFLAGS = -T ldscripts/stm32h743zi.ld

# INCLUDE = -Iinclude -Isrc -Istartup -Ildscripts 
# SRC     = src/sys_init.c src/main.c
# ASM     = startup/startup.s
# OBJ     = $(SRC:.c=.o) $(ASM:.s=.o)

# BUILD   = build
# TARGET  = $(BUILD)/firmware.elf
# BIN     = $(BUILD)/firmware.bin

# all: $(TARGET) $(BIN)

# $(TARGET): $(OBJ)
# 	$(CC) $(CFLAGS) -o $@ $^ $(LDFLAGS)
# 	$(SIZE) $@

# $(BIN): $(TARGET)
# 	$(OBJCOPY) -O binary $< $@

# clean:
# 	rm -f $(OBJ) $(TARGET) $(BIN)

# flash: $(BIN)
# 	openocd -f debug/openocd.cfg -c "program $(BIN) verify reset exit"

# #--------------------------------------------------------------
# # Static Analysis
# #--------------------------------------------------------------

# lint:
# 	# PC-LINT run (requires configuration file for MISRA rules)
# 	lint-nt -i include -i src -i startup -i ldscripts \
#             src/*.c startup/*.s

# flawfinder:
# 	flawfinder src/ include/ startup/


#--------------------------------------------------------------
# File: Makefile
# Target: STM32H743ZI (Cortex-M7)
# Purpose: Build + Static Analysis
#--------------------------------------------------------------

# Toolchain
CC      = arm-none-eabi-gcc
OBJCOPY = arm-none-eabi-objcopy
SIZE    = arm-none-eabi-size

# Directories
INCLUDE = -Iinclude -Isrc -Istartup -Ildscripts -ICMSIS/Core/Include
SRC     = src/sys_init.c src/main.c src/syscalls.c
ASM     = startup/startup.S   # Capital S for preprocessing
OBJ     = $(SRC:.c=.o) $(ASM:.S=.o)

BUILD   = build
TARGET  = $(BUILD)/firmware.elf
BIN     = $(BUILD)/firmware.bin

# Flags
CFLAGS  = -mcpu=cortex-m7 -mthumb -O0 -g -Wall -Wextra -Werror \
          -DSTM32H743xx $(INCLUDE)
LDFLAGS = -T ldscripts/stm32h743zi.ld -nostartfiles -nostdlib

#--------------------------------------------------------------
# Build Targets
#--------------------------------------------------------------

all: $(TARGET) $(BIN)

$(TARGET): $(OBJ)
	$(CC) $(CFLAGS) -o $@ $^ $(LDFLAGS)
	$(SIZE) $@

$(BIN): $(TARGET)
	$(OBJCOPY) -O binary $< $@

clean:
	rm -f $(OBJ) $(TARGET) $(BIN)

#--------------------------------------------------------------
# Flash Target (OpenOCD)
#--------------------------------------------------------------

flash: $(BIN)
	openocd -f debug/openocd.cfg -c "program $(BIN) verify reset exit"

#--------------------------------------------------------------
# Static Analysis
#--------------------------------------------------------------

lint:
	# PC-LINT run (requires configuration file for MISRA rules)
	lint-nt -i include -i src -i startup -i ldscripts src/*.c startup/*.S

flawfinder:
	flawfinder src/ include/ startup/
