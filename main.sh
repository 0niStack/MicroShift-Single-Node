#!/usr/bin/env bash
# ==========================================
# Control-node setup: OpenTofu + Ansible
# Usage: ./main.sh [all|tofu|ansible]
# ==========================================
set -Eeuo pipefail

log()   { echo -e "\n[INFO] $1"; }
warn()  { echo -e "\n[WARN] $1" >&2; }
error() { echo -e "\n[ERROR] $1" >&2; exit 1; }

TARGET="${1:-all}"
VENV="$HOME/ansible-venv"

# Check privileges
if [[ "$EUID" -eq 0 ]]; then
    SUDO=""
else
    command -v sudo >/dev/null 2>&1 || error "sudo is required."
    SUDO="sudo"
fi

# Detect OS
source /etc/os-release
case "$ID" in
    debian|ubuntu) ;;
    *) error "This script is intended for Debian/Ubuntu (detected: $ID)." ;;
esac

ARCH=$(dpkg --print-architecture)
case "$ARCH" in
    amd64|arm64) ;;
    *) error "Unsupported architecture: $ARCH" ;;
esac

log "Detected: $PRETTY_NAME ($ARCH)"

is_bullseye() { [[ "$ID" == "debian" && "${VERSION_CODENAME:-}" == "bullseye" ]]; }

# ------------------------------------------
# Debian Bullseye is EOL: point APT at the archive
# ------------------------------------------
configure_bullseye_archive() {
    log "Backing up APT configuration..."
    local backup="/etc/apt/sources.list.bak"
    [[ -f "$backup" ]] || $SUDO cp /etc/apt/sources.list "$backup"

    log "Configuring Debian archive repositories..."
    $SUDO tee /etc/apt/sources.list > /dev/null <<'APT'
deb http://archive.debian.org/debian bullseye main contrib non-free
deb http://archive.debian.org/debian bullseye-updates main contrib non-free
deb http://archive.debian.org/debian bullseye-backports main contrib non-free
deb http://archive.debian.org/debian-security bullseye-security main contrib non-free
APT

    # Disable expired Release metadata checks for archived repositories
    $SUDO tee /etc/apt/apt.conf.d/99no-check-valid-until > /dev/null <<'APT'
Acquire::Check-Valid-Until "false";
APT

    log "Cleaning APT cache..."
    $SUDO apt-get clean
    $SUDO rm -rf /var/lib/apt/lists/*
}

# ------------------------------------------
# OpenTofu
# ------------------------------------------
install_opentofu() {
    if command -v tofu >/dev/null 2>&1; then
        log "OpenTofu already installed: $(tofu version | head -n1)"
        return
    fi

    log "Installing OpenTofu..."

    log "Updating package indexes..."
    $SUDO apt-get update

    log "Installing dependencies..."
    $SUDO apt-get install -y curl ca-certificates gnupg

    log "Creating APT keyring directory..."
    $SUDO install -d -m 0755 /etc/apt/keyrings

    log "Downloading OpenTofu signing keys..."
    $SUDO curl -fsSL https://get.opentofu.org/opentofu.gpg \
        -o /etc/apt/keyrings/opentofu.gpg

    curl -fsSL https://packages.opentofu.org/opentofu/tofu/gpgkey \
        | $SUDO gpg --dearmor --batch --yes \
            -o /etc/apt/keyrings/opentofu-repo.gpg

    $SUDO chmod 0644 \
        /etc/apt/keyrings/opentofu.gpg \
        /etc/apt/keyrings/opentofu-repo.gpg

    log "Configuring OpenTofu repository..."
    echo "deb [signed-by=/etc/apt/keyrings/opentofu.gpg,/etc/apt/keyrings/opentofu-repo.gpg] https://packages.opentofu.org/opentofu/tofu/any/ any main" \
        | $SUDO tee /etc/apt/sources.list.d/opentofu.list > /dev/null

    log "Updating APT with OpenTofu repository..."
    $SUDO apt-get update

    $SUDO apt-get install -y tofu

    command -v tofu >/dev/null 2>&1 || error "OpenTofu installation failed."
    tofu version
    log "OpenTofu installation completed successfully!"
}

# ------------------------------------------
# Ansible (in a venv, not from apt)
# ------------------------------------------
install_ansible() {
    log "Installing Ansible..."

    $SUDO apt-get remove -y ansible ansible-core 2>/dev/null || true
    $SUDO apt-get install -y python3-venv python3-pip

    python3 -m venv "$VENV"
    "$VENV/bin/pip" install --upgrade pip ansible-core

    local line='export PATH=$HOME/ansible-venv/bin:$PATH'
    grep -qxF "$line" "$HOME/.bashrc" 2>/dev/null || echo "$line" >> "$HOME/.bashrc"
    export PATH="$VENV/bin:$PATH"

    "$VENV/bin/ansible" --version | head -n1

    if ! "$VENV/bin/python" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)'; then
        warn "Python < 3.10 only supports ansible-core up to 2.15 (2.16+ needs Python 3.10+). This project works with 2.15."
    fi

    log "Ansible installation completed. Run: source ~/.bashrc"
}

# ------------------------------------------
case "$TARGET" in
    all)     is_bullseye && configure_bullseye_archive
             install_opentofu
             install_ansible ;;
    tofu)    is_bullseye && configure_bullseye_archive
             install_opentofu ;;
    ansible) is_bullseye && configure_bullseye_archive
             install_ansible ;;
    *)       error "Usage: $0 [all|tofu|ansible]" ;;
esac

log "Done."
