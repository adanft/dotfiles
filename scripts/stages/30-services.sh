#!/usr/bin/env bash

stage_services() {
  log_info "Checking system services."
  run_root systemctl daemon-reload

  confirm_and_enable_service NetworkManager.service
  confirm_and_enable_service tty-colors.service
  confirm_and_enable_service greetd.service

  if is_physical_profile; then
    confirm_and_enable_service power-profiles-daemon.service
    confirm_and_enable_service bluetooth.service
  else
    log_info "Skipping power-profiles-daemon.service for profile: $SELECTED_PROFILE"
    log_info "Skipping Bluetooth packages/services for profile: $SELECTED_PROFILE"
  fi
}
