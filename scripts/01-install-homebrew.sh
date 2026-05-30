#!/bin/bash

################################################################################
# Homebrew Installation Script
#
# Purpose: Install Homebrew package manager and essential packages
# 
# What it does:
# - Checks if Homebrew is already installed
# - Downloads and installs Homebrew if not present
# - Updates Homebrew
# - Installs essential packages for development
#
# Usage: ./01-install-homebrew.sh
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
# Homebrew Installation
################################################################################

# Check if Homebrew is installed
if command -v brew &> /dev/null; then
    print_success "Homebrew is already installed"
    print_status "Current version: $(brew --version)"
else
    print_status "Installing Homebrew..."
    
    # Install Homebrew
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    
    if [ $? -eq 0 ]; then
        print_success "Homebrew installed successfully"
    else
        print_error "Homebrew installation failed"
        exit 1
    fi
fi

# Update Homebrew
print_status "Updating Homebrew..."
brew update

if [ $? -eq 0 ]; then
    print_success "Homebrew updated successfully"
else
    print_warning "Homebrew update encountered some issues"
fi

# Install essential packages
print_status "Installing essential Homebrew packages..."

# Array of essential packages
essential_packages=(
    "curl"           # Data transfer tool
    "wget"           # Web downloader
    "git"            # Version control
    "cmake"          # Build system
    "make"           # Build automation
    "unzip"          # Archive extraction
    "tree"           # Directory tree viewer
    "htop"           # System monitor
    "neofetch"       # System information display
)

# Install each package
for package in "${essential_packages[@]}"; do
    if brew list "$package" &>/dev/null; then
        print_warning "$package is already installed"
    else
        print_status "Installing $package..."
        brew install "$package"
        if [ $? -eq 0 ]; then
            print_success "$package installed"
        else
            print_error "Failed to install $package"
        fi
    fi
done

# Cleanup Homebrew
print_status "Running Homebrew cleanup..."
brew cleanup

print_success "Homebrew installation complete!"

