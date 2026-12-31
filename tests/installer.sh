#!/usr/bin/env bash
# Exercise installer decisions without writing system files or running sudo.
set -Eeuo pipefail

REPO_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"
source scripts/lib/log.sh
source scripts/lib/backup.sh
source scripts/lib/system-file.sh
source scripts/lib/systemd.sh
source scripts/lib/profile.sh
source scripts/stages/10-packages.sh
source scripts/stages/20-user-configs.sh
source scripts/stages/25-system-configs.sh
source scripts/stages/30-services.sh

DRY_RUN=0
SELECTED_PROFILE=vm
actions=()
answer=yes
active_theme=custom
disabled=""
enabled_dm=""

run_root() { actions+=("$*"); }
confirm_prompt() { actions+=("prompt"); [[ "$answer" == yes ]]; }
plymouth-set-default-theme() { printf '%s\n' "$active_theme"; }
mkinitcpio() { die "Unexpected direct mkinitcpio invocation"; }
warn_if_mkinitcpio_missing_plymouth_hook() { :; }
system_service_enabled() { [[ "$1" != "$disabled" ]]; }
active_display_manager() { printf '%s\n' "$enabled_dm"; }

expect_actions() {
  [[ "${actions[*]}" == "$*" ]] || die "Expected [$*], got [${actions[*]}]"
  actions=()
}

# Every profile needs working portals and audio, but must not replace an existing audio stack.
(
  installed=""
  pacman_installed() { [[ "$1" == "$installed" ]]; }
  install_pacman_packages() {
    [[ -z "$installed" ]] || die "Unexpected package transaction"
    actions+=("$@")
  }
  for SELECTED_PROFILE in desktop laptop vm; do
    actions=()
    stage_packages
    for pkg in xdg-desktop-portal-gtk grim wireplumber pipewire-pulse pipewire-alsa playerctl; do
      [[ " ${actions[*]} " == *" $pkg "* ]] || die "$SELECTED_PROFILE missing $pkg"
    done
  done
  for installed in pulseaudio pulseaudio-alsa pipewire-media-session; do
    if output=$(stage_packages 2>&1); then
      die "Expected the installer to stop for $installed"
    fi
    [[ "$output" == *"$installed"* ]] || die "Expected a warning about $installed"
  done
)

# Install only Fastfetch's runtime files, not the editable logo source.
(
  ensure_real_dir() { :; }
  set_default_shell_zsh() { :; }
  copy_config() {
    local path="${1#"$REPO_ROOT/"}"
    if [[ "$path" == .config/fastfetch* ]]; then
      [[ "$2" == "$HOME/$path" ]] || die "Unexpected Fastfetch destination: $2"
      actions+=("$path")
    fi
  }
  stage_user_configs
  expect_actions .config/fastfetch/config.jsonc .config/fastfetch/logo.txt
)

# Only new content should set the flag; subsequent matches must not clear it.
changed=0
mode="$(file_mode greetd/config.toml)"
install_system_file greetd/config.toml greetd/config.toml "$mode" changed
[[ "$changed" == 0 ]] || die "Matching file reported a change"
expect_actions
install_system_file greetd/config.toml greetd/tuigreet.toml 0644 changed
install_system_file greetd/config.toml greetd/config.toml "$mode" changed
[[ "$changed" == 1 ]] || die "File change was lost"
actions=()

# Simulate a fresh install, then isolated updates and unchanged reruns.
changed_file=all
palette_target=""
install_system_file() {
  if [[ "$1" == "$REPO_ROOT/tty/tty-colors.conf" ]]; then
    palette_target="$2"
  fi
  if [[ -n "${4:-}" && ( "$changed_file" == all || "${2##*/}" == "$changed_file" ) ]]; then
    printf -v "$4" '%s' 1
  fi
}

active_theme=other
stage_system_configs
[[ "$palette_target" == /etc/tty-colors.conf ]] || die "Unexpected TTY palette path: $palette_target"
grep -Fxq "ConditionPathExists=$palette_target" tty/tty-colors.service || die "Wrong TTY palette condition"
grep -Fxq "ExecStart=/usr/bin/setvtrgb $palette_target" tty/tty-colors.service || die "Wrong setvtrgb path"
mapfile -t palette < tty/tty-colors.conf
[[ "${#palette[@]}" == 16 ]] || die "Expected exactly 16 TTY colors"
for color in "${palette[@]}"; do
  [[ "$color" =~ ^#[[:xdigit:]]{6}$ ]] || die "Invalid TTY color: $color"
done
expect_actions "systemctl daemon-reload" "plymouth-set-default-theme custom" prompt "mkinitcpio -P"

changed_file=""
active_theme=custom
stage_system_configs
stage_services
expect_actions

changed_file=tty-colors.service
stage_system_configs
stage_services
expect_actions "systemctl daemon-reload"

changed_file=custom.plymouth
stage_system_configs
expect_actions prompt "mkinitcpio -P"

changed_file=""
active_theme=other
stage_system_configs
expect_actions "plymouth-set-default-theme custom" prompt "mkinitcpio -P"

active_theme=custom
answer=no
changed_file=logo.png
stage_system_configs
expect_actions prompt
changed_file=""
stage_system_configs
expect_actions

disabled=greetd.service
stage_services
expect_actions prompt
answer=yes
stage_services
expect_actions prompt "systemctl enable greetd.service"

# Another display manager must be left alone instead of aborting the run.
enabled_dm=sddm.service
output=$(stage_services 2>&1; printf 'actions=%s' "${actions[*]}")
[[ "$output" == *"sddm.service is the current display manager"*"actions=" ]] || die "Expected Greetd to be skipped"
enabled_dm=greetd.service
stage_services
expect_actions prompt "systemctl enable greetd.service"
enabled_dm=""

DRY_RUN=1
stage_system_configs
stage_services
expect_actions "systemctl enable greetd.service"
changed_file=all
stage_system_configs
expect_actions "systemctl daemon-reload" "mkinitcpio -P"
echo "Installer checks passed."
