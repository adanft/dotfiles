#!/usr/bin/env bash

current_plymouth_theme() {
  local output theme
  output="$(plymouth-set-default-theme 2>/dev/null || true)"
  read -r theme _ <<< "$output"
  printf '%s\n' "$theme"
}

install_plymouth_theme() {
  local theme="custom" theme_changed=0 file
  log_info "Installing Plymouth theme files."
  for file in custom.plymouth custom.script logo.png spinner.png; do
    install_system_file "$REPO_ROOT/plymouth/$file" \
      "/usr/share/plymouth/themes/$theme/$file" 0644 theme_changed
  done

  if [[ "$DRY_RUN" != "1" ]] && ! command -v plymouth-set-default-theme >/dev/null 2>&1; then
    log_warn "plymouth-set-default-theme is unavailable; install the plymouth package before setting the default theme."
    return 0
  fi

  if [[ "$(current_plymouth_theme)" == "$theme" ]]; then
    log_ok "Default Plymouth theme already current: $theme"
  else
    log_info "Setting default Plymouth theme: $theme"
    run_root plymouth-set-default-theme "$theme"
    theme_changed=1
  fi

  warn_if_mkinitcpio_missing_plymouth_hook
  if (( theme_changed )); then
    regenerate_initramfs_if_confirmed
  else
    log_ok "Plymouth theme unchanged; skipping initramfs regeneration."
  fi
}

warn_if_mkinitcpio_missing_plymouth_hook() {
  local config="/etc/mkinitcpio.conf"

  if [[ "$DRY_RUN" == "1" ]]; then
    log_info "Would inspect $config for a plymouth HOOKS entry."
    return 0
  fi

  if [[ ! -r "$config" ]]; then
    log_warn "Cannot inspect $config; ensure the plymouth hook is present before expecting boot splash output."
    return 0
  fi

  local hooks_line hooks
  hooks_line="$(while IFS= read -r line; do
    [[ "$line" =~ ^[[:space:]]*HOOKS= ]] || continue
    printf '%s\n' "$line"
    break
  done < "$config")"
  hooks="${hooks_line#*=}"
  hooks="${hooks//[\(\)\"\']/ }"

  if [[ ! " $hooks " =~ [[:space:]]plymouth[[:space:]] ]]; then
    log_warn "$config HOOKS does not appear to include plymouth; theme files are installed, but boot splash may not appear."
  fi
}

regenerate_initramfs_if_confirmed() {
  if [[ "$DRY_RUN" == "1" ]]; then
    log_info "Would ask before regenerating initramfs for Plymouth changes."
    run_root mkinitcpio -P
    return 0
  fi

  if ! command -v mkinitcpio >/dev/null 2>&1; then
    log_warn "mkinitcpio is unavailable; skipping initramfs regeneration."
    return 0
  fi

  if ! confirm_prompt "Regenerate initramfs now with mkinitcpio -P for Plymouth changes?"; then
    log_warn "Skipping initramfs regeneration; run 'sudo mkinitcpio -P' later if Plymouth should apply at boot."
    return 0
  fi

  run_root mkinitcpio -P
}

stage_system_configs() {
  local unit_changed=0
  local palette=/etc/tty-colors.conf
  local legacy_palette=/usr/share/themes/tty-colors.conf
  log_info "Installing system configuration files."

  install_system_file "$REPO_ROOT/greetd/config.toml" /etc/greetd/config.toml 0644
  install_system_file "$REPO_ROOT/greetd/tuigreet.toml" /etc/tuigreet/config.toml 0644

  if [[ -f "$legacy_palette" && ! -e "$palette" ]]; then
    log_warn "The updated TTY service will use $palette. Leaving $legacy_palette untouched; review any local colors there."
  fi
  install_system_file "$REPO_ROOT/tty/tty-colors.conf" "$palette" 0644
  install_system_file "$REPO_ROOT/tty/tty-colors.service" /etc/systemd/system/tty-colors.service 0644 unit_changed
  if (( unit_changed )); then
    run_root systemctl daemon-reload
  fi

  install_plymouth_theme
}
