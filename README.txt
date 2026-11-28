=== dotfiles ===

Personal dotfiles, managed as a bare git repo plus a `dots` alias.

It has basic configs for wayland-based sessions like KDE or hyprland.

Setup on a new machine
======================

  git clone --bare https://github.com/majamin/dotfiles.git ~/.dotfiles
  alias dots='GIT_DIR=$HOME/.dotfiles GIT_WORK_TREE=$HOME git'
  dots config core.sparseCheckout true
  dots show HEAD:.config/dotfiles/sparse-checkout > ~/.dotfiles/info/sparse-checkout
  dots checkout
  dots submodule update --init --recursive
  dots config status.showUntrackedFiles no

If `checkout` complains about existing files, move them aside first.
The `dots` alias is also defined as a function in ~/.config/zsh/.zshrc.

Then create ~/.gitconfig.local (untracked) with your git identity:

  [user]
      name = Your Name
      email = you@example.com

And, if you use pass, create the store dir with the right perms:

  mkdir -p ~/.local/share/PasswordStore && chmod 700 ~/.local/share/PasswordStore

For me: once ~/Maja has synced, link in my personal files and turn their
services on:

  cp -as ~/Maja/Projects/dotfiles-private/. ~/
  systemctl --user enable --now tasks-sync.timer pass-backup.timer phone-mount-keeper.service

Caveats
=======

  - hyprland expects Omarchy underneath (bar, menus, lock screen)
  - caps and escape are swapped, right alt is compose, natural scrolling
  - each monitor gets its own workspaces 1-10 (second monitor is 11-20)
  - git pull rebases
  - KDE files are tracked but not checked out (see ~/.config/dotfiles/sparse-checkout)
  - the weather widget needs meteobar-bin (AUR)
  - the typst letter needs a me.typ (copy me.example.typ)

Day to day
==========

  Edit any file live in $HOME, then:
      dots add <file>
      dots commit -m "..."
      dots push

  dots status   # quiet -- untracked files are hidden
  dots lg1      # graph log

Key files
=========

  ~/.zshenv .................. Shell environment
  ~/.config/zsh/.zprofile .... Environment variables, $PATH, etc.
  ~/.config/zsh/.zshrc ....... Shell config
  ~/.gitconfig ............... Git aliases (lg1/lg2); identity is in ~/.gitconfig.local
  ~/.local/bin/ .............. Helper scripts
  ~/.config/hypr/ ............ Hyprland (wayland machines)
  ~/.config/kwinrc, kde* ..... KDE / Plasma (KDE machines)
