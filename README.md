dotfiles
========
These are my dotfiles.

New Mac setup
-------------
Paste this into Terminal. It installs Homebrew and the apps in `mac/Brewfile`,
then applies the settings in `mac/defaults.sh`:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/kirbyk/dotfiles/master/mac/setup.sh)"
```

To change the setup, edit those two files and re-run `~/.dotfiles/mac/setup.sh`.

Old installation (2025 and earlier, no longer works as is)
----------------------------------------------------------
```bash
$ git clone https://github.com/kirbyk/dotfiles.git $HOME/.dotfiles
$ cd $HOME/.dotfiles
$ ruby install.rb
```
