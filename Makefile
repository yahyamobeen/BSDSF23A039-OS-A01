# Makefile for Static Library Build
# Project configuration
PROJECT_NAME = client_static
TARGET = bin/$(PROJECT_NAME)
LIBRARY = lib/libmyutils.a

# Directory structure
SRC_DIR = src
LIB_SRC_DIR = libsrc
OBJ_DIR = obj
LIB_OBJ_DIR = $(OBJ_DIR)/lib
BIN_DIR = bin
LIB_DIR = lib
INCLUDE_DIR = include

# Compiler and flags
CC = gcc
CFLAGS = -Wall -Wextra -g -I$(INCLUDE_DIR)
AR = ar
ARFLAGS = rcs
RANLIB = ranlib

# Source files
MAIN_SOURCE = $(SRC_DIR)/main.c
LIB_SOURCES = $(wildcard $(LIB_SRC_DIR)/*.c)

# Object files
MAIN_OBJ = $(OBJ_DIR)/main.o
LIB_OBJS = $(LIB_SOURCES:$(LIB_SRC_DIR)/%.c=$(LIB_OBJ_DIR)/%.o)

# Default target
all: $(TARGET)

# Link main executable with static library
$(TARGET): $(MAIN_OBJ) $(LIBRARY) | $(BIN_DIR)
	$(CC) $(MAIN_OBJ) -L$(LIB_DIR) -lmyutils -o $@
	@echo "Static linking successful: $@"

# Build static library
$(LIBRARY): $(LIB_OBJS) | $(LIB_DIR)
	$(AR) $(ARFLAGS) $@ $(LIB_OBJS)
	$(RANLIB) $@
	@echo "Static library created: $@"

# Compile main application
$(OBJ_DIR)/%.o: $(SRC_DIR)/%.c | $(OBJ_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

# Compile library components
$(LIB_OBJ_DIR)/%.o: $(LIB_SRC_DIR)/%.c | $(LIB_OBJ_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

# Create directories
$(BIN_DIR) $(OBJ_DIR) $(LIB_OBJ_DIR) $(LIB_DIR):
	mkdir -p $@

# Run the program
run: $(TARGET)
	./$(TARGET)

# Analyze the library
analyze: $(LIBRARY)
	@echo "=== Library Contents ==="
	ar -t $(LIBRARY)
	@echo "=== Library Symbols ==="
	nm $(LIBRARY)

# Analyze the executable
analyze-exe: $(TARGET)
	@echo "=== Executable Symbols ==="
	nm $(TARGET) | grep -E "(mystr|mygrep|wordCount)" || echo "No library symbols found in executable"

# Clean build artifacts
clean:
	rm -rf $(OBJ_DIR)/*.o $(OBJ_DIR)/lib/*.o $(TARGET) $(LIBRARY)

# Install directories
install: $(BIN_DIR) $(OBJ_DIR) $(LIB_OBJ_DIR) $(LIB_DIR)

# Phony targets
.PHONY: all run clean install analyze analyze-exe
