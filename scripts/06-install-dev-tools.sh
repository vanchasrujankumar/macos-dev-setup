#!/bin/bash

################################################################################
# Additional Development Tools Installation Script
#
# Purpose: Install additional tools and utilities for macOS development
#
# What it does:
# - Installs Node.js and npm
# - Installs Yarn package manager
# - Installs VS Code (optional)
# - Installs Git configuration
# - Installs additional useful development tools
#
# Usage: ./06-install-dev-tools.sh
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
# Node.js and npm Installation
################################################################################

print_status "=========================================="
print_status "Installing Node.js and npm"
print_status "=========================================="

if command -v node &> /dev/null; then
    print_success "Node.js is already installed"
    print_status "Node version: $(node --version)"
    print_status "npm version: $(npm --version)"
else
    print_status "Installing Node.js..."
    brew install node
    
    if [ $? -eq 0 ]; then
        print_success "Node.js installed successfully"
        print_status "Node version: $(node --version)"
    else
        print_error "Failed to install Node.js"
    fi
fi

################################################################################
# Yarn Installation
################################################################################

print_status "=========================================="
print_status "Installing Yarn"
print_status "=========================================="

if command -v yarn &> /dev/null; then
    print_success "Yarn is already installed"
    print_status "Yarn version: $(yarn --version)"
else
    print_status "Installing Yarn..."
    brew install yarn
    
    if [ $? -eq 0 ]; then
        print_success "Yarn installed successfully"
    else
        print_warning "Failed to install Yarn (optional)"
    fi
fi

################################################################################
# Git Configuration
################################################################################

print_status "=========================================="
print_status "Configuring Git"
print_status "=========================================="

# Check if Git is installed
if ! command -v git &> /dev/null; then
    print_status "Installing Git..."
    brew install git
fi

print_success "Git is installed"
print_status "Git version: $(git --version)"

# Git configuration tips
print_status "Git Configuration Tips:"

# Apply .gitconfig from config dir if available
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GITCONFIG_SRC="$SCRIPT_DIR/../config/.gitconfig"
if [ -f "$GITCONFIG_SRC" ]; then
    print_status "Applying Git configuration from config/.gitconfig…"
    cp "$GITCONFIG_SRC" "$HOME/.gitconfig"
    print_success "Git configuration applied (aliases, colors, defaults)"
else
    print_status "  - Configure your name: git config --global user.name \"Your Name\""
    print_status "  - Configure your email: git config --global user.email \"your.email@example.com\""
fi

################################################################################
# VS Code Installation (Optional)
################################################################################

print_status "=========================================="
print_status "Installing VS Code (Optional)"
print_status "=========================================="

if [ -d "/Applications/Visual Studio Code.app" ]; then
    print_success "VS Code is already installed"
else
    print_status "Would you like to install VS Code? (y/n)"
    read -r install_vscode
    
    if [ "$install_vscode" = "y" ] || [ "$install_vscode" = "Y" ]; then
        print_status "Installing VS Code..."
        brew install --cask visual-studio-code
        
        if [ $? -eq 0 ]; then
            print_success "VS Code installed successfully"
            
            # Add VS Code command line tool
            sudo sh -c 'cat > /usr/local/bin/code' << 'EOF'
#!/bin/bash
exec "/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code" "$@"
EOF
            sudo chmod +x /usr/local/bin/code
            print_success "VS Code CLI tool added"
        else
            print_warning "Failed to install VS Code"
        fi
    else
        print_status "Skipping VS Code installation"
    fi
fi

################################################################################
# Useful Development Tools
################################################################################

print_status "=========================================="
print_status "Installing Additional Development Tools"
print_status "=========================================="

# Array of useful development tools
dev_tools=(
    "jq"              # JSON query processor
    "tldr"            # Simplified man pages
    "bat"             # Cat clone with syntax highlighting
    "eza"             # Modern ls replacement (maintained fork of exa)
    "ripgrep"         # Fast grep alternative
    "fzf"             # Fuzzy finder
    "gh"              # GitHub CLI
    "curl"            # Already installed but good to confirm
    "httpie"          # HTTP client
    "awscli"          # AWS Command Line Interface
    "nvm"             # Node.js version manager
    "pnpm"            # Fast Node.js package manager
    "colima"          # Lightweight Docker runtime (replaces Docker Desktop)
    "commitizen"      # Conventional commit messages
    "cmatrix"         # Terminal screensaver (Matrix effect)
    "starship"        # Cross-shell prompt
)

print_status "Installing development tools..."
for tool in "${dev_tools[@]}"; do
    if brew list "$tool" &>/dev/null; then
        print_warning "$tool is already installed"
    else
        print_status "Installing $tool..."
        brew install "$tool"
        if [ $? -eq 0 ]; then
            print_success "$tool installed"
        else
            print_warning "Failed to install $tool (optional)"
        fi
    fi
done

################################################################################
# GitHub CLI Configuration
################################################################################

print_status "=========================================="
print_status "GitHub CLI Configuration"
print_status "=========================================="

