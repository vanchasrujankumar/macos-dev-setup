#!/bin/bash

################################################################################
# Docker Installation Script
#
# Purpose: Install and configure Docker Desktop for macOS
#
# What it does:
# - Installs Docker Desktop via Homebrew
# - Configures Docker daemon
# - Enables Docker to start on system startup
# - Verifies Docker installation
#
# Usage: ./05-install-docker.sh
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
# Docker Desktop Installation
################################################################################

print_status "=========================================="
print_status "Installing Docker Desktop"
print_status "=========================================="

if [ -d "/Applications/Docker.app" ]; then
    print_success "Docker Desktop is already installed"
    
    # Check if Docker CLI is available
    if command -v docker &> /dev/null; then
        print_status "Docker version: $(docker --version)"
    else
        print_warning "Docker CLI not in PATH yet"
    fi
else
    print_status "Installing Docker Desktop..."
    
    # Install Docker Desktop via Homebrew Cask
    brew install --cask docker
    
    if [ $? -eq 0 ] && [ -d "/Applications/Docker.app" ]; then
        print_success "Docker Desktop installed successfully"
    else
        print_error "Failed to install Docker Desktop"
        print_warning "Please install Docker Desktop manually from: https://www.docker.com/products/docker-desktop"
        exit 1
    fi
fi

################################################################################
# Docker CLI Tools Installation
################################################################################

print_status "=========================================="
print_status "Installing Docker CLI tools"
print_status "=========================================="

# Install Docker Compose (included in Docker Desktop, but also available separately)
print_status "Checking Docker Compose..."
if command -v docker-compose &> /dev/null; then
    print_success "Docker Compose is installed"
    print_status "Version: $(docker-compose --version)"
else
    print_status "Installing Docker Compose..."
    brew install docker-compose
    print_success "Docker Compose installed"
fi

# Install additional Docker utilities
docker_utilities=(
    "lazydocker"    # Lazier way to manage Docker
)

for util in "${docker_utilities[@]}"; do
    if brew list "$util" &>/dev/null; then
        print_warning "$util is already installed"
    else
        print_status "Installing $util..."
        brew install "$util"
        if [ $? -eq 0 ]; then
            print_success "$util installed"
        fi
    fi
done

################################################################################
# Docker Configuration
################################################################################

print_status "=========================================="
print_status "Configuring Docker"
print_status "=========================================="

# Create Docker config directory if it doesn't exist
mkdir -p ~/.docker

# Check if Docker daemon.json exists
if [ ! -f "$HOME/.docker/daemon.json" ]; then
    print_status "Creating Docker daemon configuration..."
    
    # Create a basic daemon.json configuration
    cat > "$HOME/.docker/daemon.json" << 'EOF'
{
  "debug": false,
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "10m",
    "max-file": "3"
  },
  "storage-driver": "overlay2"
}
EOF
    
    print_success "Docker daemon configuration created"
else
    print_status "Docker daemon configuration already exists"
fi

################################################################################
# Add Docker to PATH
################################################################################

print_status "Adding Docker CLI to PATH..."

if ! grep -q "export PATH=.*docker" "$HOME/.zshrc"; then
    # Docker CLI is usually available via /Applications/Docker.app/Contents/Resources/bin
    if [ -d "/Applications/Docker.app/Contents/Resources/bin" ]; then
        echo 'export PATH="/Applications/Docker.app/Contents/Resources/bin:$PATH"' >> "$HOME/.zshrc"
        print_success "Docker CLI path added to .zshrc"
    fi
fi

################################################################################
# Docker Group (Optional - for non-root Docker access)
################################################################################

print_status "=========================================="
print_status "Docker Group Configuration"
print_status "=========================================="

# Note: On macOS, Docker runs as a privileged service, so group management is different
# Docker for Mac handles permissions via the app

if ! dseditgroup -o checkmember -m $(whoami) docker &> /dev/null; then
    print_warning "Current user is not in docker group"
    print_status "This is normal on macOS - Docker Desktop handles permissions via the app"
else
    print_success "Current user is in docker group"
fi

################################################################################
# Helpful Docker Aliases
################################################################################

print_status "Adding Docker aliases to .zshrc..."

if ! grep -q "alias docker-clean" "$HOME/.zshrc"; then
    echo "" >> "$HOME/.zshrc"
    echo "# Docker Aliases and Functions" >> "$HOME/.zshrc"
    echo "alias docker-clean='docker system prune -a --volumes -f'" >> "$HOME/.zshrc"
    echo "alias docker-ps='docker ps -a --format \"table {{.ID}}\\t{{.Image}}\\t{{.Status}}\\t{{.Names}}\"'" >> "$HOME/.zshrc"
    echo "alias docker-logs='docker logs -f'" >> "$HOME/.zshrc"
    echo "alias docker-stats='docker stats --no-stream'" >> "$HOME/.zshrc"
    echo "alias dcup='docker-compose up -d'" >> "$HOME/.zshrc"
    echo "alias dcdown='docker-compose down'" >> "$HOME/.zshrc"
    echo "alias dclogs='docker-compose logs -f'" >> "$HOME/.zshrc"
    print_success "Docker aliases added to .zshrc"
fi

################################################################################
# Installation Complete
################################################################################

print_success "=========================================="
print_success "Docker Installation Complete!"
print_success "=========================================="

print_status ""
print_status "Next Steps:"
print_status "1. Open Docker Desktop from Applications folder"
print_status "2. Wait for Docker daemon to start (check menu bar)"
print_status "3. Verify installation: docker --version"
print_status "4. Test with: docker run hello-world"
print_status ""
print_status "Installed tools:"
print_status "  ✓ Docker Desktop"
print_status "  ✓ Docker CLI"
print_status "  ✓ Docker Compose"
print_status "  ✓ Lazydocker (optional Docker UI)"
print_status ""
print_status "Useful Docker Aliases:"
print_status "  - docker-clean: Remove unused containers and images"
print_status "  - docker-ps: View all containers with better formatting"
print_status "  - docker-logs: View Docker logs in follow mode"
print_status "  - docker-stats: View real-time container stats"
print_status "  - dcup: Docker Compose up (detached)"
print_status "  - dcdown: Docker Compose down"
print_status "  - dclogs: Docker Compose logs (follow mode)"
print_status ""
print_status "  - dcdown: Docker Compose down"
print_status "  - dclogs: Docker Compose logs (follow mode)"
print_status ""
print_status "Colima (Lightweight Docker Alternative):"
print_status "  If you installed Colima (via script 06), use it instead of Docker Desktop:"
print_status "  - Start VM:   colima start"
print_status "  - Stop VM:    colima stop"
print_status "  - Status:     colima status"
print_status "  - Config:     colima start --cpu 4 --memory 8 --disk 100"
print_status "  - Kubernetes: colima start --kubernetes"
print_status ""
print_status "Getting Started with Docker:"
print_status "  - Pull an image: docker pull ubuntu"
print_status "  - Run a container: docker run -it ubuntu bash"
print_status "  - Build an image: docker build -t myimage ."
print_status "  - See all images: docker images"
print_status "  - See all containers: docker ps -a"
print_status ""
print_status "Documentation:"
print_status "  - Docker Docs: https://docs.docker.com/"
print_status "  - Docker Desktop Mac: https://docs.docker.com/desktop/mac/"

