#!/bin/bash

################################################################################
# Test Runner — macOS Dev Setup End-to-End Tests
#
# Runs tests in 3 modes:
#   1. docker  — Build Docker image and run cross-platform tests inside container
#   2. syntax  — Run ShellCheck + bash syntax check on all scripts locally
#   3. local   — Run macOS-specific checks on the host (if on macOS)
#
# Usage:
#   ./tests/run-tests.sh              # default: run docker tests
#   ./tests/run-tests.sh docker       # Docker-based cross-platform tests
#   ./tests/run-tests.sh syntax       # Local shell syntax check only
#   ./tests/run-tests.sh local        # macOS host checks only
#   ./tests/run-tests.sh all          # Run all test modes
################################################################################

set -uo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; NC='\033[0m'
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PASS=0
FAIL=0

print_status() { echo -e "${BLUE}[TEST]${NC} $1"; }
print_pass()   { echo -e "  ${GREEN}✓${NC} $1"; ((PASS++)); }
print_fail()   { echo -e "  ${RED}✗${NC} $1"; ((FAIL++)); }
print_warn()   { echo -e "  ${YELLOW}⚠${NC} $1"; }
print_summary() {
    echo ""
    echo "========================================"
    echo -e "${GREEN}Passed: $PASS${NC} | ${RED}Failed: $FAIL${NC} | Total: $((PASS+FAIL))"
    echo "========================================"
    [ "$FAIL" -eq 0 ] || exit 1
}

# ============================================================================
# Mode 1: Docker-based cross-platform tests
# ============================================================================
test_docker() {
    echo ""
    echo "========================================"
    echo "  Docker Test Suite"
    echo "========================================"

    if ! command -v docker &>/dev/null; then
        print_fail "Docker is not installed locally"
        return
    fi

    print_status "Building Docker test image (syntax-check stage)…"
    if docker build -f "$SCRIPT_DIR/Dockerfile" \
        --target syntax-check \
        -t macos-dev-setup-syntax "$PROJECT_DIR" \
        --progress=plain 2>&1 | tail -5; then
        print_pass "Syntax check stage passed"
    else
        print_fail "Syntax check stage failed — see logs above"
        return
    fi

    print_status "Building full Docker test image (tool-test + verify stages)…"
    if docker build -f "$SCRIPT_DIR/Dockerfile" \
        -t macos-dev-setup-test "$PROJECT_DIR" \
        --progress=plain 2>&1 | tail -10; then
        print_pass "Docker test image built and verified"
    else
        print_fail "Docker test failed — see logs above"
        return
    fi

    # Run a quick container sanity check
    print_status "Running container sanity check…"
    if docker run --rm macos-dev-setup-test 2>&1; then
        print_pass "Container runs correctly"
    else
        print_fail "Container exited with error"
    fi

    print_status "Cleaning up test images…"
    docker rmi -f macos-dev-setup-syntax macos-dev-setup-test 2>/dev/null || true
}