if command -v gh &> /dev/null; then
    print_success "GitHub CLI (gh) is installed"
    print_status "Version: $(gh --version)"
    
    print_status ""
    print_status "GitHub CLI Setup:"
    print_status "  - Authenticate: gh auth login"
    print_status "  - Create repo: gh repo create"
    print_status "  - Clone repo: gh repo clone owner/repo"
    print_status "  - Create PR: gh pr create"
    print_status "  - View PR: gh pr view"
else
    print_warning "GitHub CLI not found"
fi

################################################################################
# Useful Aliases and Functions
################################################################################

print_status "=========================================="
print_status "Adding Useful Aliases"
print_status "=========================================="

if ! grep -q "alias ll=" "$HOME/.zshrc"; then
    echo "" >> "$HOME/.zshrc"
    echo "# Useful Aliases" >> "$HOME/.zshrc"
    echo "alias ll='ls -lah'" >> "$HOME/.zshrc"
    echo "alias la='ls -la'" >> "$HOME/.zshrc"
    echo "alias l='ls -lh'" >> "$HOME/.zshrc"
    echo "alias cls='clear'" >> "$HOME/.zshrc"
    echo "alias top='top -o %MEM'" >> "$HOME/.zshrc"
    echo "alias reload='source ~/.zshrc'" >> "$HOME/.zshrc"
    echo "alias ports='lsof -i -n -P | grep TCP'" >> "$HOME/.zshrc"
    print_success "Useful aliases added to .zshrc"
fi

# eza aliases (modern ls replacement)
if command -v eza &>/dev/null && ! grep -q "alias ls=" "$HOME/.zshrc"; then
    echo "" >> "$HOME/.zshrc"
    echo "# eza aliases (modern ls)" >> "$HOME/.zshrc"
    echo "alias ls='eza'" >> "$HOME/.zshrc"
    echo "alias ll='eza -l'" >> "$HOME/.zshrc"
    echo "alias la='eza -a'" >> "$HOME/.zshrc"
    echo "alias lla='eza -la'" >> "$HOME/.zshrc"
    echo "alias tree='eza --tree'" >> "$HOME/.zshrc"
    print_success "eza aliases added to .zshrc"
fi

# Starship prompt
if command -v starship &>/dev/null && ! grep -q "starship" "$HOME/.zshrc"; then
    echo "" >> "$HOME/.zshrc"
    echo "# Starship prompt" >> "$HOME/.zshrc"
    echo 'eval "$(starship init zsh)"' >> "$HOME/.zshrc"
    print_success "Starship prompt initialized in .zshrc"
fi

################################################################################
# npm Global Packages (Optional)
################################################################################

print_status "=========================================="
print_status "NPM Global Packages (Optional)"
print_status "=========================================="

print_status "Recommended npm global packages:"
print_status "  - npm install -g @angular/cli        (Angular CLI)"
print_status "  - npm install -g create-react-app    (React CLI)"
print_status "  - npm install -g express-generator   (Express.js)"
print_status "  - npm install -g typescript          (TypeScript)"
print_status "  - npm install -g eslint              (JavaScript linter)"
print_status "  - npm install -g prettier            (Code formatter)"
print_status "  - npm install -g pm2                 (Process manager)"
print_status "  - npm install -g live-server         (Live server)"

################################################################################
# Postman Installation (Optional)
################################################################################

print_status "=========================================="
print_status "Postman Installation (Optional)"
print_status "=========================================="

print_status "Would you like to install Postman? (y/n)"
read -r install_postman

if [ "$install_postman" = "y" ] || [ "$install_postman" = "Y" ]; then
    if [ -d "/Applications/Postman.app" ]; then
        print_success "Postman is already installed"
    else
        print_status "Installing Postman..."
        brew install --cask postman
        
        if [ $? -eq 0 ]; then
            print_success "Postman installed successfully"
        else
            print_warning "Failed to install Postman"
        fi
    fi
else
    print_status "Skipping Postman installation"
fi

################################################################################
# Installation Complete
################################################################################

print_success "=========================================="
print_success "Additional Development Tools Installed!"
print_success "=========================================="

print_status ""
print_status "Summary of Installed Tools:"
print_status "  ✓ Node.js and npm"
print_status "  ✓ Yarn"
print_status "  ✓ Git"
print_status "  ✓ GitHub CLI (gh)"
print_status "  ✓ Development utilities (jq, tldr, bat, ripgrep, etc.)"

print_status ""
print_status "Next Steps:"
print_status "1. Configure Git:"
print_status "   git config --global user.name \"Your Name\""
print_status "   git config --global user.email \"your.email@example.com\""
print_status "2. Authenticate with GitHub CLI:"
print_status "   gh auth login"
print_status "3. Verify installations:"
print_status "   node --version && npm --version"
print_status "   yarn --version"
print_status "   gh --version"

print_status ""
print_status "Documentation:"
print_status "  - Node.js: https://nodejs.org/docs/"
print_status "  - Yarn: https://yarnpkg.com/docs"
print_status "  - GitHub CLI: https://cli.github.com/manual"
print_status "  - VS Code: https://code.visualstudio.com/docs"

