# ── History ─────────────────────────────────────
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000

setopt HIST_IGNORE_DUPS
setopt SHARE_HISTORY
setopt AUTO_CD

# ── Completion ──────────────────────────────────
autoload -Uz compinit
compinit

# ── Tools ───────────────────────────────────────
eval "$(starship init zsh)"
eval "$(zoxide init zsh)"

# ── fzf ─────────────────────────────────────────
source <(fzf --zsh)

# ── Aliases ─────────────────────────────────────
alias ls='eza --icons=always --group-directories-first'
alias ll='eza -lah --icons=always --group-directories-first --git'
alias la='eza -a --icons=always --group-directories-first'
alias tree='eza --tree --icons=always'

alias c='clear'
alias ff='fastfetch'
alias code='"$HOME/.local/share/vscode-vibrancy/current/bin/code"'

# Git
alias gs='git status'
alias gd='git diff'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline --graph --decorate'

# NixOS
alias nrs='sudo nixos-rebuild switch --flake ~/dev/dotfiles#nixos'
alias nrt='sudo nixos-rebuild test --flake ~/dev/dotfiles#nixos'

if [[ -n $NIX_LD_LIBRARY_PATH ]]; then
    uv() {
        LD_LIBRARY_PATH="$NIX_LD_LIBRARY_PATH${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" command uv "$@"
    }
fi

# dotfiles
alias dots='cd ~/dev/dotfiles'

# Kubernetes (kubectl ships Zsh completion through Nixpkgs)
alias k='kubectl'
alias kctx='kubectx'
alias kns='kubens'

# User binaries
export PATH="$HOME/.local/bin:$PATH"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

export PATH=$PATH:/home/noobth/.spicetify

# opencode
export PATH=$PATH:/home/noobth/.opencode/bin
