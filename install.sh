#!/usr/bin/env bash
# Dotfiles bootstrap — Ashish Vaghela
# Idempotent: safe to run multiple times.
# Usage: bash install.sh [--skip-tools] [--skip-links] [--skip-ai]

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKIP_TOOLS=false
SKIP_LINKS=false
SKIP_AI=false

# ── colors ────────────────────────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; NC='\033[0m'
info()    { echo -e "${BLUE}[info]${NC}  $*"; }
ok()      { echo -e "${GREEN}[ok]${NC}    $*"; }
warn()    { echo -e "${YELLOW}[warn]${NC}  $*"; }
err()     { echo -e "${RED}[error]${NC} $*"; exit 1; }
section() { echo -e "\n${BLUE}══ $* ══${NC}"; }

for arg in "$@"; do
  case $arg in
    --skip-tools) SKIP_TOOLS=true ;;
    --skip-links) SKIP_LINKS=true ;;
    --skip-ai)    SKIP_AI=true ;;
    --help|-h)
      cat <<EOF
Usage: bash install.sh [OPTIONS]

Options:
  --skip-tools  Skip tool installation (nvm, sdkman, pnpm, lsd, etc.)
  --skip-links  Skip symlinking dotfiles
  --skip-ai     Skip Claude / OpenCode / skills install
  --help        Show this help

Example (first-time full install):
  bash install.sh

Example (re-link dotfiles only):
  bash install.sh --skip-tools --skip-ai
EOF
      exit 0 ;;
  esac
done

# ═════════════════════════════════════════════════════════════════════════════
section "Prerequisites"
# ═════════════════════════════════════════════════════════════════════════════

command -v git  >/dev/null 2>&1 || err "git not found. Install: sudo apt install git"
command -v curl >/dev/null 2>&1 || err "curl not found. Install: sudo apt install curl"
command -v zsh  >/dev/null 2>&1 || err "zsh not found. Install: sudo apt install zsh"
ok "git, curl, zsh present"

# ═════════════════════════════════════════════════════════════════════════════
section "Symlink dotfiles"
# ═════════════════════════════════════════════════════════════════════════════

if [[ "$SKIP_LINKS" == false ]]; then

  _link() {
    local src="$1" dst="$2"
    if [[ -L "$dst" ]]; then
      ok "Already linked: $dst"
    elif [[ -f "$dst" || -d "$dst" ]]; then
      warn "Backing up existing $dst → ${dst}.bak"
      mv "$dst" "${dst}.bak"
      ln -sf "$src" "$dst"
      ok "Linked: $dst"
    else
      mkdir -p "$(dirname "$dst")"
      ln -sf "$src" "$dst"
      ok "Linked: $dst"
    fi
  }

  # zsh
  _link "$DOTFILES_DIR/zsh/.zshrc"   "$HOME/.zshrc"
  _link "$DOTFILES_DIR/zsh/.p10k.zsh" "$HOME/.p10k.zsh"

  # git
  _link "$DOTFILES_DIR/git/.gitconfig" "$HOME/.gitconfig"

  # profile
  _link "$DOTFILES_DIR/profile/.profile" "$HOME/.profile"

  # claude
  mkdir -p "$HOME/.claude/agents" "$HOME/.claude/commands"
  _link "$DOTFILES_DIR/claude/CLAUDE.md"  "$HOME/.claude/CLAUDE.md"
  _link "$DOTFILES_DIR/claude/settings.json" "$HOME/.claude/settings.json"
  for agent in "$DOTFILES_DIR/claude/agents/"*.md; do
    _link "$agent" "$HOME/.claude/agents/$(basename "$agent")"
  done
  for cmd in "$DOTFILES_DIR/claude/commands/"*.md; do
    _link "$cmd" "$HOME/.claude/commands/$(basename "$cmd")"
  done

  # shared custom skills
  mkdir -p "$HOME/.agents/skills" "$HOME/.claude/skills"
  for skill in "$DOTFILES_DIR/skills/"*; do
    skill_name="$(basename "$skill")"
    _link "$skill" "$HOME/.agents/skills/$skill_name"
    _link "$HOME/.agents/skills/$skill_name" "$HOME/.claude/skills/$skill_name"
  done

  # opencode
  mkdir -p "$HOME/.config/opencode"
  _link "$DOTFILES_DIR/opencode/opencode.json" "$HOME/.config/opencode/opencode.json"

