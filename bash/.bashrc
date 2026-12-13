# ~/.bashrc (Fedora)

# Source global definitions
if [ -f /etc/bashrc ]; then
  . /etc/bashrc
fi

# History
HISTCONTROL=ignoreboth
HISTSIZE=5000
HISTFILESIZE=10000
shopt -s histappend

# Vi mode
set -o vi

# Shared aliases
if [ -f "$HOME/.zsh_aliases" ]; then
  source "$HOME/.zsh_aliases"
fi
