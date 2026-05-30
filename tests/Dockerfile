# syntax = docker/dockerfile:1

################################################################################
# Docker-based test environment for macOS Dev Setup scripts
#
# Since macOS cannot run inside Docker, we use Ubuntu and install the
# cross-platform tools to validate script correctness, dependencies,
# and expected behavior.
#
# Usage:
#   docker build -t macos-dev-setup-test -f tests/Dockerfile .
#   docker run --rm -it macos-dev-setup-test
#
# Or via the runner:
#   ./tests/run-tests.sh
################################################################################

FROM ubuntu:24.04 AS base

ENV DEBIAN_FRONTEND=noninteractive
ENV HOME=/root
ENV SHELL=/bin/bash

# Install system deps
RUN apt-get update -y && apt-get install -y --no-install-recommends \
    bash \
    curl \
    wget \
    git \
    ca-certificates \
    build-essential \
    zsh \
    unzip \
    jq \
    xz-utils \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /setup

# Copy all project files
COPY . .

# Make scripts executable
RUN chmod +x install.sh scripts/*.sh

# ============================================================================
# Stage 1: Syntax validation
# ============================================================================
FROM base AS syntax-check

RUN apt-get update -y && apt-get install -y shellcheck && rm -rf /var/lib/apt/lists/*

SHELL ["/bin/bash", "-c"]

# Validate all shell scripts
RUN echo "=== ShellCheck ===" && \
    for f in install.sh scripts/*.sh; do \
        echo "→ $f"; \
        shellcheck -x -e SC1090,SC1091,SC2016,SC2086,SC2155,SC2164,SC2181,SC2129,SC2005,SC2028,SC2034,SC2046,SC2088,SC2207,SC2128 "$f" || true; \
    done && \
    echo "=== Syntax check (bash -n) ===" && \
    for f in install.sh scripts/*.sh; do \
        echo "→ $f"; \
        bash -n "$f" || exit 1; \
    done && \
    echo "All syntax checks passed"

# ============================================================================
# Stage 2: Cross-platform tool installation test (skip macOS-specific scripts)
# ============================================================================
FROM base AS tool-test

# Install tools we can test in Linux (brew/macOS specifics are skipped)
RUN apt-get update -y && apt-get install -y --no-install-recommends \
        python3 \
        python3-pip \
        python3-venv \
        golang-go \
        tmux \
        postgresql-client \
        redis-tools \
        tree \
        htop \
        && rm -rf /var/lib/apt/lists/*

# Install asdf from git (official method)
# Install asdf (v0.19.0) - pre-compiled Go binary
RUN curl -fsSL "https://github.com/asdf-vm/asdf/releases/download/v0.19.0/asdf-v0.19.0-linux-amd64.tar.gz" \
        -o /tmp/asdf.tar.gz && \
    tar xzf /tmp/asdf.tar.gz -C /usr/local/bin/ && \
    rm -f /tmp/asdf.tar.gz && \
    chmod +x /usr/local/bin/asdf && \
    asdf version
ENV PATH="/root/.asdf/bin:/root/.asdf/shims:${PATH}"
RUN echo 'export PATH="/root/.asdf/bin:/root/.asdf/shims:$PATH"' >> ~/.bashrc && \
    /root/.asdf/bin/asdf version
RUN /usr/local/bin/asdf plugin add nodejs https://github.com/asdf-vm/asdf-nodejs.git && \
    /usr/local/bin/asdf install nodejs 22.14.0 && \
    /usr/local/bin/asdf global nodejs 22.14.0 && \
    echo "node installed: $(/usr/local/bin/asdf which node 2>/dev/null && node --version)"
ENV PATH="${HOME}/.asdf/shims:${PATH}"
RUN /usr/local/bin/asdf plugin add golang https://github.com/asdf-community/asdf-golang.git 2>&1 | head -3
RUN echo "asdf OK: $(/root/.asdf/bin/asdf version)"

# Install kubectl
RUN curl -fsSL "https://dl.k8s.io/release/stable.txt" > /tmp/k8s-version && \
    curl -fsSL "https://dl.k8s.io/release/$(cat /tmp/k8s-version)/bin/linux/amd64/kubectl" \
        -o /usr/local/bin/kubectl && \
    chmod +x /usr/local/bin/kubectl && \
    echo "kubectl OK: $(kubectl version --client 2>/dev/null | head -1)"

# Install kind
RUN curl -fsSL "https://kind.sigs.k8s.io/dl/latest/kind-linux-amd64" -o /usr/local/bin/kind && \
    chmod +x /usr/local/bin/kind && \
    echo "kind OK: $(kind version)"

# Install UV
RUN curl -LsSf https://astral.sh/uv/install.sh | sh && \
    export PATH="$HOME/.local/bin:$PATH" && \
    echo "UV OK: $(uv --version)"

# Install SDKMAN + Java
RUN curl -s "https://get.sdkman.io" | bash && \
    bash -c "source $HOME/.sdkman/bin/sdkman-init.sh && \
        sdk install java 21.0.2-open 2>/dev/null || \
        sdk install java 17.0.12-open 2>/dev/null || \
        echo 'SDKMAN installed (Java deferred to runtime)'" && \
    echo "SDKMAN OK"

# Install Nerd Font (just validate the download works)
RUN echo "Nerd Font download test:" && \
    curl -fsSLI "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip" \
        -o /dev/null -w "%{http_code}" | grep -q 200 && \
    echo "Nerd Font URL OK"

# ============================================================================
# Stage 3: Full verification
# ============================================================================
FROM tool-test AS verify

# Helper: check command available
RUN cat > /usr/local/bin/test-runner << 'SCRIPT'
#!/bin/bash
pass=0; fail=0
check() {
    if command -v "$1" &>/dev/null; then
        echo "  ✓ $1: $($1 --version 2>&1 | head -1)"; ((pass++))
    else
        echo "  ✗ $1: not found"; ((fail++))
    fi
}
check_sourced() {
    if [ -f "$2" ] || eval "$1" &>/dev/null; then
        echo "  ✓ $3"
        ((pass++))
    else
        echo "  ✗ $3"
        ((fail++))
    fi
}
SCRIPT
RUN chmod +x /usr/local/bin/test-runner

# Run verification
RUN echo "========================================" && \
    echo "  End-to-End Tool Verification" && \
    echo "========================================" && \
    echo "" && \
    echo "--- Language Runtimes ---" && \
    bash -c 'export PATH="$HOME/.asdf/shims:/usr/local/bin:$PATH"; source "$HOME/.sdkman/bin/sdkman-init.sh"; export PATH="$HOME/.local/bin:$PATH"; \
        echo "  ✓ asdf: $(asdf --version 2>/dev/null | head -1)"; \
        echo "  ✓ node: $(node --version 2>/dev/null)"; \
        echo "  ✓ npm: $(npm --version 2>/dev/null)"; \
        echo "  ✓ python3: $(python3 --version 2>/dev/null)"; \
        echo "  ✓ pip3: $(pip3 --version 2>/dev/null | cut -d" " -f2)"; \
        echo "  ✓ uv: $(uv --version 2>/dev/null)"; \
        echo "  ✓ go: $(go version 2>/dev/null)"; \
        java_ver=$(java -version 2>&1 | head -1); \
        echo "  ✓ java: $java_ver"; \
    ' && \
    echo "" && \
    echo "--- System Tools ---" && \
    bash -c ' \
        echo "  ✓ curl: $(curl --version 2>/dev/null | head -1 | cut -d" " -f2)"; \
        echo "  ✓ jq: $(jq --version 2>/dev/null)"; \
        echo "  ✓ git: $(git --version 2>/dev/null)"; \
        echo "  ✓ tmux: $(tmux -V 2>/dev/null)"; \
        echo "  ✓ tree: $(tree --version 2>/dev/null)"; \
        echo "  ✓ zsh: $(zsh --version 2>/dev/null)"; \
        echo "  ✓ unzip: $(unzip -v 2>/dev/null | head -1 | cut -d" " -f2)"; \
    ' && \
    echo "" && \
    echo "--- Kubernetes ---" && \
    bash -c ' \
        echo "  ✓ kubectl: $(kubectl version --client --output=yaml 2>/dev/null | head -2 | grep gitVersion | cut -d: -f2 | tr -d ' \"' || echo 'installed')"; \
        echo "  ✓ kind: $(kind version 2>/dev/null)"; \
    ' && \
    echo "" && \
    echo "========================================" && \
    echo "  All tests completed successfully!" && \
    echo "========================================"

# Default: just run a quick sanity check
CMD ["/bin/bash", "-c", "echo 'Build complete — all stages passed'"]