# ============================================================================
# Mode 2: Local syntax check (ShellCheck + bash -n)
# ============================================================================
test_syntax() {
    echo ""
    echo "========================================"
    echo "  Local Syntax Checks"
    echo "========================================"

    # Check ShellCheck availability
    if command -v shellcheck &>/dev/null; then
        print_status "ShellCheck found: $(shellcheck --version | head -1)"
    else
        print_warn "ShellCheck not installed — installing via brew…"
        brew install shellcheck 2>/dev/null || true
    fi

    SCRIPTS=("$PROJECT_DIR/install.sh" "$PROJECT_DIR/scripts"/*.sh)

    for f in "${SCRIPTS[@]}"; do
        [ -f "$f" ] || continue
        name="$(basename "$f")"

        # bash -n syntax check
        if bash -n "$f" 2>/dev/null; then
            print_pass "[syntax] $name"
        else
            print_fail "[syntax] $name"
        fi

        # ShellCheck (suppress some common false positives for setup scripts)
        if command -v shellcheck &>/dev/null; then
            if shellcheck -x -e SC1090,SC1091,SC2016,SC2086,SC2155,SC2164,SC2181,SC2129,SC2005,SC2028,SC2034,SC2046,SC2088,SC2207,SC2128 "$f"; then
                print_pass "[lint]    $name"
            else
                print_fail "[lint]    $name"
            fi
        fi
    done

    # Check all scripts are executable
    for f in "${SCRIPTS[@]}"; do
        [ -f "$f" ] || continue
        name="$(basename "$f")"
        if [ -x "$f" ]; then
            print_pass "[exec]    $name"
        else
            print_fail "[exec]    $name (chmod +x missing)"
        fi
    done
}

# ============================================================================
# Mode 3: macOS host-specific checks
# ============================================================================
test_local() {
    echo ""
    echo "========================================"
    echo "  macOS Host Checks"
    echo "========================================"

    if [[ ! "$OSTYPE" == "darwin"* ]]; then
        print_status "Not on macOS — skipping host checks"
        return
    fi

    # Homebrew
    if command -v brew &>/dev/null; then
        print_pass "Homebrew: $(brew --version 2>&1 | head -1 | tr '\n' ' ')"
    else
        print_fail "Homebrew not found"
    fi

    # iTerm2
    if [ -d "/Applications/iTerm.app" ]; then
        print_pass "iTerm2 installed"
    else
        print_fail "iTerm2 not found"
    fi

    # Oh My Zsh
    if [ -d "$HOME/.oh-my-zsh" ]; then
        print_pass "Oh My Zsh installed"
    else
        print_fail "Oh My Zsh not found"
    fi

    # Zsh plugins
    for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
        if [ -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/$plugin" ]; then
            print_pass "Plugin: $plugin"
        else
            print_fail "Plugin missing: $plugin"
        fi
    done

    # Powerlevel10k
    if [ -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k" ]; then
        print_pass "Powerlevel10k theme installed"
    else
        print_fail "Powerlevel10k not found"
    fi

    # SDKMAN
    if [ -d "$HOME/.sdkman" ]; then
        print_pass "SDKMAN installed"
        bash -c 'source "$HOME/.sdkman/bin/sdkman-init.sh" && echo "  SDKMAN version: $(sdk version 2>&1 | head -1)"' || true
    else
        print_fail "SDKMAN not found"
    fi

    # UV
    if command -v uv &>/dev/null; then
        print_pass "UV: $(uv --version)"
    else
        print_fail "UV not found"
    fi

    # asdf
    if command -v asdf &>/dev/null || [ -f "$HOME/.asdf/asdf.sh" ]; then
        print_pass "asdf installed"
    else
        print_fail "asdf not found"
    fi

    # Languages
    for cmd in python3 go java; do
        if command -v "$cmd" &>/dev/null; then
            print_pass "$cmd: $($cmd --version 2>&1 | head -1)"
        else
            print_fail "$cmd not found"
        fi
    done

    # Docker
    if command -v docker &>/dev/null; then
        print_pass "Docker: $(docker --version 2>&1)"
    else
        print_fail "Docker not found"
    fi

    # Dev tools
    for cmd in jq tree gh tmux kubectl kind; do
        if command -v "$cmd" &>/dev/null; then
            print_pass "$cmd: $($cmd --version 2>&1 | head -1)"
        else
            print_fail "$cmd not found"
        fi
    done

    # Nerd Font
    if ls "$HOME/Library/Fonts"/*Nerd* &>/dev/null 2>&1; then
        print_pass "Nerd Font installed"
    else
        print_fail "Nerd Font not found in ~/Library/Fonts"
    fi

    # SSH key
    if [ -f "$HOME/.ssh/id_ed25519.pub" ]; then
        print_pass "SSH key exists: $(cut -d' ' -f3 < "$HOME/.ssh/id_ed25519.pub")"
    else
        print_fail "SSH key not found"
    fi

    # PostgreSQL & Redis services
    for svc in postgresql@16 redis; do
        if brew services list 2>/dev/null | grep -q "$svc.*started"; then
            print_pass "Service running: $svc"
        else
            print_fail "Service not running: $svc"
        fi
    done

    # macOS defaults applied
    if defaults read com.apple.finder AppleShowAllFiles &>/dev/null; then
        print_pass "macOS default: show hidden files"
    fi

    # Xcode CLI
    if xcode-select -p &>/dev/null; then
        print_pass "Xcode CLI tools: $(xcode-select -p)"
    else
        print_fail "Xcode CLI tools not found"
    fi
}

# ============================================================================
# Main
# ============================================================================
case "${1:-docker}" in
    docker)
        test_docker
        print_summary
        ;;
    syntax)
        test_syntax
        print_summary
        ;;
    local)
        test_local
        print_summary
        ;;
    all)
        test_syntax
        test_docker
        test_local
        print_summary
        ;;
    *)
        echo "Usage: $0 {docker|syntax|local|all}"
        exit 1
        ;;
esac
