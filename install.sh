#!/usr/bin/env bash
#
# Screenshot -> Claude installer
# Installs Hammerspoon (if needed) and the init.lua config, backing up any existing one.
#
set -euo pipefail

REPO_RAW="https://raw.githubusercontent.com/hunterupscale-coder/screenshot-to-claude/main"
HS_DIR="$HOME/.hammerspoon"
INIT="$HS_DIR/init.lua"

say()  { printf '\033[1;36m==>\033[0m %s\n' "$1"; }
warn() { printf '\033[1;33m!!\033[0m  %s\n' "$1"; }

# 1. macOS only
if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "This tool is macOS-only." >&2
  exit 1
fi

# 2. Homebrew
if ! command -v brew >/dev/null 2>&1; then
  say "Homebrew not found — installing it first..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  # Make brew available on Apple Silicon for the rest of this script.
  [[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# 3. Hammerspoon
if [[ ! -d "/Applications/Hammerspoon.app" ]]; then
  say "Installing Hammerspoon..."
  brew install --cask hammerspoon
else
  say "Hammerspoon already installed."
fi

# 4. Back up any existing config
mkdir -p "$HS_DIR"
if [[ -f "$INIT" ]]; then
  BACKUP="$INIT.backup.$(date +%Y%m%d%H%M%S)"
  cp "$INIT" "$BACKUP"
  warn "Existing init.lua backed up to: $BACKUP"
fi

# 5. Install the config
# Use a co-located init.lua when running from a clone; otherwise fetch from the repo.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" >/dev/null 2>&1 && pwd)"
if [[ -f "$SCRIPT_DIR/init.lua" ]]; then
  say "Installing config from local checkout..."
  cp "$SCRIPT_DIR/init.lua" "$INIT"
else
  say "Downloading config..."
  curl -fsSL "$REPO_RAW/init.lua" -o "$INIT"
fi

# 6. (Re)start Hammerspoon so it loads the new config
say "Starting Hammerspoon..."
osascript -e 'quit app "Hammerspoon"' >/dev/null 2>&1 || true
sleep 1
open -a Hammerspoon
sleep 3

cat <<'DONE'

Installed. One-time manual step remaining:

  Open System Settings -> Privacy & Security and enable "Hammerspoon" under BOTH:
    - Screen Recording   (needed to capture the screen)
    - Accessibility      (needed to send the Cmd+V paste)

  IMPORTANT: after granting, QUIT AND REOPEN Hammerspoon — macOS only applies
  these permissions to the running process on launch.

Then put your cursor in Claude's message box and press:  Ctrl + Option + S

DONE
