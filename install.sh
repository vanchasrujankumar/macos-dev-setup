#!/bin/bash

################################################################################
# macOS Development Environment Setup Script
# 
# Purpose: Automate the installation and configuration of a complete macOS
#          development environment including Homebrew, iTerm2, Zsh, and
#          essential programming languages (Python, Java, Go, Docker)
#
# Usage: ./install.sh
#
# Author: Development Setup
# Date: 2026-05-30
################################################################################

# Color codes for terminal output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

################################################################################
# Utility Functions
################################################################################

# Print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

################################################################################
# Main Installation
################################################################################

main() {
    print_status "Starting macOS Development Environment Setup..."
    
    # Check if we're on macOS
    if [[ ! "$OSTYPE" == "darwin"* ]]; then
        print_error "This script is designed for macOS only."
        exit 1
    fi
    
    print_status "macOS version: $(sw_vers -productVersion)"
    
    # Run individual setup scripts
    print_status "=========================================="
    print_status "Step 1: Installing Homebrew"
    print_status "=========================================="
    if [ -f "$SCRIPT_DIR/scripts/01-install-homebrew.sh" ]; then
        bash "$SCRIPT_DIR/scripts/01-install-homebrew.sh"
    else
        print_error "Script not found: 01-install-homebrew.sh"
    fi
    
    print_status "=========================================="
    print_status "Step 2: Installing iTerm2"
    print_status "=========================================="
    if [ -f "$SCRIPT_DIR/scripts/02-install-iTerm2.sh" ]; then
        bash "$SCRIPT_DIR/scripts/02-install-iTerm2.sh"
    else
        print_error "Script not found: 02-install-iTerm2.sh"
    fi
    
    print_status "=========================================="
    print_status "Step 3: Setting up Zsh and Oh My Zsh"
    print_status "=========================================="
    if [ -f "$SCRIPT_DIR/scripts/03-install-zsh.sh" ]; then
        bash "$SCRIPT_DIR/scripts/03-install-zsh.sh"
    else
        print_error "Script not found: 03-install-zsh.sh"
    fi
    
    print_status "=========================================="
    print_status "Step 4: Installing Programming Languages"
    print_status "=========================================="
    if [ -f "$SCRIPT_DIR/scripts/04-install-languages.sh" ]; then
        bash "$SCRIPT_DIR/scripts/04-install-languages.sh"
    else
        print_error "Script not found: 04-install-languages.sh"
    fi
    
    print_status "=========================================="
    print_status "Step 5: Installing Docker"
    print_status "=========================================="
    if [ -f "$SCRIPT_DIR/scripts/05-install-docker.sh" ]; then
        bash "$SCRIPT_DIR/scripts/05-install-docker.sh"
    else
        print_error "Script not found: 05-install-docker.sh"
    fi
    
    print_status "=========================================="
    print_status "Step 6: Installing Additional Dev Tools"
    print_status "=========================================="
    if [ -f "$SCRIPT_DIR/scripts/06-install-dev-tools.sh" ]; then
        bash "$SCRIPT_DIR/scripts/06-install-dev-tools.sh"
    else
        print_error "Script not found: 06-install-dev-tools.sh"
    fi
    
    print_status "=========================================="
    print_status "Step 7: macOS Tweaks (Xcode, defaults, SSH, fonts)"
    print_status "=========================================="
    if [ -f "$SCRIPT_DIR/scripts/07-macos-tweaks.sh" ]; then
        bash "$SCRIPT_DIR/scripts/07-macos-tweaks.sh"
    else
        print_error "Script not found: 07-macos-tweaks.sh"
    fi
    
    print_status "=========================================="
    print_status "Step 8: Optional Stacks (asdf, databases, k8s, tmux)"
    print_status "=========================================="
    if [ -f "$SCRIPT_DIR/scripts/08-optional-stacks.sh" ]; then
        bash "$SCRIPT_DIR/scripts/08-optional-stacks.sh"
    else
        print_error "Script not found: 08-optional-stacks.sh"
    fi
    
    print_success "=========================================="
    print_success "Installation Complete!"
    print_success "=========================================="
    
    print_status "Please run the following commands to complete setup:"
    echo ""
    echo "1. Restart your terminal or run:"
    echo "   source ~/.zshrc"
    echo ""
    echo "2. If using Powerlevel10k, run:"
    echo "   p10k configure"
    echo ""
    echo "3. Verify installations:"
    echo "   brew --version"
    echo "   zsh --version"
    echo "   python3 --version"
    echo "   java -version"
    echo "   go version"
    echo "   docker --version"
    echo ""
    echo "4. Verify macOS tweaks:"
    echo "   ssh-add -l                   # SSH agent"
    echo "   ls ~/Library/Fonts/*Nerd*    # Nerd Fonts"
    echo ""
    echo "5. Verify optional stacks:"
    echo "   asdf current                 # asdf versions"
    echo "   psql --version               # PostgreSQL"
    echo "   redis-cli ping               # Redis"
    echo "   kubectl version --client     # Kubernetes"
    echo "   tmux -V                      # tmux"
    echo ""
}

# Run main function
main

