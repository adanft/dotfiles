#!/usr/bin/env -S zsh -f
# Run with zsh -f tests/zshrc.zsh. Never download plugins or use the real home.
cd "${0:A:h:h}" || exit 1
test_home="$(mktemp -d)" || exit 1
readonly test_home
trap 'rm -rf -- "$test_home"' EXIT
export HOME="$test_home"
export ZDOTDIR="$HOME" XDG_DATA_HOME="$HOME/data" LANG=C.UTF-8
unset LC_ALL
cp .colors.sh "$HOME/" || exit 1

git() { return 1 }
fzf() { : }
zoxide() { : }
starship() { : }

# A failed bootstrap must not prevent built-in completion or aliases.
(
  source ./.zshrc 2>"$HOME/errors"
  (( $+functions[compdef] && $+aliases[ff] )) || exit 1
  [[ "$LANG" == C.UTF-8 && -z ${LC_ALL-} ]] || exit 1
  [[ "$(<"$HOME/errors")" == *"Zinit unavailable"* ]]
) || exit 1

# Simulate a cached installation on the next start.
plugin_dir="$XDG_DATA_HOME/zinit/zinit.git"
mkdir -p "$plugin_dir" || exit 1
print -r 'zinit() { calls+=("$*:${+functions[compdef]}") }' > "$plugin_dir/zinit.zsh"
calls=()
# Personal settings load after the base and before the widget plugins.
print -r 'calls+=("local:${+aliases[ff]}")' > "$HOME/.zshrc.local"
source ./.zshrc
expected=(
  'light zsh-users/zsh-completions:0'
  'cdreplay -q:1'
  'light Aloxaf/fzf-tab:1'
  'snippet OMZP::sudo:1'
  'local:1'
  'light zsh-users/zsh-autosuggestions:1'
  'light zsh-users/zsh-syntax-highlighting:1'
)
[[ "${calls[*]}" == "${expected[*]}" ]] || { print -u2 -l -- "$calls[@]"; exit 1 }
print 'Zsh startup checks passed.'
