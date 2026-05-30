#!/bin/bash

################################################################################
# Programming Languages Installation Script
#
# Purpose: Install and configure Python, Java, Go, and version managers
#
# What it does:
# - Installs Python 3 with pip
# - Installs UV (modern Python package manager and virtual environment tool)
# - Installs SDKMAN (SDK Manager for Java and other JDKs)
# - Installs OpenJDK via SDKMAN with version management
# - Installs Go programming language
# - Sets up environment variables for all languages
#
# Usage: ./04-install-languages.sh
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
# Python Installation
################################################################################

print_status "=========================================="
print_status "Installing Python 3"
print_status "=========================================="

if command -v python3 &> /dev/null; then
    print_success "Python 3 is already installed"
    print_status "Version: $(python3 --version)"
else
    print_status "Installing Python 3..."
    brew install python3
    
    if [ $? -eq 0 ]; then
        print_success "Python 3 installed successfully"
    else
        print_error "Failed to install Python 3"
        exit 1
    fi
fi

# Install pip if not present
if command -v pip3 &> /dev/null; then
    print_success "pip3 is installed"
else
    print_status "Installing pip3..."
    python3 -m ensurepip --upgrade
fi

################################################################################
# UV Installation (Modern Python Package Manager)
################################################################################

print_status "=========================================="
print_status "Installing UV (Modern Python Manager)"
print_status "=========================================="

if command -v uv &> /dev/null; then
    print_success "UV is already installed"
    print_status "Version: $(uv --version)"
else
    print_status "Installing UV..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    
    if [ $? -eq 0 ]; then
        print_success "UV installed successfully"
        print_status "Adding UV to PATH..."
        export PATH="$HOME/.local/bin:$PATH"
        
        # Add to shell configuration files
        if ! grep -q "\$HOME/.local/bin" "$HOME/.zshrc"; then
            echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.zshrc"
        fi
    else
        print_warning "Failed to install UV (optional)"
    fi
fi

# UV basic setup and features
print_status "UV Features:"
print_status "  - Fast Python package management"
print_status "  - Create virtual environments: uv venv myenv"
print_status "  - Install packages: uv pip install package-name"
print_status "  - Run scripts: uv run script.py"
print_status "  - Sync dependencies: uv sync"

################################################################################
# SDKMAN Installation
################################################################################

print_status "=========================================="
print_status "Installing SDKMAN (SDK Manager)"
print_status "=========================================="

if [ -d "$HOME/.sdkman" ]; then
    print_success "SDKMAN is already installed"
else
    print_status "Installing SDKMAN..."
    curl -s "https://get.sdkman.io" | bash
    
    # Source SDKMAN to make it available in current session
    source "$HOME/.sdkman/bin/sdkman-init.sh"
    
    if [ $? -eq 0 ]; then
        print_success "SDKMAN installed successfully"
    else
        print_error "Failed to install SDKMAN"
        exit 1
    fi
fi

# Initialize SDKMAN if not already done
if [ -f "$HOME/.sdkman/bin/sdkman-init.sh" ]; then
    source "$HOME/.sdkman/bin/sdkman-init.sh"
fi

################################################################################
# Java Installation via SDKMAN
################################################################################

print_status "=========================================="
print_status "Installing Java via SDKMAN"
print_status "=========================================="

# Source SDKMAN for this session
if [ -f "$HOME/.sdkman/bin/sdkman-init.sh" ]; then
    source "$HOME/.sdkman/bin/sdkman-init.sh"
    
    print_status "Listing available Java versions..."
    # Install latest LTS version of Java (OpenJDK 21 as of 2026)
    sdk install java 21.0.2-open
    
    if [ $? -eq 0 ]; then
        print_success "Java installed via SDKMAN"
        print_status "Current Java version: $(java -version 2>&1)"
    else
        print_warning "Java installation via SDKMAN encountered issues"
    fi
else
    print_warning "SDKMAN not available in current session"
    print_status "Please restart your terminal and try again"
fi

