# Compiler and flags
CC = gcc
CFLAGS = -Wall -g

# Directories
SRC_DIR = .
OBJ_DIR = obj
BIN_DIR = bin

# Source files
SOURCES = main.c menu.c shell/shell.c shell/alpha_router.c modules/intro_modules.c modules/custom_ui_modules.c utilities/utilities.c

# Object files
OBJECTS = $(patsubst %.c,$(OBJ_DIR)/%.o,$(SOURCES))

# Executable
EXEC = $(BIN_DIR)/main

# Configuration marker
CONFIGURED = .path_configured

# Default target
build: setup $(EXEC)

# Setup target - runs first-time configuration if needed
setup:
	@if [ ! -f $(CONFIGURED) ]; then \
		bash scripts/first_time_setup.sh; \
	fi

# Link object files to create the executable
$(EXEC): $(OBJECTS)
	@mkdir -p $(BIN_DIR)
	$(CC) $(OBJECTS) -o $(EXEC)
	@echo ""
	@sleep 0.5
	@width=$$(tput cols); \
	box_width=54; \
	padding=$$((( $$width - $$box_width ) / 2 )); \
	title="Build Successful! 🎉"; \
	title_length=22; \
	inner_width=52; \
	title_padding=$$((( $$inner_width - $$title_length ) / 2 )); \
	title_padding_right=$$(($$inner_width - $$title_length - $$title_padding)); \
	printf "%$${padding}s" ""; \
	echo "\033[1;32m╔══════════════════════════════════════════════════════╗\033[0m"; \
	printf "%$${padding}s" ""; \
	printf "\033[1;32m║%*s%s%*s║\033[0m\n" $$title_padding "" "$$title" $$title_padding_right ""; \
	printf "%$${padding}s" ""; \
	echo "\033[1;32m╚══════════════════════════════════════════════════════╝\033[0m"
	@echo ""
	@sleep 0.3
	@width=$$(tput cols); \
	box_width=54; \
	padding=$$((( $$width - $$box_width ) / 2 )); \
	printf "%$${padding}s" ""; \
	echo "\033[1;36mTo start Shell-Z, run:\033[0m"; \
	printf "%$${padding}s" ""; \
	echo "\033[1;33m  ./bin/main\033[0m"
	@echo ""
	@sleep 0.3
	@width=$$(tput cols); \
	box_width=54; \
	padding=$$((( $$width - $$box_width ) / 2 )); \
	printf "%$${padding}s" ""; \
	echo "\033[0;36mOther useful commands:\033[0m"; \
	printf "%$${padding}s" ""; \
	echo "  \033[0;33mmake clean\033[0m       - Clean build files"; \
	printf "%$${padding}s" ""; \
	echo "  \033[0;33mmake reconfigure\033[0m - Reconfigure paths"; \
	printf "%$${padding}s" ""; \
	echo "  \033[0;33malpha help\033[0m       - Show available commands (inside Shell-Z)"
	@echo ""

# Compile source files to object files
$(OBJ_DIR)/%.o: %.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c $< -o $@

# Clean up generated files
clean:
	rm -f $(OBJECTS) $(EXEC)

# Reconfigure paths (useful if repo is moved)
reconfigure:
	rm -f $(CONFIGURED)
	bash scripts/configure_paths.sh
	touch $(CONFIGURED)

.PHONY: build setup clean reconfigure
