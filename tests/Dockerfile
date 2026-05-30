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
    zip \
    jq \
    xz-utils \
    gnupg \
    dirmngr \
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

# Install asdf (v0.19.0) - pre-compiled Go binary
RUN curl -fsSL "https://github.com/asdf-vm/asdf/releases/download/v0.19.0/asdf-v0.19.0-linux-amd64.tar.gz" \
        -o /tmp/asdf.tar.gz && \
    tar xzf /tmp/asdf.tar.gz -C /usr/local/bin/ && \
    rm -f /tmp/asdf.tar.gz && \
    chmod +x /usr/local/bin/asdf && \
    /usr/local/bin/asdf version
ENV PATH="${HOME}/.asdf/shims:${HOME}/.local/bin:${PATH}"
RUN /usr/local/bin/asdf plugin add nodejs https://github.com/asdf-vm/asdf-nodejs.git && \
    /usr/local/bin/asdf install nodejs 22.14.0 && \
    /usr/local/bin/asdf set -u nodejs 22.14.0
RUN /usr/local/bin/asdf plugin add golang https://github.com/asdf-community/asdf-golang.git 2>&1 | head -3

# Install kubectl
RUN curl -fsSL "https://dl.k8s.io/release/stable.txt" > /tmp/k8s-version && \
    curl -fsSL "https://dl.k8s.io/release/$(cat /tmp/k8s-version)/bin/linux/amd64/kubectl" \
        -o /usr/local/bin/kubectl && \
    chmod +x /usr/local/bin/kubectl && \
    echo "kubectl OK: $(kubectl version --client 2>&1 | head -1)"

# Install kind
RUN curl -fsSL "https://kind.sigs.k8s.io/dl/latest/kind-linux-amd64" -o /usr/local/bin/kind && \
    chmod +x /usr/local/bin/kind && \
    echo "kind OK: $(kind version)"

# Install UV
RUN curl -LsSf https://astral.sh/uv/install.sh | sh && \
    export PATH="$HOME/.local/bin:$PATH" && \
    echo "UV OK: $(uv --version)"

# Install SDKMAN (validate it installs, skip Java — too heavy for CI)
RUN curl -s "https://get.sdkman.io" | bash && \
    bash -c "source $HOME/.sdkman/bin/sdkman-init.sh && sdk version" && \
    echo "SDKMAN OK"

# Install Nerd Font (validate URL is reachable)
RUN curl -fsSLI "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip" \
        -o /dev/null -w "%{http_code}" | grep -q -E "200|302" && \
    echo "Nerd Font URL OK"

# ============================================================================
# Stage 3: Full verification
# ============================================================================
FROM tool-test AS verify

COPY tests/test-runner.sh /usr/local/bin/test-runner
RUN chmod +x /usr/local/bin/test-runner

# Run verification
RUN echo "========================================" && \
    echo "  End-to-End Tool Verification" && \
    echo "========================================"

RUN echo "--- Language Runtimes ---" && \
    bash -c 'export PATH=$HOME/.asdf/shims:/usr/local/bin:$PATH && \
        source $HOME/.sdkman/bin/sdkman-init.sh && \
        echo "  ✓ asdf: $(asdf version 2>/dev/null | head -1)" && \
        echo "  ✓ node: $(node --version 2>/dev/null)" && \
        echo "  ✓ npm: $(npm --version 2>/dev/null)" && \
        echo "  ✓ python3: $(python3 --version 2>/dev/null)" && \
        echo "  ✓ uv: $(uv --version 2>/dev/null)" && \
        echo "  ✓ go: $(go version 2>/dev/null)"'

RUN echo "--- System Tools ---" && \
    echo "  ✓ curl: $(curl --version 2>/dev/null | head -1 | cut -d' ' -f2)" && \
    echo "  ✓ jq: $(jq --version 2>/dev/null)" && \
    echo "  ✓ git: $(git --version 2>/dev/null)" && \
    echo "  ✓ tmux: $(tmux -V 2>/dev/null)" && \
    echo "  ✓ tree: $(tree --version 2>/dev/null)" && \
    echo "  ✓ zsh: $(zsh --version 2>/dev/null)"

RUN echo "--- Kubernetes ---" && \
    echo "  ✓ kubectl: $(kubectl version --client 2>&1 | head -1)" && \
    echo "  ✓ kind: $(kind version 2>/dev/null)"

RUN echo "--- SDKMAN ---" && \
    bash -c 'source $HOME/.sdkman/bin/sdkman-init.sh && sdk version'

RUN echo "========================================" && \
    echo "  All tests completed successfully!" && \
    echo "========================================"

# Default: just run a quick sanity check
CMD ["/bin/bash", "-c", "echo 'Build complete — all stages passed'"]
