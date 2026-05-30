#!/bin/bash

################################################################################
# Optional Developer Stacks
#
# Purpose: Install asdf (version manager), databases (PostgreSQL, Redis),
#          Kubernetes tooling (kubectl, kind), and tmux.
#
# What it does:
#   - Installs asdf with plugins: nodejs, python, java, golang
#   - Installs PostgreSQL and Redis via Homebrew services
#   - Installs kubectl + kind for local Kubernetes
#   - Installs tmux terminal multiplexer
#
# Usage: ./08-optional-stacks.sh
################################################################################

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; NC='\033[0m'
print_status() { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
print_error() { echo -e "${RED}[ERROR]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }

# ============================================================================
# 1. asdf — Universal Version Manager
# ============================================================================
print_status "=========================================="
print_status "1. asdf — Universal Version Manager"
print_status "=========================================="

if command -v asdf &>/dev/null; then
    print_success "asdf already installed"
else
    print_status "Installing asdf via Homebrew…"
    brew install asdf

    # Add asdf to shell
    {
        echo ""
        echo "# asdf version manager"
        echo 'export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"'
        echo '. "$(brew --prefix asdf)/libexec/asdf.sh"'
    } >> "$HOME/.zshrc"

    # Source for current session
    export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"
    . "$(brew --prefix asdf)/libexec/asdf.sh"

    print_success "asdf installed — source ~/.zshrc or restart terminal"
fi

# Install common plugins
print_status "Adding asdf plugins…"
declare -A asdf_plugins=(
    [nodejs]="https://github.com/asdf-vm/asdf-nodejs.git"
    [python]="https://github.com/danhper/asdf-python.git"
    [golang]="https://github.com/asdf-community/asdf-golang.git"
)

for plugin in "${!asdf_plugins[@]}"; do
    if asdf plugin list | grep -q "$plugin"; then
        print_warning "asdf plugin $plugin already added"
    else
        asdf plugin add "$plugin" "${asdf_plugins[$plugin]}"
        print_success "asdf plugin $plugin added"
    fi
done

echo ""
echo "  📦 asdf usage examples:"
echo "     asdf list-all nodejs         # list available versions"
echo "     asdf install nodejs latest   # install latest Node.js"
echo "     asdf global nodejs latest    # set global default"
echo "     asdf current                 # show active versions"

# ============================================================================
# 2. tmux
# ============================================================================
print_status "=========================================="
print_status "2. tmux — Terminal Multiplexer"
print_status "=========================================="

if command -v tmux &>/dev/null; then
    print_success "tmux already installed: $(tmux -V)"
else
    brew install tmux
    print_success "tmux installed: $(tmux -V)"
    echo "  ℹ️  Create a session: tmux new -s myproject"
    echo "     Detach: Ctrl+b d    | Reattach: tmux attach -t myproject"
fi

# ============================================================================
# 3. Databases (PostgreSQL, Redis)
# ============================================================================
print_status "=========================================="
print_status "3. Databases (PostgreSQL, Redis)"
print_status "=========================================="

# --- PostgreSQL ---
if command -v psql &>/dev/null; then
    print_success "PostgreSQL already installed: $(psql --version)"
else
    print_status "Installing PostgreSQL…"
    brew install postgresql@16
    print_success "PostgreSQL installed"

    print_status "Starting PostgreSQL service…"
    brew services start postgresql@16 2>/dev/null
    print_success "PostgreSQL service started"

    echo "  ℹ️  Stop:    brew services stop postgresql@16"
    echo "     Restart: brew services restart postgresql@16"
    echo "     Connect: psql postgres"
fi

# --- Redis ---
if command -v redis-server &>/dev/null; then
    print_success "Redis already installed: $(redis-server --version 2>&1 | head -1)"
else
    print_status "Installing Redis…"
    brew install redis
    print_success "Redis installed"

    print_status "Starting Redis service…"
    brew services start redis 2>/dev/null
    print_success "Redis service started"

    echo "  ℹ️  Stop:    brew services stop redis"
    echo "     Ping:    redis-cli ping"
fi

# ============================================================================
# 4. Kubernetes Tooling (kubectl, kind)
# ============================================================================
print_status "=========================================="
print_status "4. Kubernetes Tooling (kubectl, kind)"
print_status "=========================================="

# --- kubectl ---
if command -v kubectl &>/dev/null; then
    print_success "kubectl already installed: $(kubectl version --client 2>/dev/null | head -1)"
else
    brew install kubectl
    print_success "kubectl installed"
fi

# --- kind (Kubernetes in Docker) ---
if command -v kind &>/dev/null; then
    print_success "kind already installed: $(kind version)"
else
    brew install kind
    print_success "kind installed"

    echo "  ℹ️  Create cluster: kind create cluster"
    echo "     Delete cluster: kind delete cluster"
    echo "     List clusters:  kind get clusters"
fi

# --- k9s (optional TUI for k8s) ---
print_status "Installing k9s (Kubernetes TUI)…"
if brew list k9s &>/dev/null; then
    print_warning "k9s already installed"
else
    brew install k9s
    print_success "k9s installed — run: k9s"
fi

# ============================================================================
print_success "=========================================="
print_success "Optional Stacks Complete!"
print_success "=========================================="
echo ""
echo "  ✓ asdf (nodejs, python, golang plugins)"
echo "  ✓ tmux"
echo "  ✓ PostgreSQL + Redis (services started)"
echo "  ✓ kubectl + kind + k9s"
echo ""
echo "  ℹ️  Run 'source ~/.zshrc' to activate asdf shims"
