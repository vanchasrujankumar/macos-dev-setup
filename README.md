# macOS Development Environment Setup

<p align="center">
  <a href="https://github.com/vanchasrujankumar/macos-dev-setup/actions/workflows/ci.yml">
    <img src="https://img.shields.io/github/actions/workflow/status/vanchasrujankumar/macos-dev-setup/ci.yml?branch=main&label=CI&logo=github&style=flat-square">
  </a>
  <a href="https://github.com/vanchasrujankumar/macos-dev-setup/blob/main/LICENSE">
    <img src="https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square">
  </a>
  <a href="https://github.com/vanchasrujankumar/macos-dev-setup/releases">
    <img src="https://img.shields.io/github/v/release/vanchasrujankumar/macos-dev-setup?style=flat-square&label=version">
  </a>
  <a href="https://github.com/vanchasrujankumar/macos-dev-setup">
    <img src="https://img.shields.io/github/last-commit/vanchasrujankumar/macos-dev-setup?style=flat-square&label=updated">
  </a>
  <a href="https://github.com/vanchasrujankumar/macos-dev-setup">
    <img src="https://img.shields.io/badge/macOS-14+-orange.svg?style=flat-square&logo=apple">
  </a>
  <a href="https://github.com/vanchasrujankumar/macos-dev-setup">
    <img src="https://img.shields.io/github/repo-size/vanchasrujankumar/macos-dev-setup?style=flat-square&label=size">
  </a>
  <a href="https://github.com/vanchasrujankumar/macos-dev-setup">
    <img src="https://img.shields.io/github/stars/vanchasrujankumar/macos-dev-setup?style=flat-square&label=stars">
  </a>
  <a href="https://github.com/vanchasrujankumar/macos-dev-setup/issues">
    <img src="https://img.shields.io/github/issues/vanchasrujankumar/macos-dev-setup?style=flat-square&label=issues">
  </a>
  <a href="https://github.com/vanchasrujankumar/macos-dev-setup/pulls">
    <img src="https://img.shields.io/badge/PRs-welcome-brightgreen.svg?style=flat-square">
  </a>
</p>

A comprehensive automation script to quickly set up a complete macOS development environment with all essential tools and configurations.

<p align="center">
  <b>Status</b>: <a href="https://github.com/vanchasrujankumar/macos-dev-setup/actions/workflows/ci.yml">
    <img src="https://img.shields.io/github/actions/workflow/status/vanchasrujankumar/macos-dev-setup/ci.yml?branch=main&label=CI&logo=github&style=flat-square">
  </a>
  •
  <b>License</b>: MIT
  •
  <b>PRs</b>: Welcome
</p>

## What This Setup Includes

- **iTerm2**: Advanced terminal replacement for macOS
- **Oh My Zsh**: Framework for managing Zsh configuration with powerful plugins
- **Zsh Themes**: Beautiful themes for enhanced terminal experience
- **Homebrew**: Package manager for macOS
- **Programming Languages**: Python, Java, Go
- **Docker**: Containerization platform
- **Development Tools**: Git, Node.js, and other essential utilities
- **System Optimizations**: Common macOS development tweaks

## Prerequisites

- macOS 10.14 or later
- Administrator access on your Mac
- Internet connection

## Quick Start

### Option 1: Run Everything at Once (Recommended)
```bash
git clone https://github.com/YOUR_USERNAME/macos-dev-setup.git
cd macos-dev-setup
chmod +x install.sh
./install.sh
```

### Option 2: Run Individual Components
```bash
chmod +x scripts/*.sh
./scripts/01-install-homebrew.sh
./scripts/02-install-iTerm2.sh
./scripts/03-install-zsh.sh
./scripts/04-install-languages.sh
./scripts/05-install-docker.sh
./scripts/06-install-dev-tools.sh
```

## Installation Guide

### 1. Homebrew Installation
The script will install Homebrew (macOS package manager) if not already installed.
- Installs essential Homebrew packages
- Configures Homebrew for development

### 2. iTerm2 Installation
- Downloads and installs iTerm2 from Homebrew
- iTerm2 provides better customization than default Terminal.app

### 3. Oh My Zsh Setup
- Installs Oh My Zsh framework
- Configures Zsh as default shell
- Installs popular plugins:
  - `git`: Git aliases and functions
  - `docker`: Docker completion and commands
  - `python`: Python utilities
  - `node`: Node.js utilities
  - `colored-man-pages`: Colored manual pages
  - `autosuggest`: Command history suggestions
  - `syntax-highlighting`: Syntax highlighting in Zsh

### 4. Zsh Themes
Installs popular Zsh themes:
- **Powerlevel10k**: Modern prompt with Git status
- **Spaceship**: Minimalist and fast prompt
- Additional themes available in `~/.oh-my-zsh/themes`

Default theme set to: **Powerlevel10k**

Configure theme by editing `~/.zshrc`:
```bash
ZSH_THEME="powerlevel10k/powerlevel10k"
```

### 5. Programming Languages

#### Python
- Installs Python 3 via Homebrew
- Installs pip (Python package manager)
- Installs virtual environment tools

#### Java
- Installs OpenJDK (latest LTS version)
- Sets JAVA_HOME environment variable

#### Go
- Installs Go programming language
- Configures GOPATH and GOROOT

### 6. Docker
- Installs Docker Desktop for Mac
- Configures Docker daemon
- Enables Docker on system startup

