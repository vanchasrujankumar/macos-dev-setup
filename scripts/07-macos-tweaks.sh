#!/bin/bash

################################################################################
# macOS System Tweaks & Developer Setup
#
# Purpose: Apply sensible macOS defaults, install Xcode CLI tools,
#          generate SSH keys, and install Nerd Fonts for a polished dev setup.
#
# What it does:
#   - Installs Xcode Command Line Tools (required by brew/git)
#   - Applies macOS system defaults (finder, dock, trackpad, keyboard)
#   - Generates ed25519 SSH key (if none exists)
#   - Installs JetBrains Mono Nerd Font for iTerm2/VSCode
#
# Usage: ./07-macos-tweaks.sh
################################################################################

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; NC='\033[0m'
print_status() { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
print_error() { echo -e "${RED}[ERROR]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }

# ============================================================================
# 1. Xcode Command Line Tools
# ============================================================================
print_status "=========================================="
print_status "1. Xcode Command Line Tools"
print_status "=========================================="

if xcode-select -p &>/dev/null; then
    print_success "Xcode CLI tools already installed at $(xcode-select -p)"
else
    print_status "Installing Xcode Command Line Tools..."
    xcode-select --install

    echo "  ⏳ Waiting for installation to complete..."
    until xcode-select -p &>/dev/null; do
        sleep 5
    done
    print_success "Xcode CLI tools installed"
fi

# ============================================================================
# 2. macOS System Defaults (sensible developer settings)
# ============================================================================
print_status "=========================================="
print_status "2. macOS System Defaults"
print_status "=========================================="

print_status "Applying macOS defaults (may require sudo)…"

# --- Finder ---
defaults write com.apple.finder AppleShowAllFiles -bool true          # Show hidden files
defaults write com.apple.finder ShowPathbar -bool true                # Show path bar
defaults write com.apple.finder ShowStatusBar -bool true              # Show status bar
defaults write com.apple.finder FXPreferredViewStyle -string "clmv"   # Default to column view
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
defaults write NSGlobalDomain AppleShowAllExtensions -bool true       # Show all extensions
defaults write com.apple.finder _FXSortFoldersFirst -bool true        # Keep folders on top
defaults write com.apple.finder WarnOnEmptyTrash -bool false          # No trash warning

killall Finder 2>/dev/null

# --- Dock ---
defaults write com.apple.dock autohide -bool true                     # Auto-hide Dock
defaults write com.apple.dock autohide-delay -float 0                 # No delay
defaults write com.apple.dock autohide-time-modifier -float 0.5
defaults write com.apple.dock show-recents -bool false                # Hide recent apps
defaults write com.apple.dock mineffect -string "scale"               # Scale effect
defaults write com.apple.dock minimize-to-application -bool true      # Minimize into app icon

killall Dock 2>/dev/null

# --- Trackpad ---
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true  # Tap to click
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true

# --- Keyboard ---
defaults write NSGlobalDomain KeyRepeat -int 2                        # Fast key repeat
defaults write NSGlobalDomain InitialKeyRepeat -int 15                # Short initial delay
defaults write NSGlobalDomain AppleKeyboardUIMode -int 3              # Full keyboard nav
defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false

# --- Screenshots ---
mkdir -p "$HOME/Desktop/Screenshots"
defaults write com.apple.screencapture location -string "$HOME/Desktop/Screenshots"

# --- Misc ---
defaults write com.apple.print.PrintingPrefs "Quit When Finished" -bool true
defaults write com.apple.SoftwareUpdate ScheduleFrequency -int 1

print_success "macOS defaults applied (some changes require logout/restart)"

# ============================================================================
# 3. SSH Key Generation
# ============================================================================
print_status "=========================================="
print_status "3. SSH Key Generation"
print_status "=========================================="

SSH_KEY="$HOME/.ssh/id_ed25519"
if [ -f "$SSH_KEY" ]; then
    print_success "SSH key already exists at $SSH_KEY"
else
    print_status "Generating ed25519 SSH key…"
    mkdir -p "$HOME/.ssh"
    ssh-keygen -t ed25519 -C "dev-setup-$(hostname)" -f "$SSH_KEY" -N ""
    eval "$(ssh-agent -s)" &>/dev/null
    print_success "SSH key generated"
fi

# Print public key
echo ""
echo "──────────────────────────────────────────────"
echo "  📋 Your public SSH key (add to GitHub/GitLab):"
echo "──────────────────────────────────────────────"
cat "$SSH_KEY.pub"
echo "──────────────────────────────────────────────"

# ============================================================================
# 4. Nerd Font (JetBrains Mono)
# ============================================================================
print_status "=========================================="
print_status "4. JetBrains Mono Nerd Font"
print_status "=========================================="

FONT_NAME="JetBrainsMonoNerdFont"
FONT_DIR="$HOME/Library/Fonts"
if ls "$FONT_DIR"/*JetBrains*Mono* &>/dev/null 2>&1; then
    print_success "JetBrains Mono Nerd Font already installed"
else
    print_status "Downloading JetBrains Mono Nerd Font…"
    TEMP_DIR=$(mktemp -d)
    curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip" -o "$TEMP_DIR/JetBrainsMono.zip"
    unzip -qo "$TEMP_DIR/JetBrainsMono.zip" -d "$TEMP_DIR/JetBrainsMono" "*.ttf"

    mkdir -p "$FONT_DIR"
    cp "$TEMP_DIR/JetBrainsMono"/*.ttf "$FONT_DIR/" 2>/dev/null
    rm -rf "$TEMP_DIR"

    print_success "JetBrains Mono Nerd Font installed"
    print_status "  Set it as font in: iTerm2 Preferences → Profiles → Text → Font"
fi

# ============================================================================
print_success "=========================================="
print_success "macOS Tweaks Complete!"
print_success "=========================================="
echo ""
echo "  ✓ Xcode Command Line Tools"
echo "  ✓ macOS defaults (Finder, Dock, Trackpad, Keyboard)"
echo "  ✓ SSH key generated"
echo "  ✓ Nerd Font installed"
echo ""
echo "  ℹ️  Some defaults require logout/restart to take effect."
echo "  ℹ️  Add your SSH key to GitHub: https://github.com/settings/keys"
