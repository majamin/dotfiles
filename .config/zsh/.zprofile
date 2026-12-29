# The environment lives in ~/.profile so that uwsm (which reads it with sh)
# and zsh login shells get the same variables.
emulate sh -c '. "$HOME/.profile"'

# Drop duplicate PATH entries when a login shell runs inside the session
typeset -U path
