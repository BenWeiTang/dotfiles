alias python=python3

alias brewdir="cd /opt/homebrew/bin"
alias nvimdir="cd ~/.config/nvim"
alias v="nvim"
alias t="tmux"

alias fman="bash -c 'compgen -c' | fzf | bash -c 'xargs man'"
alias ls="eza"
alias ll="eza -l"
alias la="eza -la"

alias gs="git status -sb $@"
alias gcm="git commit -ev $@"
alias ga="git add --all $@"
alias gt="git log --graph --oneline --decorate $@"
alias gps="git push $@"
alias gpl="git pull $@"
alias gf="git fetch $@"
alias gco="git checkout $@"
alias lg='lazygit'

# Status line to show full path from home directory
PROMPT='%~ %% '

# Enable auto-completion
autoload -Uz compinit && compinit

# Case-insensitive completion
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

# Homebrew
export PATH=/opt/homebrew/bin:$PATH
alias brew-update="brew update && brew upgrade && brew autoremove"

# Mason
export PATH="~/.local/share/nvim/mason:$PATH"

# Open man page in Neovim when running the man command
export MANPAGER="nvim +Man!"

alias fp='nvim $(fzf -m --preview="bat --color=always {}")'
source <(fzf --zsh)

# Automatically list directory contents after cd, except in home
chpwd() {
  if [[ "$PWD" != "$HOME" ]]; then
    ls -la
  fi
}

