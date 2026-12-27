#!/bin/zsh
# SvR 2009 on macOS — one-script native Apple Silicon installer.
# Usage: ./install.sh /path/to/your-svr2009.iso [game folder]
set -euo pipefail

ISO="${1:-}"
GAME_DIR="${2:-$HOME/Games/WWE-SVR2009-RECOMP}"
FORK_URL="https://github.com/prb7m/WWE-SVR2009-RECOMP.git"
APP_DEST="$HOME/Applications/SvR 2009.app"

die() { print -P "%F{red}error:%f $1" >&2; exit 1; }
step() { print -P "\n%F{cyan}=== $1%f"; }

[[ -n "$ISO" ]] || die "usage: ./install.sh /path/to/your-svr2009.iso [game folder]"
[[ -f "$ISO" ]] || die "ISO not found: $ISO"
[[ "$(uname -s)" == "Darwin" ]] || die "this installer is for macOS"
[[ "$(uname -m)" == "arm64" ]] || die "this port targets Apple Silicon (arm64) Macs"

command -v git >/dev/null || die "git is missing; install Xcode Command Line Tools: xcode-select --install"
command -v clang >/dev/null || die "clang is missing; install Xcode Command Line Tools: xcode-select --install"

if ! command -v brew >/dev/null; then
  die "Homebrew is missing; install it from https://brew.sh then rerun"
fi

step "Installing build tools (cmake, ninja, python)"
brew install cmake ninja python

if [[ ! -d "$GAME_DIR/.git" ]]; then
  step "Cloning the macOS fork -> $GAME_DIR"
  mkdir -p "${GAME_DIR:h}"
  git clone "$FORK_URL" "$GAME_DIR"
else
  step "Using existing checkout: $GAME_DIR"
fi

cd "$GAME_DIR"

step "Setting up dependencies, extracting your ISO and building the shader-dump version"
tools/macos/setup.sh --iso "$ISO"

if [[ ! -f generated/native/shader_cache.cpp ]]; then
  cat <<'EOF'

=== Collect shaders (one time only) ===
The game will now open in a slow shader-dump mode (around 10fps is normal).
Play through the menus and start an exhibition match. Let the entrance play,
then quit the game. A full dump is 497 shaders.

Press Enter to launch the shader-dump build...
EOF
  read -r _
  SVR_DUMP_SHADERS="$PWD/logs/shaders" tools/macos/run.sh --census || true
  count=$(find logs/shaders -type f 2>/dev/null | wc -l | tr -d ' ')
  echo "Collected $count shader files."
  if (( count < 400 )); then
    echo "That looks low. You can rerun this installer to collect more, or continue anyway."
    printf "Continue with %s shaders? [y/N] " "$count"
    read -r answer
    [[ "$answer" == [yY]* ]] || die "stopped; rerun ./install.sh to collect more shaders"
  fi
  step "Building native shader cache"
  tools/macos/build_shader_cache.sh
fi

step "Building native Apple Silicon version"
tools/macos/build.sh --native

step "Packaging app -> $APP_DEST"
mkdir -p "$HOME/Applications"
tools/macos/package_app.sh --app "$APP_DEST"

cat <<EOF

Done. Open "SvR 2009" from Spotlight, Launchpad or ~/Applications.

Game files and saves live in:
  $GAME_DIR

The app links to that folder's assets, so don't delete or move it
without updating the app. You can delete your ISO now that it has
been extracted, and the shader-dump build under out/ if space is tight.
EOF
