#!/bin/bash

# Shell-Z First-Time Setup Script
# This script runs automatically on first build

CONFIG_FILE="include/config.h"
CONFIG_TEMPLATE="include/config.h.template"
CONFIGURED_MARKER=".path_configured"

# Always ensure config.h exists before building
# If it doesn't exist, create it from template or run full setup
if [ ! -f "$CONFIG_FILE" ]; then
    if [ -f "$CONFIG_TEMPLATE" ]; then
        # Copy template as a starting point
        cp "$CONFIG_TEMPLATE" "$CONFIG_FILE"
    else
        echo "ERROR: Neither config.h nor config.h.template found!"
        echo "This is required for compilation. Please restore config.h.template."
        exit 1
    fi
fi

# Check if already configured (full interactive setup done)
if [ -f "$CONFIGURED_MARKER" ]; then
    exit 0
fi

RESET='\033[0m'
BOLD='\033[1m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'

# Function to center text
center_text() {
    local text="$1"
    local width=$(tput cols)
    # Remove ANSI codes for length calculation
    local plain_text=$(echo -e "$text" | sed 's/\x1b\[[0-9;]*m//g')
    local text_length=${#plain_text}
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
    echo -e "${BOLD}${CYAN}╔══════════════════════════════════════════════════════╗${RESET}"
    printf "%${padding}s" ""
    printf "${BOLD}${CYAN}║%*s%s%*s║${RESET}\n" $title_padding "" "$title" $title_padding_right ""
    printf "%${padding}s" ""
    echo -e "${BOLD}${CYAN}╚══════════════════════════════════════════════════════╝${RESET}"
}

clear

print_centered_box "Welcome to Shell-Z Setup"
echo ""
sleep 0.5

left_align_to_box "${YELLOW}This appears to be your first time building Shell-Z!${RESET}"
left_align_to_box "${BLUE}We need to configure the installation paths for your system.${RESET}"
echo ""
sleep 0.5

# Run the configuration script
bash scripts/configure_paths.sh

if [ $? -eq 0 ]; then
    # Mark as configured
    touch "$CONFIGURED_MARKER"
    
    sleep 0.5
    echo ""
    left_align_to_box "${GREEN}${BOLD}Setup complete! Continuing with build...${RESET}"
    echo ""
    sleep 1
else
    echo ""
    left_align_to_box "${RED}Setup failed. Please run manually:${RESET}"
    left_align_to_box "${YELLOW}  bash scripts/configure_paths.sh${RESET}"
    echo ""
    exit 1
fi
