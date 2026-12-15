#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Dotfiles: $DOTFILES_DIR"

if [ "$(uname -s)" != "Darwin" ]; then
  echo "This script targets macOS only." >&2
  exit 1
fi

# Links $1 to $2, moving any real file/dir at $2 aside first. -n stops ln from
# descending into $2 when it is already a symlink to a directory.
link() {
  local src="$1" dst="$2"

  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    local backup
    backup="$dst.bak.$(date +%Y%m%d%H%M%S)"
    echo "  Backing up $dst -> $backup"
    mv "$dst" "$backup"
  fi

  ln -sfn "$src" "$dst"
  echo "  Linked $dst -> $src"
}

# ---- Homebrew ----
if ! command -v brew &>/dev/null; then
  echo "==> Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

# Homebrew refuses to load formulae from third-party taps until they are
# trusted. Trust exactly the taps this Brewfile declares, nothing else.
if brew trust --help &>/dev/null; then
  # A tap line may carry a custom URL as its second string:
  #   tap "owner/name", "https://github.com/owner/repo"
  grep -E '^tap "' "$DOTFILES_DIR/Brewfile" | while read -r line; do
    tap="$(echo "$line" | cut -d'"' -f2)"
    url="$(echo "$line" | cut -d'"' -f4)"
    if [ -n "$url" ]; then
      brew tap "$tap" "$url"
    else
      brew tap "$tap"
    fi
    brew trust --tap "$tap"
  done
fi

echo "==> Installing Homebrew packages..."
brew bundle --file="$DOTFILES_DIR/Brewfile"

# ---- Node (fnm) ----
# fnm comes from the Brewfile. The first version installed becomes the default.
if command -v fnm &>/dev/null && ! fnm ls | grep -q default; then
  echo "==> Installing Node LTS via fnm..."
  fnm install --lts
fi

# ---- Bun ----
# The installer appends to ~/.zshrc by default, which is a symlink into this
# repo. Stop it from doing so; the tracked .zshrc already loads Bun.

if [ ! -x "$HOME/.bun/bin/bun" ] && ! command -v bun &>/dev/null; then
  echo "==> Installing Bun..."
  # SHELL=sh makes the installer print instructions instead of editing rc files.
  curl -fsSL https://bun.sh/install | SHELL=/bin/sh bash
fi

# ---- eo (EO developer CLI) ----
# Installed from the GitHub release instead of the Homebrew cask: on Homebrew 7
# the cask's binary is killed while Homebrew generates completions, and the
# install rolls back. Once installed, `eo` itself reports new versions; rerun
# this block (or remove /usr/local/bin/eo and rerun ./install.sh) to update.
if ! command -v eo &>/dev/null; then
  echo "==> Installing eo..."
  case "$(uname -m)" in
    arm64) eo_arch=arm64 ;;
    x86_64) eo_arch=amd64 ;;
    *)
      echo "  Unsupported architecture: $(uname -m)" >&2
      exit 1
      ;;
  esac
  eo_asset="eo_darwin_${eo_arch}.tar.gz"
  eo_url="https://github.com/evangelischeomroep/eo-cli/releases/latest/download"
  eo_tmp="$(mktemp -d)"
  curl -fsSL -o "$eo_tmp/$eo_asset" "$eo_url/$eo_asset"
  curl -fsSL -o "$eo_tmp/checksums.txt" "$eo_url/checksums.txt"
  (cd "$eo_tmp" && grep " $eo_asset\$" checksums.txt | shasum -a 256 -c -)
  tar -xzf "$eo_tmp/$eo_asset" -C "$eo_tmp" eo
  sudo mkdir -p /usr/local/bin
  sudo install -m 0755 "$eo_tmp/eo" /usr/local/bin/eo
  rm -rf "$eo_tmp"
  echo "  Installed $(/usr/local/bin/eo version | head -1)"
fi

# ---- TPM (Tmux Plugin Manager) ----
if [ ! -d "$HOME/.tmux/plugins/tpm" ]; then
  echo "==> Installing TPM..."
  git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
fi

# ---- Git identity ----
# Read before ~/.gitconfig is replaced, so an existing identity carries over.
if [ ! -f "$HOME/.gitconfig.local" ]; then
  git_name="$(git config --global user.name || true)"
  git_email="$(git config --global user.email || true)"

  if [ -n "$git_name" ] && [ -n "$git_email" ]; then
    echo "==> Creating ~/.gitconfig.local with your current git identity..."
    printf '[user]\n\tname = %s\n\temail = %s\n' "$git_name" "$git_email" >"$HOME/.gitconfig.local"
  else
    echo "==> Creating ~/.gitconfig.local from example..."
    cp "$DOTFILES_DIR/home/.gitconfig.local.example" "$HOME/.gitconfig.local"
    echo "  !! Fill in your name and email in ~/.gitconfig.local"
  fi
fi

# ---- Symlinks: home dotfiles ----
echo "==> Creating symlinks for home dotfiles..."

HOME_FILES=(
  .zshrc
  .gitconfig
  .tmux.conf
  .wezterm.lua
  .p10k.zsh
)

for file in "${HOME_FILES[@]}"; do
  link "$DOTFILES_DIR/home/$file" "$HOME/$file"
done

# ---- Symlinks: .config ----
echo "==> Creating symlinks for .config..."

mkdir -p "$HOME/.config"
CONFIG_DIRS=(nvim)

for dir in "${CONFIG_DIRS[@]}"; do
  link "$DOTFILES_DIR/config/$dir" "$HOME/.config/$dir"
done

# ---- Secrets file ----
if [ ! -f "$HOME/.zshrc.secrets" ]; then
  echo "==> Creating ~/.zshrc.secrets from example..."
  cp "$DOTFILES_DIR/home/.zshrc.secrets.example" "$HOME/.zshrc.secrets"
  chmod 600 "$HOME/.zshrc.secrets"
  echo "  !! Don't forget to fill in your secrets in ~/.zshrc.secrets"
fi

# ---- Desktop wallpaper ----
# Opt out with SKIP_WALLPAPER=1 ./install.sh
WALLPAPER="$DOTFILES_DIR/assets/wallpaper.jpg"
if [ -z "${SKIP_WALLPAPER:-}" ] && [ -f "$WALLPAPER" ]; then
  echo "==> Setting desktop wallpaper..."
  if osascript -e "tell application \"Finder\" to set desktop picture to POSIX file \"$WALLPAPER\""; then
    echo "  Wallpaper set to $WALLPAPER"
  else
    echo "  Warning: Failed to set desktop wallpaper via osascript" >&2
  fi
fi

echo ""
echo "Done! Open a new terminal or run: source ~/.zshrc"
echo "In tmux, press prefix (Ctrl+Space) + I to install tmux plugins."
