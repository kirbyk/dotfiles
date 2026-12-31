dotfiles
========
Sets up a new Mac: apps, macOS settings and the terminal (zsh and vim).

New Mac setup
-------------
Paste this into Terminal:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/kirbyk/dotfiles/master/mac/setup.sh)"
```

It installs Homebrew, then the apps in `mac/Brewfile`, then sets up the terminal
and applies the settings in `mac/defaults.sh`. At the end it lists the
permissions and sign-ins that need doing by hand. It is safe to re-run.

Changing the setup
------------------
- Apps: add a line to `mac/Brewfile`.
- Terminal: edit `terminal/zshrc`, `terminal/vimrc` or `terminal/starship.toml`
  (the prompt). `~/.zshrc` and `~/.vimrc` load these, so changes show up in the
  next window. Settings for one Mac only go in `~/.zshrc` and `~/.vimrc`.
- macOS settings: edit `mac/defaults.sh`.
- Key remaps: edit `mac/karabiner.json`. The setup adds these to whatever is
  already set in the Karabiner app. It never removes remaps.
  The entry under `devices` swaps Command and Option on the Microsoft keyboard only.

Then run `~/.dotfiles/mac/setup.sh`.

Old setup
---------
The previous zsh, vim, tmux, git, iTerm and Hammerspoon config is in the
history: https://github.com/kirbyk/dotfiles/tree/f314da4
