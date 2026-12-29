# ~/.profile: POSIX sh environment.
# uwsm sources this with sh when the Hyprland session starts, so everything
# here reaches every app and terminal. zsh login shells source it from
# $ZDOTDIR/.zprofile. Keep it POSIX: no zsh syntax.

# .local/bin and all subdirectories
if [ -d "$HOME/.local/bin" ]; then
  for d in $(find "$HOME/.local/bin" -type d 2>/dev/null); do
    PATH="$PATH:$d"
  done
  unset d
fi

# WSL Windows paths if in WSL
if grep -qEi "(Microsoft|WSL)" /proc/version 2>/dev/null; then
  PATH="$PATH:/mnt/c/Windows:/mnt/c/Windows/System32"
  PATH="$PATH:$(find /mnt/c/Users/*/AppData/Local/Microsoft/WindowsApps -maxdepth 1 -type d 2>/dev/null | tr '\n' ':' | sed 's/:*$//')"
  PATH="$PATH:$(find /mnt/c/Users/*/scoop/apps -maxdepth 3 -mindepth 2 -type d -regex '.*/[0-9]+\.[0-9]+\.[0-9]+$' 2>/dev/null | tr '\n' ':' | sed 's/:*$//')"
fi

# Default binaries
export TERMINAL="ghostty"
export EDITOR="nvim"
export READER="zathura"
export BROWSER="firefox"

# XDG
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"

# Personal Folders
export DOTFILES="$HOME/.local/src/dotfiles"
export ONEDRIVE="$HOME/Maja"
export MYDATA="$ONEDRIVE/_data"
export VIDEOS="$HOME/Videos"
export MUSIC="$HOME/Music"
export SCREENSHOT_DIR="$HOME/Pictures/Screenshots"

# Security and secrets
export GNUPGHOME="$XDG_DATA_HOME/gnupg"
export PASSWORD_STORE_DIR="$XDG_DATA_HOME/PasswordStore"
export PASSWORD_STORE_ENABLE_EXTENSIONS=true
export PASSWORD_STORE_EXTENSIONS_DIR="$HOME/.local/lib/password-store/extensions"
export SUDO_ASKPASS="$HOME/.local/bin/askpass"

# Go
export GOPATH="$XDG_DATA_HOME/go"

# R
export R_ENVIRON_USER="$XDG_CONFIG_HOME/R/Renviron"

# Rust
PATH="$PATH:$HOME/.cargo/bin"

# LaTeX
export TEXMFHOME="$XDG_DATA_HOME"

# Slow commands (ruby, luarocks) have their output cached here. A cache file
# is rebuilt when the program it came from is newer than the file.
# Delete the folder to rebuild everything.
_pcache="${XDG_CACHE_HOME:-$HOME/.cache}/profile"
_pcache_fresh() { [ -s "$1" ] && ! [ "$(command -v "$2")" -nt "$1" ]; }

# Ruby
if command -v ruby >/dev/null 2>&1; then
  if ! _pcache_fresh "$_pcache/gem_home" ruby; then
    mkdir -p "$_pcache"
    ruby -e 'puts Gem.user_dir' > "$_pcache/gem_home.tmp" && mv -f "$_pcache/gem_home.tmp" "$_pcache/gem_home"
  fi
  read -r GEM_HOME < "$_pcache/gem_home"
  export GEM_HOME
  mkdir -p "$GEM_HOME" 2>/dev/null
  PATH="$PATH:$(find "$GEM_HOME" -type d -name bin | tr '\n' ':' | sed 's/:*$//')"
fi

# NPM
export npm_config_prefix="$XDG_DATA_HOME/npm"
PATH="$PATH:$npm_config_prefix/bin"

# Bun
export BUN_INSTALL="$XDG_DATA_HOME/bun"
PATH="$BUN_INSTALL/bin:$PATH"

# dotnet
PATH="$HOME/.dotnet/tools:$PATH"

# luarocks
if command -v luarocks >/dev/null 2>&1; then
  if ! _pcache_fresh "$_pcache/luarocks" luarocks; then
    mkdir -p "$_pcache"
    luarocks path > "$_pcache/luarocks.tmp" && mv -f "$_pcache/luarocks.tmp" "$_pcache/luarocks"
  fi
  . "$_pcache/luarocks"
fi
unset _pcache
unset -f _pcache_fresh

export PATH

# less and man
export LESS=-R
export LESS_TERMCAP_mb="$(printf '\033[1;31m')"
export LESS_TERMCAP_md="$(printf '\033[1;36m')"
export LESS_TERMCAP_me="$(printf '\033[0m')"
export LESS_TERMCAP_so="$(printf '\033[01;44;33m')"
export LESS_TERMCAP_se="$(printf '\033[0m')"
export LESS_TERMCAP_us="$(printf '\033[1;32m')"
export LESS_TERMCAP_ue="$(printf '\033[0m')"
export LESSOPEN="| /usr/bin/highlight -O ansi %s 2>/dev/null"
export MANPAGER='nvim +Man!'

# Apps
export MOZ_USE_XINPUT2="1"
export MOZ_ENABLE_WAYLAND=0
export _JAVA_AWT_WM_NONREPARENTING=1

. "$HOME/.config/air/env.sh"
