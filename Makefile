# Makefile for MyUtils Project - Complete Version (Features 1-5)
# Supports Static, Dynamic Libraries, Man Pages, and Installation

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

# Installation directories
PREFIX = /usr/local
BINDIR = $(PREFIX)/bin
LIBDIR = $(PREFIX)/lib
MANDIR = $(PREFIX)/share/man
MAN1DIR = $(MANDIR)/man1
MAN3DIR = $(MANDIR)/man3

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

# Man page sources
MAN1_PAGES = $(wildcard man/man1/*.1)
MAN3_PAGES = $(wildcard man/man3/*.3)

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
run: run-static

run-static: $(TARGET_STATIC)
	@echo "Running static executable (self-contained):"
	./$(TARGET_STATIC)

run-dynamic: $(TARGET_DYNAMIC)
	@echo "Running dynamic executable (requires shared library):"
	@echo "Setting LD_LIBRARY_PATH to include ./lib"
	LD_LIBRARY_PATH=./lib:$$LD_LIBRARY_PATH ./$(TARGET_DYNAMIC)

# Compare file sizes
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

# Preview man pages
man-preview:
	@echo "=== Previewing Man Pages ==="
	@if [ -f "man/man1/client.1" ]; then \
		echo "Previewing main program man page:"; \
		man -l man/man1/client.1 || echo "Could not preview client.1"; \
		echo "---"; \
	fi
	@for manpage in $(MAN3_PAGES); do \
		if [ -f "$$manpage" ]; then \
			echo "Previewing $$(basename $$manpage):"; \
			man -l "$$manpage" || echo "Could not preview $$manpage"; \
			echo "---"; \
		fi \
	done

# Format man pages (create formatted versions)
man-format: $(MAN1_PAGES) $(MAN3_PAGES)
	@echo "Formatting man pages..."
	@mkdir -p formatted_man/man1 formatted_man/man3
	@for manpage in $(MAN1_PAGES); do \
		if [ -f "$$manpage" ]; then \
			base=$$(basename "$$manpage"); \
			groff -man -Tutf8 "$$manpage" > "formatted_man/man1/$$base.txt" 2>/dev/null || \
			echo "Could not format $$manpage"; \
		fi \
	done
	@for manpage in $(MAN3_PAGES); do \
		if [ -f "$$manpage" ]; then \
			base=$$(basename "$$manpage"); \
			groff -man -Tutf8 "$$manpage" > "formatted_man/man3/$$base.txt" 2>/dev/null || \
			echo "Could not format $$manpage"; \
		fi \
	done
	@echo "Formatted man pages created in formatted_man/"

# Install target
install: all $(TARGET_STATIC)
	@echo "=== Installing MyUtils ==="
	@echo "Installing to prefix: $(PREFIX)"
	
	# Create directories
	install -d -m 755 $(DESTDIR)$(BINDIR)
	install -d -m 755 $(DESTDIR)$(LIBDIR)
	install -d -m 755 $(DESTDIR)$(MAN1DIR)
	install -d -m 755 $(DESTDIR)$(MAN3DIR)
	
	# Install executables
	install -m 755 $(TARGET_STATIC) $(DESTDIR)$(BINDIR)/client
	@echo "Installed executable: $(DESTDIR)$(BINDIR)/client"
	
	# Install dynamic library (if exists)
	if [ -f "$(LIBRARY_DYNAMIC)" ]; then \
		install -m 755 $(LIBRARY_DYNAMIC) $(DESTDIR)$(LIBDIR)/; \
		echo "Installed library: $(DESTDIR)$(LIBDIR)/libmyutils.so"; \
	fi
	
	# Install static library (if exists)
	if [ -f "$(LIBRARY_STATIC)" ]; then \
		install -m 644 $(LIBRARY_STATIC) $(DESTDIR)$(LIBDIR)/; \
		echo "Installed static library: $(DESTDIR)$(LIBDIR)/libmyutils.a"; \
	fi
	
	# Install man pages
	for manpage in $(MAN1_PAGES); do \
		if [ -f "$$manpage" ]; then \
			install -m 644 "$$manpage" $(DESTDIR)$(MAN1DIR)/; \
			echo "Installed man page: $(DESTDIR)$(MAN1DIR)/$$(basename $$manpage)"; \
		fi \
	done
	
	for manpage in $(MAN3_PAGES); do \
		if [ -f "$$manpage" ]; then \
			install -m 644 "$$manpage" $(DESTDIR)$(MAN3DIR)/; \
			echo "Installed man page: $(DESTDIR)$(MAN3DIR)/$$(basename $$manpage)"; \
		fi \
	done
	
	# Update man database
	if command -v mandb >/dev/null 2>&1; then \
		echo "Updating man database..."; \
		mandb >/dev/null 2>&1 || true; \
	fi
	
	@echo ""
	@echo "=== Installation Complete ==="
	@echo "You can now run: client"
	@echo "View man pages: man client, man mystrlen, etc."

# Uninstall target
uninstall:
	@echo "=== Uninstalling MyUtils ==="
	
	# Remove executables
	rm -f $(DESTDIR)$(BINDIR)/client
	rm -f $(DESTDIR)$(BINDIR)/client_static
	rm -f $(DESTDIR)$(BINDIR)/client_dynamic
	
	# Remove libraries
	rm -f $(DESTDIR)$(LIBDIR)/libmyutils.so
	rm -f $(DESTDIR)$(LIBDIR)/libmyutils.a
	
	# Remove man pages
	for manpage in $(MAN1_PAGES); do \
		if [ -f "$$manpage" ]; then \
			rm -f $(DESTDIR)$(MAN1DIR)/$$(basename $$manpage); \
		fi \
	done
	
	for manpage in $(MAN3_PAGES); do \
		if [ -f "$$manpage" ]; then \
			rm -f $(DESTDIR)$(MAN3DIR)/$$(basename $$manpage); \
		fi \
	done
	
	# Update man database
	if command -v mandb >/dev/null 2>&1; then \
		echo "Updating man database..."; \
		mandb >/dev/null 2>&1 || true; \
	fi
	
	@echo "Uninstallation complete"

# Test installation locally (without sudo)
install-local: all
	@echo "=== Local Installation Test ==="
	@mkdir -p test_install/bin test_install/lib test_install/share/man/man1 test_install/share/man/man3
	
	# Copy files locally
	cp $(TARGET_STATIC) test_install/bin/client
	cp $(MAN1_PAGES) test_install/share/man/man1/ 2>/dev/null || true
	cp $(MAN3_PAGES) test_install/share/man/man3/ 2>/dev/null || true
	
	@echo "Local installation created in test_install/"
	@echo "Test running: export PATH=$$PWD/test_install/bin:$$PATH; export MANPATH=$$PWD/test_install/share/man:$$MANPATH"
	@echo "Then try: client && man client"

# Clean build artifacts
clean:
	rm -rf $(OBJ_DIR)/*.o $(OBJ_DIR)/lib/*.o $(OBJ_DIR)/lib_dynamic/*.o \
	       $(TARGET_STATIC) $(TARGET_DYNAMIC) $(LIBRARY_STATIC) $(LIBRARY_DYNAMIC)
	@echo "Build artifacts cleaned"

# Clean everything including directories
distclean: clean
	rm -rf $(OBJ_DIR) $(BIN_DIR) $(LIB_DIR) formatted_man test_install
	@echo "All build directories cleaned"

# Install directories
install-dirs: $(BIN_DIR) $(OBJ_DIR) $(LIB_OBJ_DIR) $(LIB_OBJ_DIR_DYNAMIC) $(LIB_DIR)
	@echo "Build directories created"

# Show help
help:
	@echo "=== MyUtils Project Makefile Targets ==="
	@echo ""
	@echo "BUILD TARGETS:"
	@echo "  all          - Build both static and dynamic versions (default)"
	@echo "  static       - Build only static version"
	@echo "  dynamic      - Build only dynamic version"
	@echo "  install-dirs - Create build directories"
	@echo ""
	@echo "RUN TARGETS:"
	@echo "  run          - Run the static executable"
	@echo "  run-static   - Run the static executable"
	@echo "  run-dynamic  - Run the dynamic executable (sets LD_LIBRARY_PATH)"
	@echo ""
	@echo "ANALYSIS TARGETS:"
	@echo "  compare      - Compare file sizes between static and dynamic"
	@echo "  analyze      - Analyze library symbols and contents"
	@echo "  check-deps   - Check dynamic executable dependencies"
	@echo "  test-fail    - Demonstrate dynamic linking failure without path"
	@echo "  set-path     - Show how to set LD_LIBRARY_PATH"
	@echo ""
	@echo "MAN PAGE TARGETS:"
	@echo "  man-preview  - Preview all man pages"
	@echo "  man-format   - Create formatted text versions of man pages"
	@echo ""
	@echo "INSTALLATION TARGETS:"
	@echo "  install      - System-wide installation (requires sudo)"
	@echo "  install-local- Local testing installation (no sudo)"
	@echo "  uninstall    - Remove installed files"
	@echo ""
	@echo "CLEANING TARGETS:"
	@echo "  clean        - Remove build artifacts"
	@echo "  distclean    - Remove all build directories and files"
	@echo ""
	@echo "  help         - Show this help message"

# Phony targets
.PHONY: all static dynamic run run-static run-dynamic compare analyze check-deps test-fail set-path
.PHONY: man-preview man-format install uninstall install-local clean distclean install-dirs help

