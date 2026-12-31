#!/bin/bash
# macOS settings. Safe to re-run.
set -euo pipefail

# --- Dock ---
# Remove every pinned app. Finder, Trash and running apps always show.
defaults write com.apple.dock persistent-apps -array
# Don't bring apps back through the "recent apps" section.
defaults write com.apple.dock show-recents -bool false
# 16 is the smallest size the System Settings slider allows.
defaults write com.apple.dock tilesize -int 16
killall Dock 2>/dev/null || true

# --- Menu bar ---
# Show seconds in the clock. Control Center draws it and restarts by itself.
defaults write com.apple.menuextra.clock ShowSeconds -bool true
killall ControlCenter 2>/dev/null || true

# --- Mouse ---
# 3.0 is the top of the tracking speed slider. Needs a log out or restart.
defaults write -g com.apple.mouse.scaling -float 3.0

# --- Keyboard ---
# Key repeat, in 15 ms steps. System Settings stops at 2; 1 is twice as fast.
defaults write -g KeyRepeat -int 1
# Shortest delay before repeating that System Settings allows (225 ms).
defaults write -g InitialKeyRepeat -int 15
# Holding a letter repeats it instead of showing the accent menu.
defaults write -g ApplePressAndHoldEnabled -bool false
# These also need a log out or restart.

# --- Rectangle ---
# Maximize: Control+Option+Command+M. Replaces the default, Control+Option+Return.
# keyCode 46 is M (same key on QWERTY and Dvorak). modifierFlags is the sum of
# Control 262144, Option 524288 and Command 1048576 (Shift is 131072).
defaults write com.knollsoft.Rectangle maximize -dict keyCode -float 46 modifierFlags -float 1835008
# Rectangle reads its shortcuts when it starts.
if pgrep -xq Rectangle; then
  killall Rectangle || true
  sleep 1
  open /Applications/Rectangle.app || true
fi
