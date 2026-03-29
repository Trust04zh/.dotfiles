#!/bin/bash
# Dotfiles Bootstrap Script
# Standalone deployment without Ansible or Salt
# Deploys dotfiles for current user on current machine

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Script directory (where .dotfiles are located)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="${SCRIPT_DIR}"

# XDG Base Directory variables
XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

# Required packages
REQUIRED_PACKAGES=("git" "tmux" "zsh")

# ============================================================================
# Helper Functions
# ============================================================================

print_header() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo ""
}

print_success() {
    echo -e "${GREEN}[OK]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

# Check if command exists
command_exists() {
    command -v "$1" &> /dev/null
}

# Check if user has sudo privileges
has_sudo() {
    sudo -n true 2>/dev/null
}

require_sudo() {
    if ! has_sudo; then
        print_error "This bootstrap script requires passwordless sudo privileges."
        print_error "Please configure sudo access before running it."
        exit 1
    fi
}

# Detect OS family
detect_os() {
    if [ -f /etc/os-release ]; then
        local os_id os_like
        os_id=""
        os_like=""

        # shellcheck disable=SC1091
        . /etc/os-release

        os_id="${ID:-}"
        os_like="${ID_LIKE:-}"

        case " ${os_id} ${os_like} " in
            *" debian "*|*" ubuntu "*)
                echo "debian"
                ;;
            *" arch "*|*" manjaro "*)
                echo "arch"
                ;;
            *" alpine "*)
                echo "alpine"
                ;;
            *)
                echo "${os_id:-unknown}"
                ;;
        esac
    elif [ -f /etc/debian_version ]; then
        echo "debian"
    elif [ -f /etc/arch-release ]; then
        echo "arch"
    elif [ -f /etc/alpine-release ]; then
        echo "alpine"
    else
        echo "unknown"
    fi
}

# ============================================================================
# Package Installation
# ============================================================================

update_system() {
    local os_type=$(detect_os)

    print_header "Updating System"

    case "$os_type" in
        debian)
            print_info "Detected Debian/Ubuntu"
            sudo apt update
            ;;
        arch)
            print_info "Detected Arch Linux"
            sudo pacman -Syu --noconfirm
            ;;
        alpine)
            print_info "Detected Alpine Linux"
            print_info "Skipping system update on Alpine"
            ;;
        *)
            print_error "Unknown OS. Please update the system manually."
            return 1
            ;;
    esac

    print_success "System update completed"
}

check_packages() {
    print_header "Checking Required Packages"

    local missing_packages=()

    for pkg in "${REQUIRED_PACKAGES[@]}"; do
        if command_exists "$pkg"; then
            print_success "$pkg is installed"
        else
            print_warning "$pkg is NOT installed"
            missing_packages+=("$pkg")
        fi
    done

    echo ""

    if [ ${#missing_packages[@]} -eq 0 ]; then
        print_success "All required packages are installed"
        return 0
    else
        print_warning "Missing packages: ${missing_packages[*]}"
        return 1
    fi
}

install_packages() {
    local os_type=$(detect_os)

    print_header "Installing Required Packages"

    case "$os_type" in
        debian)
            print_info "Detected Debian/Ubuntu"
            sudo apt install -y "${REQUIRED_PACKAGES[@]}"
            ;;
        arch)
            print_info "Detected Arch Linux"
            sudo pacman -S --needed --noconfirm "${REQUIRED_PACKAGES[@]}"
            ;;
        alpine)
            print_info "Detected Alpine Linux"
            sudo apk add --no-cache "${REQUIRED_PACKAGES[@]}"
            ;;
        *)
            print_error "Unknown OS. Please install packages manually:"
            echo "  Required: ${REQUIRED_PACKAGES[*]}"
            return 1
            ;;
    esac

    print_success "Packages installed successfully"
}

# ============================================================================
# XDG Directory Setup
# ============================================================================

setup_xdg_directories() {
    print_header "Setting Up XDG Directories"

    local dirs=(
        "$XDG_DATA_HOME/zsh/plugins"
        "$XDG_DATA_HOME/tmux/plugins"
        "$XDG_CONFIG_HOME/fzf"
    )

    for dir in "${dirs[@]}"; do
        if [ ! -d "$dir" ]; then
            mkdir -p "$dir"
            print_success "Created $dir"
        else
            print_info "Already exists: $dir"
        fi
    done
}

# ============================================================================
# Dotfiles Symlink Creation
# ============================================================================

backup_file() {
    local file="$1"
    if [ -f "$file" ] && [ ! -L "$file" ]; then
        local backup="${file}.bak.$(date +%Y%m%dT%H%M%S)"
        cp "$file" "$backup"
        print_success "Backed up $file to $backup"
    fi
}

create_symlinks() {
    print_header "Creating Dotfiles Symlinks"

    local files=(".zshrc" ".tmux.conf")

    for file in "${files[@]}"; do
        local source="$DOTFILES_DIR/$file"
        local target="$HOME/$file"

        if [ ! -f "$source" ]; then
            print_error "Source file not found: $source"
            continue
        fi

        # Backup existing file
        backup_file "$target"

        # Remove existing symlink or file
        if [ -L "$target" ]; then
            rm "$target"
            print_info "Removed existing symlink: $target"
        elif [ -f "$target" ]; then
            rm "$target"
            print_info "Removed existing file: $target"
        fi

        # Create symlink
        ln -s "$source" "$target"
        print_success "Created symlink: $target -> $source"
    done
}

# ============================================================================
# fzf Installation
# ============================================================================

