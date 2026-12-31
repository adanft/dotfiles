#!/usr/bin/env bash

stage_services() {
  log_info "Checking system services."

  confirm_and_enable_service NetworkManager.service
  confirm_and_enable_service tty-colors.service

  # systemctl refuses to enable a second display manager and would abort the run.
  local display_manager
  display_manager="$(active_display_manager)"
  if [[ -n "$display_manager" && "$display_manager" != "greetd.service" ]]; then
    log_warn "$display_manager is the current display manager; leaving it in place."
    log_warn "To switch, run: sudo systemctl disable $display_manager && sudo systemctl enable greetd.service"
  else
    confirm_and_enable_service greetd.service
  fi

  if is_physical_profile; then
    confirm_and_enable_service power-profiles-daemon.service
    confirm_and_enable_service bluetooth.service
  else
    log_info "Skipping power-profiles-daemon.service for profile: $SELECTED_PROFILE"
    log_info "Skipping Bluetooth packages/services for profile: $SELECTED_PROFILE"
  fi
}
