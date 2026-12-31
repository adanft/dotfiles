#!/usr/bin/env bash

stage_verify() {
  if [[ "$DRY_RUN" == "1" ]]; then
    log_info "Dry-run mode: skipping live post-install verification."
    log_info "Would verify key commands and service state after a real install."
    return 0
  fi

  log_info "Verifying key commands. Warnings here do not fail the installer."

  local commands=(
    Hyprland
    tuigreet
    ghostty
    alacritty
    zsh
    starship
    nvim
    wpctl
    playerctl
    yazi
    fastfetch
    less
    bat
    fzf
    eza
    zoxide
    imv
    wl-copy
    grim
    hyprpicker
    setvtrgb
    jq
  )

  local services=(NetworkManager.service greetd.service tty-colors.service)
  if is_physical_profile; then
    commands+=(bluetoothctl powerprofilesctl)
    services+=(bluetooth.service power-profiles-daemon.service)
  fi
  if [[ "$SELECTED_PROFILE" == "laptop" ]]; then
    commands+=(brightnessctl)
  fi

  local cmd
  for cmd in "${commands[@]}"; do
    if command -v "$cmd" >/dev/null 2>&1; then
      log_ok "Found command: $cmd"
    else
      log_warn "Missing command after install: $cmd"
    fi
  done

  local service
  for service in "${services[@]}"; do
    if system_service_enabled "$service"; then
      log_ok "$service is enabled."
    else
      log_warn "$service is not enabled."
    fi
  done
}
