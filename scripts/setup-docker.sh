#!/usr/bin/env bash
# =============================================================================
# setup-docker.sh — Install Docker Engine on Debian in WSL2
# Run once: bash setup-docker.sh
# =============================================================================
set -euo pipefail

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
info()    { echo -e "${GREEN}[+]${NC} $*"; }
warn()    { echo -e "${YELLOW}[!]${NC} $*"; }

# ── 1. Install Docker Engine ──────────────────────────────────────────────────
if command -v docker &>/dev/null; then
  info "Docker already installed: $(docker --version)"
else
  info "Installing Docker Engine for Debian..."
  sudo apt-get update -qq
  sudo apt-get install -y -qq ca-certificates curl gnupg

  sudo install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/debian/gpg \
    | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
  sudo chmod a+r /etc/apt/keyrings/docker.gpg

  echo \
    "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
    https://download.docker.com/linux/debian \
    $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
    | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

  sudo apt-get update -qq
  sudo apt-get install -y -qq \
    docker-ce docker-ce-cli containerd.io \
    docker-buildx-plugin docker-compose-plugin

  info "Docker installed."
fi

# ── 2. Add user to docker group ───────────────────────────────────────────────
if groups "$USER" | grep -q docker; then
  info "User '$USER' already in docker group."
else
  info "Adding '$USER' to docker group..."
  sudo usermod -aG docker "$USER"
  warn "Run 'newgrp docker' after this script to apply without logging out."
fi

# ── 3. Auto-start Docker on WSL boot ─────────────────────────────────────────
if ! sudo grep -q "service docker start" /etc/wsl.conf 2>/dev/null; then
  info "Configuring Docker to auto-start on WSL boot..."
  sudo tee -a /etc/wsl.conf > /dev/null << 'WSLCONF'

[boot]
command = service docker start
WSLCONF
  info "Done — Docker will start automatically next WSL session."
else
  info "WSL auto-start already configured."
fi

# ── 4. Start Docker now ───────────────────────────────────────────────────────
if ! sudo service docker status &>/dev/null; then
  info "Starting Docker daemon..."
  sudo service docker start
fi

# ── 5. Ensure ~/.claude exists (for the devcontainer mount) ──────────────────
if [[ ! -d "$HOME/.claude" ]]; then
  info "Creating ~/.claude for auth sharing..."
  mkdir -p "$HOME/.claude"
fi

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
info "All done! Next steps:"
echo ""
echo "  1. Apply docker group (no logout needed):"
echo "       newgrp docker"
echo ""
echo "  2. Open ~/ws/claude-docker in VS Code:"
echo "       code ~/ws/claude-docker"
echo ""
echo "  3. When prompted, click 'Reopen in Container'"
echo "     (or Ctrl+Shift+P → Dev Containers: Reopen in Container)"
echo ""
echo "  4. Once inside the container, run: claude"
echo "     Your Pro account auth will be picked up from ~/.claude automatically."
echo ""