#!/bin/bash

# Shell-Z Path Configuration Script
# This script configures the base path for Shell-Z installation

RESET='\033[0m'
BOLD='\033[1m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'

CONFIG_FILE="include/config.h"

# Function to center text
center_text() {
    local text="$1"
    local width=$(tput cols)
    # Remove ANSI codes for length calculation
    local text_length=$(echo -e "$text" | sed 's/\x1b\[[0-9;]*m//g' | wc -c | tr -d ' ')
    local text_length=$((text_length - 1))
    local padding=$(( (width - text_length) / 2 ))
    printf "%${padding}s" ""
    echo -e "$text"
}

# Function to left-align text relative to centered box
left_align_to_box() {
    local text="$1"
    local width=$(tput cols)
    local box_width=54
    local padding=$(( (width - box_width) / 2 ))
    printf "%${padding}s" ""
    echo -e "$text"
}

# Function to left-align text without newline (for prompts)
left_align_to_box_inline() {
    local text="$1"
    local width=$(tput cols)
    local box_width=54
    local padding=$(( (width - box_width) / 2 ))
    printf "%${padding}s" ""
    echo -n -e "$text"
}

# Function to create centered box
print_centered_box() {
    local title="$1"
    local width=$(tput cols)
    local box_width=54
    local padding=$(( (width - box_width) / 2 ))
    local title_length=${#title}
    local inner_width=52  # box_width - 2 (for the borders)
    local title_padding=$(( (inner_width - title_length) / 2 ))
    local title_padding_right=$(( inner_width - title_length - title_padding ))
    
    printf "%${padding}s" ""
    echo -e "${BOLD}${BLUE}╔══════════════════════════════════════════════════════╗${RESET}"
    printf "%${padding}s" ""
    printf "${BOLD}${BLUE}║%*s%s%*s║${RESET}\n" $title_padding "" "$title" $title_padding_right ""
    printf "%${padding}s" ""
    echo -e "${BOLD}${BLUE}╚══════════════════════════════════════════════════════╝${RESET}"
}

print_centered_box "Shell-Z Path Configuration"
echo ""
sleep 0.3

# Get the absolute path of the Shell-Z directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_PATH="$(dirname "$SCRIPT_DIR")"

left_align_to_box "${GREEN}Detected installation path:${RESET}"
left_align_to_box "${YELLOW}$BASE_PATH${RESET}"
echo ""
sleep 0.3

# Ask user for confirmation
left_align_to_box_inline "${BOLD}Is this correct? (y/n): ${RESET}"
read -r response

if [[ ! "$response" =~ ^[Yy]$ ]]; then
    echo ""
    left_align_to_box "${YELLOW}Please enter the full path to your Shell-Z directory:${RESET}"
    read -r BASE_PATH
    
    # Expand ~ to home directory if present
    BASE_PATH="${BASE_PATH/#\~/$HOME}"
    
    # Check if directory exists
    if [ ! -d "$BASE_PATH" ]; then
        echo ""
        left_align_to_box "${RED}Error: Directory does not exist!${RESET}"
        exit 1
    fi
fi

# Create the config.h file
echo ""
left_align_to_box "${BLUE}Generating configuration file...${RESET}"
sleep 0.3

cat > "$BASE_PATH/$CONFIG_FILE" << EOF
#ifndef CONFIG_H
#define CONFIG_H

// Auto-generated configuration file for Shell-Z
// Generated on: $(date)

// Base installation path
#define BASE_PATH "$BASE_PATH"

// Path macros for different directories
#define SCRIPTS_PATH BASE_PATH "/scripts"
#define SERVER_PATH BASE_PATH "/server"
#define SCHEDULER_PATH BASE_PATH "/scheduler"
#define SHELL_PATH BASE_PATH "/shell"

// Helper function to construct full paths
static inline void construct_path(char *dest, size_t size, const char *base, const char *relative) {
    snprintf(dest, size, "%s%s", base, relative);
}

#endif // CONFIG_H
EOF

if [ $? -eq 0 ]; then
    sleep 0.3
    left_align_to_box "${GREEN}[✓] Configuration file created successfully!${RESET}"
    left_align_to_box "${BLUE}Location: $BASE_PATH/$CONFIG_FILE${RESET}"
    echo ""
    sleep 0.4
    
    left_align_to_box "${BOLD}${GREEN}Path configuration complete!${RESET}"
    sleep 0.3
    left_align_to_box "${YELLOW}You can now run:${RESET}"
    left_align_to_box "${BLUE}  make clean && make build${RESET}"
    left_align_to_box "${BLUE}  ./bin/main${RESET}"
    echo ""
else
    left_align_to_box "${RED}[✗] Failed to create configuration file!${RESET}"
    exit 1
fi
