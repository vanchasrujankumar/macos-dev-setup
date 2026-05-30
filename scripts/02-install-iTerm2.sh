#!/bin/bash

################################################################################
# iTerm2 Installation Script
#
# Purpose: Install and configure iTerm2 terminal emulator
#
# What it does:
# - Installs iTerm2 via Homebrew Cask
# - iTerm2 is a more powerful alternative to the default macOS Terminal
# - Features: split panes, search, autocomplete, inline images, etc.
#
# Usage: ./02-install-iTerm2.sh
################################################################################

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Print functions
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

################################################################################
# iTerm2 Installation
################################################################################

# Ensure Homebrew Cask is available
print_status "Checking Homebrew Cask..."

if ! brew tap | grep -q "homebrew/cask"; then
    print_status "Setting up Homebrew Cask..."
    brew tap homebrew/cask
fi

# Check if iTerm2 is already installed
if [ -d "/Applications/iTerm.app" ]; then
    print_success "iTerm2 is already installed"
    iTerm_version=$(/Applications/iTerm.app/Contents/MacOS/iTerm2 --version 2>/dev/null || echo "Unknown")
    print_status "Version: $iTerm_version"
else
    print_status "Installing iTerm2..."
    
    brew install --cask iterm2
    
    if [ $? -eq 0 ] && [ -d "/Applications/iTerm.app" ]; then
        print_success "iTerm2 installed successfully"
    else
        print_error "Failed to install iTerm2"
        exit 1
    fi
fi

# Create iTerm2 preferences directory if it doesn't exist
print_status "Setting up iTerm2 preferences directory..."
mkdir -p ~/Library/Application\ Support/iTerm2

print_success "iTerm2 installation complete!"
print_status ""
print_status "Next steps:"
print_status "1. Open iTerm2 from Applications"
print_status "2. Go to iTerm2 > Preferences"
print_status "3. Customize your terminal appearance and settings"
print_status "4. Set iTerm2 as default terminal (optional)"