### 7. macOS Tweaks (System & Developer Experience)

**Script**: `scripts/07-macos-tweaks.sh`

- **Xcode Command Line Tools** — Required by Homebrew and git
- **macOS System Defaults** — Sensible developer settings:
  - Finder: show hidden files, path bar, column view
  - Dock: auto-hide, no delay, scale effect
  - Trackpad: tap-to-click
  - Keyboard: faster repeat rate, disable auto-correct
  - Screenshots saved to `~/Desktop/Screenshots/`
- **SSH Key Generation** — Ed25519 key created if none exists; prints public key
- **Nerd Font** — JetBrains Mono Nerd Font for iTerm2/VSCode (Powerlevel10k icons)

### 8. Optional Developer Stacks

**Script**: `scripts/08-optional-stacks.sh`

- **asdf** — Universal version manager with plugins for Node.js, Python, Golang
  - Manage multiple language versions side by side
  - Alternative/companion to SDKMAN for Java
- **tmux** — Terminal multiplexer for session management
- **Databases (PostgreSQL 16 + Redis)** — Installed and started as Homebrew services
- **Kubernetes Tooling** — `kubectl` + `kind` (Kubernetes in Docker) + `k9s` (TUI)
  - Create local cluster: `kind create cluster`
- Git (version control)
- Node.js and npm (JavaScript runtime)
- Yarn (JavaScript package manager)
- VS Code (code editor - optional)
- Postman (API testing - optional)

## File Structure

```
macos-dev-setup/
├── README.md                          # This file
├── install.sh                         # Main installation script
├── .github/
│   └── workflows/
│       └── ci.yml                     # GitHub Actions CI (ShellCheck + syntax check)
├── scripts/
│   ├── 01-install-homebrew.sh        # Homebrew setup
│   ├── 02-install-iTerm2.sh          # iTerm2 installation
│   ├── 03-install-zsh.sh             # Zsh and Oh My Zsh setup
│   ├── 04-install-languages.sh       # Python, Java, Go + SDKMAN + UV
│   ├── 05-install-docker.sh          # Docker installation
│   ├── 06-install-dev-tools.sh       # Additional dev tools
│   ├── 07-macos-tweaks.sh            # Xcode CLI, defaults, SSH keys, Nerd Fonts
│   └── 08-optional-stacks.sh         # asdf, databases, k8s, tmux
├── config/
│   ├── .zshrc_template                # Zsh configuration template
│   ├── .gitconfig                      # Git aliases and color config
│   └── powerlevel10k.zsh              # Powerlevel10k config template
└── .gitignore                         # Git ignore rules
```

## Configuration Files

After installation, you can customize:

1. **Zsh Configuration**: `~/.zshrc`
   - Change theme: `ZSH_THEME="theme-name"`
   - Add plugins: Modify `plugins=(...)` array
   - Add aliases and custom functions

2. **Oh My Zsh Plugins**: `~/.oh-my-zsh/plugins/`
   - Enable/disable in ~/.zshrc

3. **Powerlevel10k**: Run `p10k configure` to customize prompt

## Post-Installation

After running the installation scripts:

1. **Restart your terminal** or run `source ~/.zshrc`
2. **If using Powerlevel10k**: Run `p10k configure` for interactive setup
3. **Verify installations**:
   ```bash
   brew --version
   zsh --version
   python3 --version
   java -version
   go version
   docker --version
   ```

4. **Log in to Docker**: `docker login`
5. **Configure Git**:
   ```bash
   git config --global user.name "Your Name"
   git config --global user.email "your.email@example.com"
   ```

## Troubleshooting

### Permission Denied
```bash
chmod +x install.sh
chmod +x scripts/*.sh
```

### Homebrew Installation Issues
If Homebrew installation fails:
```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### Zsh Configuration Issues
To reset Zsh configuration:
```bash
rm ~/.zshrc
exec zsh --login
```

### Docker Issues
- Ensure Docker Desktop is installed and running
- Start Docker: `open /Applications/Docker.app`
- Check Docker status: `docker ps`

### Java Version Issues
To check installed Java:
```bash
/usr/libexec/java_home -V
```

## Customization

### Adding More Packages
Edit the respective script in `scripts/` folder and add packages to the `brew install` command.

### Changing Default Theme
Edit `~/.zshrc` and change:
```bash
ZSH_THEME="powerlevel10k/powerlevel10k"
```

### Adding Custom Aliases
Add to `~/.zshrc`:
```bash
alias ll='ls -lah'
alias dev='cd ~/Developer'
```

## Uninstallation

To uninstall individual tools:
```bash
# Uninstall Homebrew packages
brew uninstall package-name

# Uninstall Homebrew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/uninstall.sh)"

# Switch back to bash
chsh -s /bin/bash
```

## Additional Resources

- [Homebrew Official Site](https://brew.sh)
- [iTerm2 Documentation](https://iterm2.com)
- [Oh My Zsh GitHub](https://github.com/ohmyzsh/ohmyzsh)
- [Powerlevel10k GitHub](https://github.com/romkatv/powerlevel10k)
- [Docker Official Site](https://www.docker.com)

## Contributing

Feel free to fork this repo and add improvements!

## License

MIT License - feel free to use this for personal or professional projects.

## Support

If you encounter issues:
1. Check the Troubleshooting section
2. Review the script that failed
3. Check system logs for more details

---

**Last Updated**: 2026-05-30

Happy coding! 🚀
