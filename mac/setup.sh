#!/bin/bash
# Sets up a new Mac. Safe to re-run. See the README for the one-line install.
set -euo pipefail

REPO="https://github.com/kirbyk/dotfiles.git"
BRANCH="${DOTFILES_BRANCH:-master}"
DOTFILES="$HOME/.dotfiles"

step() { printf '\n==> %s\n' "$*"; }

if [ "$(uname -s)" != "Darwin" ]; then
  echo "This script only runs on macOS." >&2
  exit 1
fi

# Without a terminal to type in (for example when Claude runs this), ask for the
# Mac password in a macOS dialog. It goes straight to sudo and isn't stored.
if [ ! -t 0 ] && [ -z "${SUDO_ASKPASS:-}" ]; then
  askpass_dir="$(mktemp -d)"
  trap 'rm -rf "$askpass_dir"' EXIT
  cat > "$askpass_dir/askpass" <<'ASKPASS'
#!/bin/bash
exec /usr/bin/osascript \
  -e 'display dialog "Mac setup needs your password to install apps." default answer "" with hidden answer with title "Mac setup"' \
  -e 'text returned of result'
ASKPASS
  chmod 700 "$askpass_dir/askpass"
  export SUDO_ASKPASS="$askpass_dir/askpass" NONINTERACTIVE=1
fi

as_root() {
  if [ -n "${SUDO_ASKPASS:-}" ]; then sudo -A "$@"; else sudo "$@"; fi
}

find_brew() {
  local b
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [ -x "$b" ]; then echo "$b"; return 0; fi
  done
  return 1
}

if ! BREW="$(find_brew)"; then
  step "Installing Homebrew (this also installs Apple's command line tools)"
  installer="$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  /bin/bash -c "$installer"
  BREW="$(find_brew)"
fi
eval "$("$BREW" shellenv)"

# Put brew on the PATH in new terminals.
if ! grep -qs 'brew shellenv' "$HOME/.zprofile"; then
  printf '\neval "$(%s shellenv)"\n' "$BREW" >> "$HOME/.zprofile"
fi

# Run from a checkout: use it. Run through curl: get one first.
self="${BASH_SOURCE[0]:-}"
if [ -n "$self" ] && [ -f "$(dirname "$self")/Brewfile" ]; then
  MAC_DIR="$(cd "$(dirname "$self")" && pwd)"
else
  if [ -d "$DOTFILES/.git" ]; then
    step "Updating $DOTFILES"
    git -C "$DOTFILES" pull --ff-only || echo "Could not update; using the copy that is there."
  else
    step "Cloning dotfiles to $DOTFILES"
    git clone --branch "$BRANCH" "$REPO" "$DOTFILES"
  fi
  MAC_DIR="$DOTFILES/mac"
fi

step "Installing apps and tools"
brew bundle --file="$MAC_DIR/Brewfile"

step "Setting up the terminal"
# ~/.zshrc and ~/.vimrc stay ordinary files that load the shared config, so
# whatever is already in them is kept.
TERMINAL_DIR="$(cd "$MAC_DIR/.." && pwd)/terminal"
load_from() { # <file in $HOME> <shared file>
  local rc="$HOME/$1" line="source $TERMINAL_DIR/$2" kept
  if [ -L "$rc" ] && [ ! -e "$rc" ]; then
    mv "$rc" "$rc.backup-$(date +%Y%m%d%H%M%S)"   # link to a deleted file
  fi
  if grep -qsxF "$line" "$rc"; then return 0; fi
  if [ -f "$rc" ]; then
    # Drop the line for a checkout that has since moved.
    kept="$(grep -vE "^source .*/terminal/$2\$" "$rc" || true)"
    printf '%s\n\n%s\n' "$line" "$kept" > "$rc"
  else
    printf '%s\n' "$line" > "$rc"
  fi
}
load_from .zshrc zshrc
load_from .vimrc vimrc

login_shell="$(dscl . -read "/Users/$(id -un)" UserShell | awk '{print $2}')"
if [ "${login_shell##*/}" != "zsh" ]; then
  as_root chsh -s /bin/zsh "$(id -un)"
fi

step "Applying macOS settings"
/bin/bash "$MAC_DIR/defaults.sh"

# Desktops (no battery) never go to sleep by themselves, so work keeps running
# with the display off. This leaves the display's own timer alone.
if ! pmset -g batt | grep InternalBattery >/dev/null; then
  if [ "$(pmset -g custom | awk '$1 == "sleep" {v = $2} END {print v}')" != "0" ]; then
    as_root pmset -a sleep 0
  fi
fi

step "Adding the Karabiner key remaps"
# Merged in, so anything set in the Karabiner app stays. /usr/bin/python3 comes
# with Apple's command line tools, which Homebrew needs anyway.
/usr/bin/python3 "$MAC_DIR/merge_karabiner.py" "$MAC_DIR/karabiner.json" \
  "$HOME/.config/karabiner/karabiner.json"

step "Opening apps that need permissions or a sign-in"
for app in Karabiner-Elements Tailscale 1Password Rectangle Raycast MonitorControl "Wispr Flow"; do
  # By path: right after an install, macOS may not know the app by name yet.
  open "/Applications/$app.app" || true
done

cat <<'DONE'

Done. A few things macOS won't let a script do:
  (If macOS says an app was downloaded from the internet, click Open.)
  1. Approve Karabiner in System Settings:
     - General > Login Items & Extensions: allow its background items and
       its driver extension
     - Privacy & Security > Accessibility: turn it on
  2. Tailscale: allow its network extension (General > Login Items &
     Extensions > Network Extensions) and VPN configuration when
     asked, then sign in from the menu bar icon.
  3. 1Password: sign in.
  4. Rectangle and Raycast: follow their first-run prompts. Rectangle needs
     Privacy & Security > Accessibility to move windows.
     Press Command+; once and choose "Always Open Command" to let it open
     Raycast's clipboard history.
  5. MonitorControl: turn it on under Accessibility too, so the keyboard's
     brightness keys control the external screen.
  6. Wispr Flow: sign in, and allow the microphone and Accessibility.
  7. Log out and back in (or restart) for the mouse speed and key repeat
     to take effect. Open a new terminal window for the new shell setup.
DONE