# SDKMAN usage instructions
print_status ""
print_status "SDKMAN Commands for Java Management:"
print_status "  - List available Java versions: sdk list java"
print_status "  - Install specific Java: sdk install java 21.0.2-open"
print_status "  - Switch Java version: sdk use java 21.0.2-open"
print_status "  - Set default Java: sdk default java 21.0.2-open"
print_status "  - Current Java: java -version"

################################################################################
# Go Installation
################################################################################

print_status "=========================================="
print_status "Installing Go"
print_status "=========================================="

if command -v go &> /dev/null; then
    print_success "Go is already installed"
    print_status "Version: $(go version)"
else
    print_status "Installing Go..."
    brew install go
    
    if [ $? -eq 0 ]; then
        print_success "Go installed successfully"
    else
        print_error "Failed to install Go"
        exit 1
    fi
fi

################################################################################
# Environment Variables Setup
################################################################################

print_status "=========================================="
print_status "Setting up environment variables"
print_status "=========================================="

# Add Go environment variables to .zshrc if not present
if ! grep -q "GOPATH" "$HOME/.zshrc"; then
    echo "" >> "$HOME/.zshrc"
    echo "# Go Environment Variables" >> "$HOME/.zshrc"
    echo "export GOPATH=\$HOME/go" >> "$HOME/.zshrc"
    echo "export GOROOT=\$(brew --prefix go)/libexec" >> "$HOME/.zshrc"
    echo "export PATH=\$PATH:\$GOPATH/bin:\$GOROOT/bin" >> "$HOME/.zshrc"
    print_success "Go environment variables added to .zshrc"
fi

# Create GOPATH directory structure
mkdir -p "$HOME/go/src" "$HOME/go/bin" "$HOME/go/pkg"
print_success "Created GOPATH directories: ~/go/{src,bin,pkg}"

################################################################################
# Python Virtual Environment Setup
################################################################################

print_status "=========================================="
print_status "Python Virtual Environment Options"
print_status "=========================================="

print_status "Option 1: Using UV (Recommended)"
print_status "  - Create: uv venv myenv"
print_status "  - Activate: source myenv/bin/activate"
print_status "  - Install: uv pip install package-name"
print_status ""

print_status "Option 2: Using Python venv"
print_status "  - Create: python3 -m venv myenv"
print_status "  - Activate: source myenv/bin/activate"
print_status "  - Install: pip3 install package-name"
print_status ""

# Add helpful aliases to .zshrc
if ! grep -q "alias mkvenv" "$HOME/.zshrc"; then
    echo "" >> "$HOME/.zshrc"
    echo "# Python Virtual Environment Aliases" >> "$HOME/.zshrc"
    echo "alias mkvenv='python3 -m venv'" >> "$HOME/.zshrc"
    echo "alias uv-venv='uv venv'" >> "$HOME/.zshrc"
    echo "alias deactivate-venv='deactivate 2>/dev/null || true'" >> "$HOME/.zshrc"
    print_success "Python virtual environment aliases added to .zshrc"
fi

################################################################################
# Installation Complete
################################################################################

print_success "=========================================="
print_success "Programming Languages Installation Complete!"
print_success "=========================================="

print_status ""
print_status "Installed Languages:"
print_status "  ✓ Python 3: $(python3 --version)"
print_status "  ✓ UV: Modern Python manager"
print_status "  ✓ SDKMAN: SDK Manager for Java"
print_status "  ✓ Java (via SDKMAN)"
print_status "  ✓ Go: $(go version | awk '{print $3}')"

print_status ""
print_status "Next Steps:"
print_status "1. Restart your terminal: exec zsh"
print_status "2. For SDKMAN: source ~/.sdkman/bin/sdkman-init.sh"
print_status "3. Create Python venv: uv venv myproject"
print_status "4. Switch Java versions: sdk use java 21.0.2-open"
print_status ""
print_status "Documentation:"
print_status "  - UV: https://docs.astral.sh/uv/"
print_status "  - SDKMAN: https://sdkman.io/"
print_status "  - Go: https://golang.org/doc/"

