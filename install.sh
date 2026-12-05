#!/usr/bin/env bash
# Friday Inventory: one command for macOS and Linux.
#   curl -fsSL https://raw.githubusercontent.com/mdtayef001/friday-inventory-presentation/main/install.sh | bash
# Installs Git, Node.js and Python if they are missing, downloads the project into ./friday-inventory,
# installs everything, offers to put it online (when gh and vercel are logged in), then runs it.
set -euo pipefail

REPO_URL="${FRIDAY_REPO:-https://github.com/mdtayef001/friday-inventory-presentation.git}"
DIR="${FRIDAY_DIR:-friday-inventory}"

say() { printf '\n==> %s\n' "$*"; }
SUDO=""; [ "$(id -u)" -eq 0 ] || SUDO="sudo"

pkg_install() {
  if command -v brew >/dev/null; then brew install "$@"
  elif command -v apt-get >/dev/null; then $SUDO apt-get update -qq && $SUDO apt-get install -y "$@"
  elif command -v dnf >/dev/null; then $SUDO dnf install -y "$@"
  elif command -v pacman >/dev/null; then $SUDO pacman -S --noconfirm --needed "$@"
  elif command -v zypper >/dev/null; then $SUDO zypper install -y "$@"
  else echo "Please install $* yourself, then run this again."; exit 1
  fi
}

node_ok() { command -v node >/dev/null && node -e 'process.exit(process.versions.node.split(".")[0] < 20 ? 1 : 0)'; }
# ensurepip is checked too: Debian/Ubuntu ship Python without it, and then venv fails.
py_ok() { command -v "$1" >/dev/null && "$1" -c 'import sys, ensurepip; sys.exit(sys.version_info < (3, 12))' 2>/dev/null; }

main() {
  if ! command -v git >/dev/null; then
    say "Installing Git"
    if [ "$(uname)" = Darwin ] && ! command -v brew >/dev/null; then
      xcode-select --install || true
      echo "Finish the Apple pop-up that installs Git, then run this command again."; exit 1
    fi
    pkg_install git
  fi

  if ! node_ok; then
    say "Installing Node.js (LTS) with nvm"
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] || curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
    # shellcheck disable=SC1091
    . "$NVM_DIR/nvm.sh"
    nvm install --lts && nvm use --lts
  fi

  PYTHON=python3
  if ! py_ok python3; then
    say "Installing Python 3.12 with uv"
    command -v uv >/dev/null || curl -LsSf https://astral.sh/uv/install.sh | sh
    export PATH="$HOME/.local/bin:$PATH"
    uv python install 3.12
    PYTHON="$(uv python find 3.12)"
  fi
  export PYTHON

  if [ -d "$DIR/.git" ]; then
    say "Updating $DIR"
    git -C "$DIR" pull --ff-only || true
  else
    say "Downloading the project into $DIR"
    git clone "$REPO_URL" "$DIR"
  fi
  cd "$DIR"
  chmod +x start.sh deploy.sh

  ./start.sh --no-run

  if command -v gh >/dev/null && gh auth status >/dev/null 2>&1 && command -v vercel >/dev/null && vercel whoami >/dev/null 2>&1; then
    read -r -p $'\nGitHub and Vercel are logged in. Put the app online too (new GitHub repo, Vercel, free database)? [y/N] ' a
    case "$a" in [yY]*) ./deploy.sh ;; esac
  else
    echo
    echo "To also put it online later: install and log in to GitHub CLI (gh auth login) and"
    echo "Vercel CLI (npm i -g vercel && vercel login), then run ./deploy.sh in $DIR."
  fi

  ./start.sh
}

# Everything runs inside main, on the terminal's input, so "curl | bash" can't feed the script to a prompt.
main "$@" </dev/tty; exit $?
