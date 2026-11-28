# howto -- ask Claude for a command-line answer, biased to just the command.
#
#   howto use rsync to back up a directory over ssh   ask; command lands on your prompt
#   howto -c <question>                               also copy the command to clipboard
#   HOWTO_MODEL=sonnet howto <question>               use a stronger model (default: haiku)
#
# One runnable line is queued onto your next prompt (edit the CAPS placeholders,
# then run). Short "# " notes explaining flags and variants print above it.
#
# The `noglob` alias at the bottom lets you type ( ) * ? [ ] { } in the question
# without quoting. `$foo` still expands and a bare `#` still starts a comment --
# quote the whole question if you need those literally.

unalias howto 2>/dev/null   # so re-sourcing this file doesn't clash with the alias below

_howto_prose() {
  # true if the line reads like an English sentence, not a command
  local l=$1
  [[ $l == [A-Z]* && $l == *[.:?] ]] || return 1
  [[ $l == *[A-Z_][A-Z_]* ]] && return 1                         # UPPER_SNAKE placeholder
  case $l in *[/\|]*|*-*|*'$'*|*=*|*'"'*|*'&'*) return 1 ;; esac  # shell metachars
  local -a w=(${(s: :)l}); (( ${#w} >= 6 ))
}

howto() {
  command -v claude >/dev/null || { echo "howto: claude CLI not found"; return 1; }

  local copy=false
  [[ "$1" == "-c" ]] && { copy=true; shift; }
  (( $# )) || { echo "usage: howto [-c] <what you want to do>"; return 1; }

  local model="${HOWTO_MODEL:-haiku}"
  local sys='You are a command-line assistant on Arch Linux (zsh, Wayland/Hyprland, Omarchy).

Output plain text only - no markdown, no code fences, no backticks.
Give exactly ONE runnable shell command. If the task needs several steps,
join them with && on that single line.
Then up to 4 lines starting with "# ": explain the key flags and note common
variations (extra flags, ssh/remote form, etc).

Rules:
- Never ask questions. Never write a sentence that is not a "# " line.
- Placeholders are UPPER_SNAKE_CASE (SRC_DIR, REMOTE_HOST). Never <angle brackets>.
- If it is not a shell task, reply with only "# " lines.'

  local raw
  raw="$(print -r -- "$*" | claude -p --model "$model" --system-prompt "$sys" 2>/dev/null)" \
    || { echo "howto: claude call failed"; return 1; }
  raw="${raw//$'\r'/}"

  local -a notes
  local cmd="" line
  while IFS= read -r line; do
    [[ -n "${line//[[:space:]]/}" ]] || continue
    if [[ "$line" == '#'* ]]; then
      notes+=("$line")
    elif [[ -z "$cmd" ]] && ! _howto_prose "$line"; then
      cmd="$line"
    else
      notes+=("# ${line}")   # prose or stray extra line: show it, never queue it
    fi
  done <<< "$raw"

  (( ${#notes} )) && print -u2 -rl -- "${notes[@]}"
  [[ -n "$cmd" ]] || return 0

  if $copy; then
    print -r -- "$cmd"
    command -v wl-copy >/dev/null && { print -rn -- "$cmd" | wl-copy; print -u2 -- "# copied to clipboard"; }
  elif [[ -o interactive ]]; then
    print -z -- "$cmd"
  else
    print -r -- "$cmd"
  fi
}

# Pass ( ) * ? [ ] { } in the question through without quoting.
alias howto='noglob howto'
