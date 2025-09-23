# Makefile for Static and Dynamic Library Build
# Project configuration
PROJECT_NAME_STATIC = client_static
PROJECT_NAME_DYNAMIC = client_dynamic
TARGET_STATIC = bin/$(PROJECT_NAME_STATIC)
TARGET_DYNAMIC = bin/$(PROJECT_NAME_DYNAMIC)

LIBRARY_STATIC = lib/libmyutils.a
LIBRARY_DYNAMIC = lib/libmyutils.so

# Directory structure
SRC_DIR = src
LIB_SRC_DIR = libsrc
OBJ_DIR = obj
LIB_OBJ_DIR = $(OBJ_DIR)/lib
LIB_OBJ_DIR_DYNAMIC = $(OBJ_DIR)/lib_dynamic
BIN_DIR = bin
LIB_DIR = lib
INCLUDE_DIR = include

# Compiler and flags
CC = gcc
CFLAGS = -Wall -Wextra -g -I$(INCLUDE_DIR)
CFLAGS_DYNAMIC = $(CFLAGS) -fPIC  # Position Independent Code for shared libraries
AR = ar
ARFLAGS = rcs
RANLIB = ranlib

# Source files
MAIN_SOURCE = $(SRC_DIR)/main.c
LIB_SOURCES = $(wildcard $(LIB_SRC_DIR)/*.c)

# Object files
MAIN_OBJ = $(OBJ_DIR)/main.o
LIB_OBJS = $(LIB_SOURCES:$(LIB_SRC_DIR)/%.c=$(LIB_OBJ_DIR)/%.o)
LIB_OBJS_DYNAMIC = $(LIB_SOURCES:$(LIB_SRC_DIR)/%.c=$(LIB_OBJ_DIR_DYNAMIC)/%.o)

# Default target - build both static and dynamic
all: static dynamic

# Static library targets
static: $(TARGET_STATIC)

# Dynamic library targets
dynamic: $(TARGET_DYNAMIC)

# Link static executable
$(TARGET_STATIC): $(MAIN_OBJ) $(LIBRARY_STATIC) | $(BIN_DIR)
	$(CC) $(MAIN_OBJ) -L$(LIB_DIR) -lmyutils -o $@
	@echo "Static linking successful: $@"

# Link dynamic executable
$(TARGET_DYNAMIC): $(MAIN_OBJ) $(LIBRARY_DYNAMIC) | $(BIN_DIR)
	$(CC) $(MAIN_OBJ) -L$(LIB_DIR) -lmyutils -o $@
	@echo "Dynamic linking successful: $@"

# Build static library
$(LIBRARY_STATIC): $(LIB_OBJS) | $(LIB_DIR)
	$(AR) $(ARFLAGS) $@ $(LIB_OBJS)
	$(RANLIB) $@
	@echo "Static library created: $@"

# Build dynamic library
$(LIBRARY_DYNAMIC): $(LIB_OBJS_DYNAMIC) | $(LIB_DIR)
	$(CC) -shared $(LIB_OBJS_DYNAMIC) -o $@
	@echo "Dynamic library created: $@"

# Compile main application
$(OBJ_DIR)/%.o: $(SRC_DIR)/%.c | $(OBJ_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

# Compile static library components
$(LIB_OBJ_DIR)/%.o: $(LIB_SRC_DIR)/%.c | $(LIB_OBJ_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

# Compile dynamic library components (with -fPIC)
$(LIB_OBJ_DIR_DYNAMIC)/%.o: $(LIB_SRC_DIR)/%.c | $(LIB_OBJ_DIR_DYNAMIC)
	$(CC) $(CFLAGS_DYNAMIC) -c $< -o $@

# Create directories
$(BIN_DIR) $(OBJ_DIR) $(LIB_OBJ_DIR) $(LIB_OBJ_DIR_DYNAMIC) $(LIB_DIR):
	mkdir -p $@

# Run programs
run-static: $(TARGET_STATIC)
	@echo "Running static executable (self-contained):"
	./$(TARGET_STATIC)

run-dynamic: $(TARGET_DYNAMIC)
	@echo "Running dynamic executable (requires shared library):"
	@echo "Setting LD_LIBRARY_PATH to include ./lib"
	LD_LIBRARY_PATH=./lib:$$LD_LIBRARY_PATH ./$(TARGET_DYNAMIC)

# Compare file sizes (fixed version)
compare: $(TARGET_STATIC) $(TARGET_DYNAMIC)
	@echo "=== File Size Comparison ==="
	@echo "Files and their sizes:"
	@ls -lh $(TARGET_STATIC) $(TARGET_DYNAMIC) $(LIBRARY_STATIC) $(LIBRARY_DYNAMIC) | awk '{printf "%-8s %s\n", $$5, $$9}'
	@echo ""
	@echo "=== Detailed Analysis ==="
	@STATIC_SIZE=$$(wc -c < $(TARGET_STATIC) 2>/dev/null || stat -c%s $(TARGET_STATIC) 2>/dev/null || echo "0"); \
	DYNAMIC_SIZE=$$(wc -c < $(TARGET_DYNAMIC) 2>/dev/null || stat -c%s $(TARGET_DYNAMIC) 2>/dev/null || echo "0"); \
	if [ "$$STATIC_SIZE" -gt 0 ] && [ "$$DYNAMIC_SIZE" -gt 0 ]; then \
		DIFF=$$((STATIC_SIZE - DYNAMIC_SIZE)); \
		PERCENT=$$((DIFF * 100 / STATIC_SIZE)); \
		echo "Static executable:  $$STATIC_SIZE bytes"; \
		echo "Dynamic executable: $$DYNAMIC_SIZE bytes"; \
		echo "Size difference:    $$DIFF bytes ($$PERCENT% reduction)"; \
	else \
		echo "Using ls output above for size comparison"; \
	fi

# Analyze libraries
analyze: $(LIBRARY_STATIC) $(LIBRARY_DYNAMIC)
	@echo "=== Static Library Analysis ==="
	@echo "Contents:"
	@ar -t $(LIBRARY_STATIC)
	@echo ""
	@echo "Symbols (first 10):"
	@nm $(LIBRARY_STATIC) 2>/dev/null | head -10 || echo "nm not available"
	@echo ""
	@echo "=== Dynamic Library Analysis ==="
	@echo "Dynamic Symbols (first 10):"
	@nm -D $(LIBRARY_DYNAMIC) 2>/dev/null | head -10 || echo "nm not available"
	@echo ""
	@echo "Library type:"
	@file $(LIBRARY_DYNAMIC) 2>/dev/null || echo "file command not available"

# Check dependencies
check-deps: $(TARGET_DYNAMIC)
	@echo "=== Dynamic Executable Dependencies ==="
	@ldd $(TARGET_DYNAMIC) 2>/dev/null || \
	 (echo "ldd failed or not available. Library dependencies:"; \
	  objdump -p $(TARGET_DYNAMIC) 2>/dev/null | grep NEEDED || echo "Cannot check dependencies")

# Test dynamic loading without setting path (should fail)
test-fail: $(TARGET_DYNAMIC)
	@echo "=== Testing dynamic executable without LD_LIBRARY_PATH (should fail) ==="
	-./$(TARGET_DYNAMIC) 2>&1 | head -5
	@echo "This demonstrates why LD_LIBRARY_PATH is necessary."

# Set library path for current shell session
set-path:
	@echo "Run this command to permanently set LD_LIBRARY_PATH for this session:"
	@echo "export LD_LIBRARY_PATH=$(PWD)/lib:$$LD_LIBRARY_PATH"
	@echo ""
	@echo "Or add to your ~/.bashrc for persistence:"
	@echo "echo 'export LD_LIBRARY_PATH=$(PWD)/lib:\$$LD_LIBRARY_PATH' >> ~/.bashrc"

# Clean build artifacts
clean:
	rm -rf $(OBJ_DIR)/*.o $(OBJ_DIR)/lib/*.o $(OBJ_DIR)/lib_dynamic/*.o \
	       $(TARGET_STATIC) $(TARGET_DYNAMIC) $(LIBRARY_STATIC) $(LIBRARY_DYNAMIC)
	@echo "Build artifacts cleaned"

# Clean everything including directories
distclean: clean
	rm -rf $(OBJ_DIR) $(BIN_DIR) $(LIB_DIR)
	@echo "All build directories cleaned"

# Install directories
install: $(BIN_DIR) $(OBJ_DIR) $(LIB_OBJ_DIR) $(LIB_OBJ_DIR_DYNAMIC) $(LIB_DIR)
	@echo "Build directories created"

# Show help
help:
	@echo "Available targets:"
	@echo "  all          - Build both static and dynamic versions (default)"
	@echo "  static       - Build only static version"
	@echo "  dynamic      - Build only dynamic version"
	@echo "  run-static   - Run the static executable"
	@echo "  run-dynamic  - Run the dynamic executable (sets LD_LIBRARY_PATH)"
	@echo "  compare      - Compare file sizes between static and dynamic"
	@echo "  analyze      - Analyze library symbols and contents"
	@echo "  check-deps   - Check dynamic executable dependencies"
	@echo "  test-fail    - Demonstrate dynamic linking failure without path"
	@echo "  set-path     - Show how to set LD_LIBRARY_PATH"
	@echo "  clean        - Remove build artifacts"
	@echo "  distclean    - Remove all build directories"
	@echo "  install      - Create build directories"
	@echo "  help         - Show this help message"

# Phony targets
.PHONY: all static dynamic run-static run-dynamic compare analyze check-deps test-fail set-path clean distclean install help
