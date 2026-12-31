# Keep the session's UTF-8 locale and respect explicit LC_* overrides.
case ${LANG:l} in
  *utf-8*|*utf8*) ;;
  *) export LANG=C.UTF-8 ;;
esac

# Environment
typeset -U path PATH
path=("$HOME/.local/bin" $path)
export PATH
export VISUAL=nvim
export EDITOR=nvim
export SUDO_PROMPT="passwd: "

# Vi editing and terminal colors
bindkey -v
source "$HOME/.colors.sh"

# Add plugin completions to fpath before compinit scans it.
ZINIT_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"
if [[ ! -e "$ZINIT_HOME" ]]; then
  git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

_zinit_ready=0
if [[ -r "$ZINIT_HOME/zinit.zsh" ]] && source "$ZINIT_HOME/zinit.zsh" && (( $+functions[zinit] )); then
  _zinit_ready=1
  zinit light zsh-users/zsh-completions
else
  print -u2 "Zinit unavailable at $ZINIT_HOME; continuing without plugins."
fi

# Completion
autoload -Uz compinit && compinit

if (( _zinit_ready )); then
  zinit cdreplay -q
  zinit light Aloxaf/fzf-tab
  zinit snippet OMZP::sudo
fi

zstyle ':completion:*' menu no
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza --color=always --icons=always "$realpath"'
zstyle ':fzf-tab:*' use-fzf-default-opts yes

# History
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt SHARE_HISTORY
setopt HIST_IGNORE_SPACE
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_FIND_NO_DUPS

# Aliases
alias ls='eza --group-directories-first --icons=always'
alias cat='bat --theme="Catppuccin Mocha" -P -p'
alias catp='bat --theme="Catppuccin Mocha" -p'
alias catn='bat --theme="Catppuccin Mocha" --style=numbers'
alias ll="ls -l"
alias la="ls -a"
alias lla="ls -la"
alias tree="ls --tree"
alias grep="grep --color=auto"
alias ff="fastfetch"

# Shell integrations
source <(fzf --zsh)
eval "$(zoxide init zsh)"

# Starship is installed by pacman.
export STARSHIP_CONFIG="$HOME/.config/starship/starship.toml"
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

# Personal settings, not managed by the dotfiles.
if [[ -r "$HOME/.zshrc.local" ]]; then
  source "$HOME/.zshrc.local"
fi

# Wrap widgets only after the other integrations have registered them.
if (( _zinit_ready )); then
  zinit light zsh-users/zsh-autosuggestions
  zinit light zsh-users/zsh-syntax-highlighting
fi
unset _zinit_ready
