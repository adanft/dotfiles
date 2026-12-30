# Set Unicode format, but is not necessary
export LC_ALL=en_US.UTF-8
export LANG=en_US.UTF-8

typeset -U path PATH

path=("$HOME/.local/bin" $path)
export PATH

# Disable vi mode [-e], to enable [-v], default always works Emacs mode
bindkey -v

source $HOME/.colors.sh

# Bootstrap Zinit for plugins and snippets
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

[ ! -d $ZINIT_HOME ] && mkdir -p "$(dirname $ZINIT_HOME)"
[ ! -d $ZINIT_HOME/.git ] && git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"

source "${ZINIT_HOME}/zinit.zsh"

# Add plugins in zsh
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-autosuggestions
zinit light Aloxaf/fzf-tab

# Add snippets in zsh
zinit snippet OMZP::sudo
zinit snippet OMZP::command-not-found

# Load completions
autoload -Uz compinit && compinit

zinit cdreplay -q

# Completion config
zstyle ':completion:*' menu no
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza --color=always --icons=always "$realpath"'
zstyle ':fzf-tab:*' use-fzf-default-opts yes

# History configurations
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
HISTDUP=erase

setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups

# env
export VISUAL=nvim
export EDITOR=nvim
export SUDO_PROMPT="passwd: "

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

# Set up fzf key bindings and fuzzy completion
source <(fzf --zsh)

eval "$(zoxide init zsh)"

# Starship is installed by pacman.
export STARSHIP_CONFIG="$HOME/.config/starship/starship.toml"
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi
