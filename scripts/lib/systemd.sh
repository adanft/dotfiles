#!/usr/bin/env bash

system_service_enabled() {
  systemctl is-enabled --quiet "$1" 2>/dev/null
}

# Print the unit behind the display-manager.service alias, if one is enabled.
active_display_manager() {
  local link=/etc/systemd/system/display-manager.service
  [[ -L "$link" ]] || return 0
  basename "$(readlink "$link")"
}

confirm_and_enable_service() {
  local service="$1"

  if system_service_enabled "$service"; then
    log_ok "Service already enabled: $service"
    return 0
  fi

  if [[ "$DRY_RUN" != "1" ]] && ! confirm_prompt "Enable $service now?"; then
    log_warn "Skipping $service enablement."
    return 0
  fi

  run_root systemctl enable "$service"
}