else
  warn "Skipping symlinks (--skip-links)"
fi

# ═════════════════════════════════════════════════════════════════════════════
section "Tools"
# ═════════════════════════════════════════════════════════════════════════════

if [[ "$SKIP_TOOLS" == false ]]; then

  # ── Oh My Zsh ─────────────────────────────────────────────────────────────
  if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    info "Installing Oh My Zsh..."
    RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
    ok "Oh My Zsh installed"
  else
    ok "Oh My Zsh already installed"
  fi

  # ── Powerlevel10k ─────────────────────────────────────────────────────────
  P10K_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
  if [[ ! -d "$P10K_DIR" ]]; then
    info "Installing Powerlevel10k..."
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$P10K_DIR"
    ok "Powerlevel10k installed"
  else
    ok "Powerlevel10k already installed"
  fi

  # ── zsh-autosuggestions ───────────────────────────────────────────────────
  ZSH_AUTO="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions"
  if [[ ! -d "$ZSH_AUTO" ]]; then
    info "Installing zsh-autosuggestions..."
    git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_AUTO"
    ok "zsh-autosuggestions installed"
  else
    ok "zsh-autosuggestions already installed"
  fi

  # ── NVM + Node ────────────────────────────────────────────────────────────
  NODE_VERSION="25.9.0"
  if [[ ! -d "$HOME/.nvm" ]]; then
    info "Installing NVM..."
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
    ok "NVM installed"
  else
    ok "NVM already installed"
  fi

  # Load nvm for this session
  export NVM_DIR="$HOME/.nvm"
  # shellcheck source=/dev/null
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

  if ! nvm ls "$NODE_VERSION" &>/dev/null; then
    info "Installing Node $NODE_VERSION..."
    nvm install "$NODE_VERSION"
    nvm alias default "$NODE_VERSION"
    ok "Node $NODE_VERSION installed and set as default"
  else
    ok "Node $NODE_VERSION already installed"
  fi

  # ── pnpm ──────────────────────────────────────────────────────────────────
  if ! command -v pnpm &>/dev/null; then
    info "Installing pnpm..."
    curl -fsSL https://get.pnpm.io/install.sh | sh -
    ok "pnpm installed"
  else
    ok "pnpm $(pnpm --version) already installed"
  fi

  # ── SDKMAN + Java ─────────────────────────────────────────────────────────
  JAVA_VERSION="21.0.4-tem"
  if [[ ! -d "$HOME/.sdkman" ]]; then
    info "Installing SDKMAN..."
    curl -s "https://get.sdkman.io" | bash
    ok "SDKMAN installed"
  else
    ok "SDKMAN already installed"
  fi

  # shellcheck source=/dev/null
  [[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"

  if ! sdk list java 2>/dev/null | grep -q "$JAVA_VERSION"; then
    info "Installing Java $JAVA_VERSION (Eclipse Temurin)..."
    sdk install java "$JAVA_VERSION"
    sdk default java "$JAVA_VERSION"
    ok "Java $JAVA_VERSION installed"
  else
    ok "Java $JAVA_VERSION already installed"
  fi

  # ── lsd (modern ls) ───────────────────────────────────────────────────────
  if ! command -v lsd &>/dev/null; then
    info "Installing lsd..."
    # Try cargo first, fall back to apt or GitHub release
    if command -v cargo &>/dev/null; then
      cargo install lsd
    elif command -v apt-get &>/dev/null; then
      # lsd may not be in apt on older Ubuntu; use binary release
      LSD_VERSION="1.1.5"
      LSD_DEB="lsd_${LSD_VERSION}_amd64.deb"
      curl -fsSL "https://github.com/lsd-rs/lsd/releases/download/v${LSD_VERSION}/${LSD_DEB}" -o "/tmp/${LSD_DEB}"
      sudo dpkg -i "/tmp/${LSD_DEB}"
      rm -f "/tmp/${LSD_DEB}"
    fi
    ok "lsd installed"
  else
    ok "lsd $(lsd --version 2>/dev/null | head -1) already installed"
  fi

  # ── Nerd Fonts (MesloLGS NF — Powerlevel10k recommended) ─────────────────
  FONTS_DIR="$HOME/.local/share/fonts"
  if [[ ! -f "$FONTS_DIR/MesloLGS NF Regular.ttf" ]]; then
    info "Installing MesloLGS Nerd Font (required by Powerlevel10k)..."
    mkdir -p "$FONTS_DIR"
    FONT_BASE="https://github.com/romkatv/powerlevel10k-media/raw/master"
    for font in \
      "MesloLGS NF Regular.ttf" \
      "MesloLGS NF Bold.ttf" \
      "MesloLGS NF Italic.ttf" \
      "MesloLGS NF Bold Italic.ttf"; do
      curl -fsSL "${FONT_BASE}/${font// /%20}" -o "$FONTS_DIR/$font"
    done
    fc-cache -fv "$FONTS_DIR" &>/dev/null
    ok "MesloLGS Nerd Font installed"
    warn "IMPORTANT: Set your terminal font to 'MesloLGS NF' in terminal preferences"
  else
    ok "MesloLGS Nerd Font already installed"
  fi

else
  warn "Skipping tools (--skip-tools)"
fi

# ═════════════════════════════════════════════════════════════════════════════
section "Claude Code + OpenCode + AI skills"
# ═════════════════════════════════════════════════════════════════════════════

if [[ "$SKIP_AI" == false ]]; then

  # ── Claude Code CLI ───────────────────────────────────────────────────────
  if ! command -v claude &>/dev/null; then
    info "Installing Claude Code..."
    npm install -g @anthropic-ai/claude-code
    ok "Claude Code installed"
  else
    ok "Claude Code $(claude --version 2>/dev/null | head -1) already installed"
  fi

  # ── OpenCode ──────────────────────────────────────────────────────────────
  if ! command -v opencode &>/dev/null && [[ ! -f "$HOME/.opencode/bin/opencode" ]]; then
    info "Installing OpenCode..."
    curl -fsSL https://opencode.ai/install | bash
    ok "OpenCode installed"
  else
    ok "OpenCode already installed"
  fi

  # ── Claude / OpenCode skills (citypaul/.dotfiles framework) ───────────────
  if ! command -v npx &>/dev/null; then
    warn "npx not found — skipping skills install. Run after Node is installed."
  else
    info "Installing Claude/OpenCode skills and agents..."
    INSTALL_SCRIPT="/tmp/citypaul-dotfiles-install-claude.sh"
    curl -fsSL \
      https://raw.githubusercontent.com/citypaul/.dotfiles/main/install-claude.sh \
      -o "$INSTALL_SCRIPT"
    bash "$INSTALL_SCRIPT" --with-opencode
    rm -f "$INSTALL_SCRIPT"
    ok "Skills and agents installed"
  fi

  # ── Claude plugins (caveman + frontend-design + i-have-adhd) ──────────────
  if command -v claude &>/dev/null; then
    info "Installing Claude plugins (caveman, frontend-design, i-have-adhd)..."
    claude plugin install caveman@caveman 2>/dev/null || true
    claude plugin install frontend-design@claude-plugins-official 2>/dev/null || true
    claude plugin marketplace add ayghri/i-have-adhd 2>/dev/null || true
    claude plugin install i-have-adhd@i-have-adhd 2>/dev/null || true
    ok "Claude plugins installed (run 'claude' to verify)"
  fi

else
  warn "Skipping AI tools (--skip-ai)"
fi

# ═════════════════════════════════════════════════════════════════════════════
section "Shell default"
# ═════════════════════════════════════════════════════════════════════════════

ZSH_PATH="$(command -v zsh)"
if [[ "$SHELL" != "$ZSH_PATH" ]]; then
  info "Changing default shell to zsh..."
  chsh -s "$ZSH_PATH"
  ok "Default shell set to zsh — restart terminal to apply"
else
  ok "zsh is already default shell"
fi

# ═════════════════════════════════════════════════════════════════════════════
echo -e "\n${GREEN}╔══════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  Install complete!                       ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════╝${NC}"
cat <<'EOF'

Next steps:
  1. Restart terminal (or: exec zsh)
  2. Set terminal font to "MesloLGS NF" in terminal preferences
  3. Run: p10k configure   (optional — config already restored from dotfiles)
  4. Add GitHub SSH key:   ssh-keygen -t ed25519 -C "your@email.com"
                           gh auth login   (or paste pub key to GitHub manually)
  5. Verify Claude Code:   claude --version
  6. Verify OpenCode:      opencode --version
  7. Verify Java:          java -version
  8. Verify Node:          node --version

EOF
