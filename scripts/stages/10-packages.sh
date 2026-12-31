#!/usr/bin/env bash

stage_packages() {
  select_profile || die "Profile selection cancelled."

  # Never let a noninteractive package transaction decide an audio migration.
  local conflict
  for conflict in pulseaudio pulseaudio-alsa pipewire-media-session; do
    if pacman_installed "$conflict"; then
      die "Found $conflict. Review the migration to PipeWire and WirePlumber before running this installer. No packages changed."
    fi
  done

  log_info "Installing official Arch packages for Hyprland and basic dev tooling."

  local base_packages=(
    # Desktop and Wayland
    hyprland
    xdg-desktop-portal-hyprland
    xdg-desktop-portal-gtk
    grim
    hyprpicker
    wl-clipboard

    # Terminals
    ghostty
    alacritty

    # Shell and CLI tools
    zsh
    starship
    neovim
    fastfetch
    git
    less
    jq
    bat
    fzf
    eza
    zoxide

    # File management and image viewing
    yazi
    xdg-user-dirs
    imv

    # Audio and media controls
    wireplumber
    pipewire-pulse
    pipewire-alsa
    playerctl

    # Login, boot and console
    greetd
    greetd-tuigreet
    plymouth
    kbd

    # Networking
    networkmanager

    # Fonts
    ttf-iosevkaterm-nerd
    ttf-nerd-fonts-symbols
    noto-fonts-emoji
  )

  install_pacman_packages "${base_packages[@]}"

  if ! is_physical_profile; then
    log_info "No extra packages required for profile: $SELECTED_PROFILE"
    return 0
  fi

  # Keep Bluetooth functional without installing a graphical manager.
  local profile_packages=(bluez bluez-utils)
  if [[ "$SELECTED_PROFILE" == "laptop" ]]; then
    profile_packages+=(brightnessctl)
  fi
  profile_packages+=(power-profiles-daemon)

  install_pacman_packages "${profile_packages[@]}"
}
