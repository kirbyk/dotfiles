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

# --- Mouse ---
# 3.0 is the top of the tracking speed slider. Needs a log out or restart.
defaults write -g com.apple.mouse.scaling -float 3.0