install_fzf() {
    print_header "Installing fzf"

    local fzf_dir="$XDG_DATA_HOME/fzf"
    local user_fzf_bin="$fzf_dir/bin/fzf"

    # Check if system fzf exists (excluding user's own fzf)
    if command_exists fzf; then
        local existing_fzf=$(command -v fzf)
        if [ "$existing_fzf" != "$user_fzf_bin" ]; then
            print_warning "System fzf found at: $existing_fzf"
            print_warning "User fzf will be installed but may not take priority in PATH"
            echo ""
        fi
    fi

    if [ -d "$fzf_dir" ]; then
        print_info "fzf directory exists, pulling latest changes"
        (cd "$fzf_dir" && git pull)
    else
        print_info "Cloning fzf repository"
        git clone --depth 1 https://github.com/junegunn/fzf.git "$fzf_dir"
    fi

    print_info "Preparing fzf binary"
    "$fzf_dir/install" --bin

    print_info "Installing fzf shell integration"
    "$fzf_dir/install" --all --xdg --key-bindings --completion --no-update-rc --no-bash --no-fish

    print_success "fzf installed successfully"
}

# ============================================================================
# Zsh Plugins Installation
# ============================================================================

install_zsh_plugins() {
    print_header "Installing Zsh Plugins"

    local plugins_dir="$XDG_DATA_HOME/zsh/plugins"

    # zsh-autosuggestions
    local autosuggestions_dir="$plugins_dir/zsh-autosuggestions"
    if [ -d "$autosuggestions_dir" ]; then
        print_info "Updating zsh-autosuggestions"
        (cd "$autosuggestions_dir" && git pull)
    else
        print_info "Installing zsh-autosuggestions"
        git clone https://github.com/zsh-users/zsh-autosuggestions.git "$autosuggestions_dir"
    fi
    print_success "zsh-autosuggestions installed"

    # zsh-syntax-highlighting
    local highlighting_dir="$plugins_dir/zsh-syntax-highlighting"
    if [ -d "$highlighting_dir" ]; then
        print_info "Updating zsh-syntax-highlighting"
        (cd "$highlighting_dir" && git pull)
    else
        print_info "Installing zsh-syntax-highlighting"
        git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$highlighting_dir"
    fi
    print_success "zsh-syntax-highlighting installed"
}

# ============================================================================
# Tmux Plugins Installation
# ============================================================================

install_tmux_plugins() {
    print_header "Installing Tmux Plugins"

    local tpm_dir="$XDG_DATA_HOME/tmux/plugins/tpm"

    # Install TPM
    if [ -d "$tpm_dir" ]; then
        print_info "Updating TPM"
        (cd "$tpm_dir" && git pull)
    else
        print_info "Installing TPM"
        git clone https://github.com/tmux-plugins/tpm.git "$tpm_dir"
    fi
    print_success "TPM installed"

    # Install plugins
    print_info "Installing tmux plugins"
    export TMUX_PLUGIN_MANAGER_PATH="$XDG_DATA_HOME/tmux/plugins"
    if [ -x "$tpm_dir/scripts/install_plugins.sh" ]; then
        "$tpm_dir/scripts/install_plugins.sh"
        print_success "Tmux plugins installed"
    else
        print_warning "TPM install script not found, run Ctrl-A + I in tmux to install plugins"
    fi
}

# ============================================================================
# Main Function
# ============================================================================

main() {
    clear
    print_header "Dotfiles Bootstrap"
    echo "This script will deploy dotfiles for: $USER@$(hostname)"
    echo "Dotfiles directory: $DOTFILES_DIR"
    echo ""

    # Check if we're in the right directory
    if [ ! -f "$DOTFILES_DIR/.zshrc" ] || [ ! -f "$DOTFILES_DIR/.tmux.conf" ]; then
        print_error "Dotfiles not found in $DOTFILES_DIR"
        print_error "Please run this script from the .dotfiles directory"
        exit 1
    fi

    # Ask for confirmation
    read -p "Continue? (y/N) " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_info "Aborted by user"
        exit 0
    fi
    echo ""

    # Bootstrap requires sudo for system update and package installation
    require_sudo
    echo ""

    # Update package metadata / system packages
    update_system || {
        print_error "Failed to update the system"
        exit 1
    }
    echo ""

    # Check and install packages
    if ! check_packages; then
        echo ""
        read -p "Install missing packages? (y/N) " -n 1 -r
        echo ""
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            install_packages || {
                print_error "Failed to install packages"
                exit 1
            }
        else
            print_error "Cannot continue without required packages"
            exit 1
        fi
    fi
    echo ""

    # Setup XDG directories
    setup_xdg_directories
    echo ""

    # Create symlinks
    create_symlinks
    echo ""

    # Install fzf
    install_fzf
    echo ""

    # Install zsh plugins
    install_zsh_plugins
    echo ""

    # Install tmux plugins
    install_tmux_plugins
    echo ""

    # Final message
    print_header "Bootstrap Complete!"
    echo -e "${GREEN}Next steps:${NC}"
    echo "  1. Restart your shell: source ~/.zshrc"
    echo "  2. Change default shell: chsh -s \$(which zsh)"
    echo "  3. Install tmux plugins: Open tmux and press Ctrl-A + I"
    echo ""
    echo -e "${BLUE}Installed components:${NC}"
    echo "  - fzf: $XDG_DATA_HOME/fzf"
    echo "  - zsh plugins: $XDG_DATA_HOME/zsh/plugins"
    echo "  - tmux plugins: $XDG_DATA_HOME/tmux/plugins"
    echo ""
}

# Run main function
main "$@"
