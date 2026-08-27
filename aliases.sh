# eza: modern ls
if command -v eza >/dev/null 2>&1; then
  alias ls='eza -lh --group-directories-first --icons=auto'
  alias lsa='ls -a'
  alias lt='eza --tree --level=2 --long --icons --git'
  alias lta='lt -a'
fi

# fzf: fuzzy file finder with bat preview
if command -v fzf >/dev/null 2>&1; then
  if fzf --bash >/dev/null 2>&1; then
    eval "$(fzf --bash)"
  else
    [[ -f /usr/share/doc/fzf/examples/completion.bash ]] &&
      source /usr/share/doc/fzf/examples/completion.bash

    [[ -f /usr/share/doc/fzf/examples/key-bindings.bash ]] &&
      source /usr/share/doc/fzf/examples/key-bindings.bash
  fi

  alias ff="fzf --preview 'bat --style=numbers --color=always {}'"
  alias eff='$EDITOR "$(ff)"'
fi

# zoxide: smarter cd
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init bash)"

  alias cd='zd'

  zd() {
    if (( $# == 0 )); then
      builtin cd "$HOME" || return
    elif [[ -d "$1" ]]; then
      builtin cd "$1" || return
    else
      if ! z "$@"; then
        echo "Error: Directory not found"
        return 1
      fi

      printf '\U000F17A9 '
      pwd
    fi
  }
fi

# Directory shortcuts
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# Tool shortcuts
alias g='git'
alias d='docker'
alias t='tmux attach || tmux new -s Work'

# Git shortcuts
alias gcm='git commit -m'
alias gcam='git commit -a -m'
alias gcad='git commit -a --amend'

# Neovim shortcut
n() {
  if [[ "$#" -eq 0 ]]; then
    command nvim .
  else
    command nvim "$@"
  fi
}

# Open files and URLs with the default application
open() {
  if command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$@" >/dev/null 2>&1 &
  else
    echo "xdg-open is not installed"
    return 1
  fi
}
