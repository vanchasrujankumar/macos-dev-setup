#!/bin/bash

################################################################################
# Zsh and Oh My Zsh Installation Script
#
# Purpose: Install and configure Zsh shell with Oh My Zsh framework
#
# What it does:
# - Ensures Zsh is installed (usually pre-installed on modern macOS)
# - Installs Oh My Zsh framework
# - Installs useful Zsh plugins (git, docker, python, etc.)
# - Installs Powerlevel10k theme for an enhanced prompt
# - Sets Zsh as the default shell
#
# Usage: ./03-install-zsh.sh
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
# Zsh Installation
################################################################################

print_status "Checking Zsh installation..."

if command -v zsh &> /dev/null; then
    print_success "Zsh is installed"
    print_status "Version: $(zsh --version)"
else
    print_status "Installing Zsh..."
    brew install zsh
    
    if [ $? -eq 0 ]; then
        print_success "Zsh installed successfully"
    else
        print_error "Failed to install Zsh"
        exit 1
    fi
fi

################################################################################
# Oh My Zsh Installation
################################################################################

print_status "Checking Oh My Zsh installation..."

if [ -d "$HOME/.oh-my-zsh" ]; then
    print_success "Oh My Zsh is already installed"
else
    print_status "Installing Oh My Zsh..."
    
    # Download and install Oh My Zsh (non-interactive)
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    
    if [ $? -eq 0 ]; then
        print_success "Oh My Zsh installed successfully"
    else
        print_error "Failed to install Oh My Zsh"
        exit 1
    fi
fi

################################################################################
# Zsh Plugins Installation
################################################################################

print_status "Installing Zsh plugins..."

# Zsh custom directory
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

# Install zsh-autosuggestions plugin
if [ -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
    print_warning "zsh-autosuggestions already installed"
else
    print_status "Installing zsh-autosuggestions..."
    git clone https://github.com/zsh-users/zsh-autosuggestions $ZSH_CUSTOM/plugins/zsh-autosuggestions
    print_success "zsh-autosuggestions installed"
fi

# Install zsh-syntax-highlighting plugin
if [ -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
    print_warning "zsh-syntax-highlighting already installed"
else
    print_status "Installing zsh-syntax-highlighting..."
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git $ZSH_CUSTOM/plugins/zsh-syntax-highlighting
    print_success "zsh-syntax-highlighting installed"
fi

################################################################################
# Powerlevel10k Theme Installation
################################################################################

print_status "Installing Powerlevel10k theme..."

if [ -d "$ZSH_CUSTOM/themes/powerlevel10k" ]; then
    print_warning "Powerlevel10k already installed"
else
    print_status "Cloning Powerlevel10k repository..."
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git $ZSH_CUSTOM/themes/powerlevel10k
    
    if [ $? -eq 0 ]; then
        print_success "Powerlevel10k installed successfully"
    else
        print_error "Failed to install Powerlevel10k"
    fi
fi

################################################################################
# Update .zshrc Configuration
################################################################################

print_status "Updating Zsh configuration..."

# Backup existing .zshrc if it exists
if [ -f "$HOME/.zshrc" ]; then
    cp "$HOME/.zshrc" "$HOME/.zshrc.backup"
    print_status "Backed up existing .zshrc to .zshrc.backup"
fi

# Update plugins in .zshrc
if grep -q "^plugins=" "$HOME/.zshrc"; then
    # Replace existing plugins line
    sed -i '' 's/^plugins=(.*/plugins=(git docker python node colored-man-pages zsh-autosuggestions zsh-syntax-highlighting)/' "$HOME/.zshrc"
else
    # If plugins line doesn't exist, add it after Oh My Zsh source
    sed -i '' '/source $ZSH\/oh-my-zsh.sh/a\
plugins=(git docker python node colored-man-pages zsh-autosuggestions zsh-syntax-highlighting)
' "$HOME/.zshrc"
fi

# Set Powerlevel10k as default theme
if grep -q "^ZSH_THEME=" "$HOME/.zshrc"; then
    sed -i '' 's/^ZSH_THEME=.*/ZSH_THEME="powerlevel10k\/powerlevel10k"/' "$HOME/.zshrc"
else
    echo 'ZSH_THEME="powerlevel10k/powerlevel10k"' >> "$HOME/.zshrc"
fi

print_success "Zsh configuration updated"

################################################################################
# Set Zsh as Default Shell
################################################################################

print_status "Setting Zsh as default shell..."

# Check if zsh is in /etc/shells
if ! grep -q "$(which zsh)" /etc/shells; then
    print_status "Adding Zsh to /etc/shells..."
    echo "$(which zsh)" | sudo tee -a /etc/shells > /dev/null
fi

# Set Zsh as default shell for current user
if [ "$SHELL" != "$(which zsh)" ]; then
    chsh -s "$(which zsh)"
    print_success "Default shell changed to Zsh"
else
    print_success "Zsh is already the default shell"
fi

################################################################################
# Installation Complete
################################################################################

print_success "Zsh and Oh My Zsh installation complete!"
print_status ""
print_status "Next steps:"
print_status "1. Restart your terminal or run: source ~/.zshrc"
print_status "2. Run: p10k configure (to customize Powerlevel10k prompt)"
print_status "3. You can modify themes/plugins in ~/.zshrc"
print_status ""
print_status "Installed plugins:"
print_status "  - git: Git integration and aliases"
print_status "  - docker: Docker completion"
print_status "  - python: Python utilities"
print_status "  - node: Node.js utilities"
print_status "  - colored-man-pages: Colored help pages"
print_status "  - zsh-autosuggestions: Command suggestions"
print_status "  - zsh-syntax-highlighting: Syntax highlighting"

