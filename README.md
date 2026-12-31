# adanft dotfiles

A clean, practical Arch Linux base built around **Hyprland**, **Zsh**, and modern terminal tooling. It works on its own for coding and navigation, and serves as a base for [any desktop shell](#using-a-desktop-shell).

## Quick start

1. Clone this repository on an Arch Linux system.
2. Preview the install first:

   ```sh
   ./install.sh --dry-run --profile laptop
   ```

3. Run the real install with the profile that matches your machine:

   ```sh
   ./install.sh --profile laptop
   ./install.sh --profile desktop
   ./install.sh --profile vm
   ```

4. Reboot or log out/in after the installer finishes.

Use `laptop` for battery/backlight support, `desktop` for a full workstation, and `vm` for a minimal virtual machine setup.

## Before you install

- This installer is for **Arch Linux only**.
- Run it as your regular user, not with `sudo ./install.sh`.
- Update the system first with `sudo pacman -Syu`. The installer does not refresh the package databases.
- The installer will ask before enabling services such as Greetd and NetworkManager.
- If `pulseaudio`, `pulseaudio-alsa` or `pipewire-media-session` is installed, the installer stops before changing packages. Review the [PipeWire migration](https://wiki.archlinux.org/title/PipeWire#Audio) first; the installer does not switch existing audio servers automatically.
- Existing files that differ from the repo version are backed up next to themselves before being replaced.
- Unknown files in existing config directories are left untouched.
- No graphical PolicyKit authentication agent is installed; graphical applications cannot request credentials through a desktop prompt unless your desktop shell provides one.

## Screenshots

| Terminal | Tuigreet |
| --- | --- |
| ![Terminal preview](docs/images/terminal.png) | ![Tuigreet preview](docs/images/tuigreet.png) |

![Plymouth preview](docs/images/plymouth.png)

## What this setup includes

| Area | Tools/configs |
| --- | --- |
| Window manager | Hyprland Lua config, portable monitor defaults, workspace rules, keybindings. |
| Shell | Zsh, Starship, Zinit bootstrap, `$HOME/.local/bin` in PATH. |
| Terminal workflow | Ghostty (primary), Alacritty (secondary), Yazi, Fastfetch. |
| Login/boot visuals | Greetd/Tuigreet and Plymouth custom theme. |
| Clipboard and images | wl-clipboard, Hyprpicker, IMV. |
| Networking | NetworkManager. |

## Why this is a good base

- **Minimal and focused**: it provides the core environment without imposing optional desktop components.
- **Profile-aware**: laptops, desktops, and VMs get different power and service behavior.
- **Safe install model**: existing files are backed up before replacement; unknown files are not deleted.
- **Reviewable structure**: the installer is split into small stages under `scripts/stages/` and shared helpers under `scripts/lib/`.

## Requirements

- Arch Linux.
- A user account with `sudo` access.
- Internet access for package installation and first Zsh plugin bootstrap.

The installer provides the Nerd Fonts and an emoji font. It does not install or select GTK, icon or cursor themes.

## Install

Run the installer from the repository root:

```sh
./install.sh
```

Preview the install without changing the machine:

```sh
./install.sh --dry-run
```

Avoid the interactive profile prompt by passing a profile explicitly:

```sh
./install.sh --profile laptop
./install.sh --profile desktop
./install.sh --profile vm
./install.sh --dry-run --profile vm
```

The installer must be run as your regular user, not as root. Privileged actions use `sudo` internally.

## Install safety model

| Case | Behavior |
| --- | --- |
| Destination directory already exists | Reuse it. |
| Destination directory does not exist | Create it with `mkdir -p`. |
| A file blocks a required directory path | Stop with a clear error. |
| Destination file already matches the repo file | Do nothing. |
| Destination file differs | Move the existing file to a backup next to itself, then copy the repo file. |
| Unknown files in existing directories | Leave them untouched. |
| Cleanup of unknown files | Not performed. The installer does not claim ownership of unknown files. |

Backup example:

```text
~/.config/hypr/hyprland.lua
~/.config/hypr/hyprland.backup.20260516-073726-753657909.lua
```

## Profiles

All profiles install the shared Hyprland desktop base. The differences are only where the machine type needs different behavior.

| Area | Desktop | Laptop | VM |
| --- | --- | --- | --- |
| Extra packages | `bluez`, `bluez-utils`, `power-profiles-daemon` | `bluez`, `bluez-utils`, `brightnessctl`, `power-profiles-daemon` | None |
| Services | NetworkManager, tty-colors, greetd, power profiles, Bluetooth | NetworkManager, tty-colors, greetd, power profiles, Bluetooth | NetworkManager, tty-colors, greetd |

The VM profile is intentionally conservative: no Bluetooth, power profiles, or backlight tooling.

## Packages installed by the installer

### Shared packages

```text
hyprland xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
grim hyprpicker wl-clipboard
ghostty alacritty
zsh starship neovim fastfetch git less jq bat fzf eza zoxide
yazi xdg-user-dirs imv
wireplumber pipewire-pulse pipewire-alsa playerctl
greetd greetd-tuigreet plymouth kbd
networkmanager
ttf-iosevkaterm-nerd ttf-nerd-fonts-symbols noto-fonts-emoji
```

### Desktop portals

The Hyprland portal handles screen sharing and screenshots, and needs `grim` for the latter. It has no file chooser, so `xdg-desktop-portal-gtk` provides one for Flatpak and other portal-aware applications.

### Profile packages

| Profile | Extra packages |
| --- | --- |
| `desktop` | `bluez`, `bluez-utils`, `power-profiles-daemon` |
| `laptop` | `bluez`, `bluez-utils`, `brightnessctl`, `power-profiles-daemon` |
| `vm` | None |

Desktop and laptop profiles provide the BlueZ daemon and `bluetoothctl` command without installing a graphical Bluetooth manager.

### Audio

All profiles use WirePlumber for device management and `wpctl` for volume and mute keys. `pipewire-pulse` and `pipewire-alsa` pull in `pipewire-audio` and route PulseAudio and ALSA clients through PipeWire. Hardware-specific firmware such as `sof-firmware` and JACK support are optional.

After logging in, check audio devices with `wpctl status`. Open an MPRIS-compatible player and run `playerctl --list-all` to check whether the playback keys can control it.

## What gets copied

| Source | Destination |
| --- | --- |
| `.config/ghostty` | `~/.config/ghostty` |
| `.config/alacritty` | `~/.config/alacritty` |
| `.config/starship` | `~/.config/starship` |
| `.config/fastfetch/{config.jsonc,logo.txt}` | `~/.config/fastfetch/` |
| `.config/hypr/{hyprland.lua,scripts}` | `~/.config/hypr/` |
| `.zshrc` | `~/.zshrc` |
| `.colors.sh` | `~/.colors.sh` |
| `Wallpapers` | `~/Wallpapers` |

Fastfetch uses `logo.txt` for display. The installer skips the editable `logo-source.txt` and leaves existing local copies untouched.

Hyprland uses the session's XDG defaults. Alacritty selects its own terminal type and display scaling. The editor-only `.luarc.json` stays in the repository; existing local copies are left alone.

## System files and services

The installer also handles:

Greetd is the login manager, Tuigreet is the text-based login screen, and Plymouth is the boot splash shown while the system starts.

| Source | Destination |
| --- | --- |
| `greetd/config.toml` | `/etc/greetd/config.toml` |
| `greetd/tuigreet.toml` | `/etc/tuigreet/config.toml` |
| `tty/tty-colors.conf` | `/etc/tty-colors.conf` |
| `tty/tty-colors.service` | `/etc/systemd/system/tty-colors.service` |
| `plymouth/custom.plymouth` | `/usr/share/plymouth/themes/custom/custom.plymouth` |
| `plymouth/custom.script` | `/usr/share/plymouth/themes/custom/custom.script` |
| `plymouth/logo.png` | `/usr/share/plymouth/themes/custom/logo.png` |
| `plymouth/spinner.png` | `/usr/share/plymouth/themes/custom/spinner.png` |

The installer reloads systemd only when it installs or updates `tty-colors.service`. It skips already enabled services and asks before enabling the others:

| Service | Profiles |
| --- | --- |
| `NetworkManager.service` | all profiles |
| `tty-colors.service` | all profiles |
| `greetd.service` | all profiles |
| `power-profiles-daemon.service` | desktop, laptop |
| `bluetooth.service` | desktop, laptop |

If another display manager such as SDDM is already enabled, the installer leaves it in place, skips Greetd and prints the commands to switch.

The installer selects the custom Plymouth theme and checks `/etc/mkinitcpio.conf` for the `plymouth` hook. Only changes to the selected theme or its files trigger a prompt to rebuild the initramfs:

```sh
sudo mkinitcpio -P
```

If you defer the rebuild or it fails, run the command manually when ready. An unchanged rerun will not prompt again.

If your system uses Dracut instead, the installer still copies the Plymouth theme files, but the splash setup is manual. You can skip this if you do not want a boot/shutdown splash.

## TTY colors and Plymouth

The installer copies the TTY palette to `/etc/tty-colors.conf` and offers to enable `tty-colors.service`. The service applies the palette with `setvtrgb` after Plymouth exits and before Greetd starts, so Tuigreet inherits the console colors without bootloader-specific configuration. The palette contains exactly 16 `#RRGGBB` lines in ANSI order (0–15).

On upgrades, the installer leaves `/usr/share/themes/tty-colors.conf` untouched. The updated service reads only `/etc/tty-colors.conf`. If you customized the old palette, transfer those changes to `tty/tty-colors.conf` in the repository before reinstalling.

For Plymouth, make sure your initramfs includes Plymouth support.

On Arch with `mkinitcpio`, that means adding `plymouth` to `HOOKS` in `/etc/mkinitcpio.conf`, then running:

```sh
sudo mkinitcpio -P
```

On any setup using Dracut, create a Plymouth Dracut config file:

```sh
sudoedit /etc/dracut.conf.d/plymouth.conf
```

Add:

```conf
add_dracutmodules+=" plymouth "
```

Then enable the splash in your bootloader kernel options. The exact file depends on your bootloader. For example, on systemd-boot, edit the entry under `/boot/loader/entries/*.conf` and append `splash` to the `options` line:

```text
options root=... rw quiet splash
```

Finally select the copied theme and rebuild the Dracut initramfs:

```sh
sudo plymouth-set-default-theme custom
sudo dracut-rebuild
```

If `dracut-rebuild` is not available, use:

```sh
sudo dracut --regenerate-all --force
```

Do not use `plymouth-set-default-theme -R` on Dracut systems if it tries to call `mkinitcpio`.

## Hyprland keybindings

Main modifier: `SUPER`.

| Keybinding | Action |
| --- | --- |
| `SUPER + Return` | Open Ghostty. |
| `SUPER + Shift + Return` | Open Alacritty. |
| `SUPER + Q` | Close focused window. |
| `SUPER + Shift + E` | Exit Hyprland and end the session. |
| `SUPER + F` | Toggle fullscreen. |
| `SUPER + Space` | Toggle floating mode. |
| `SUPER + P` | Toggle pseudo tiling. |
| `SUPER + J` | Toggle split direction. |
| `SUPER + Tab` | Run layout toggle script. |
| `SUPER + Shift + P` | Open Hyprpicker color picker. |
| `SUPER + Left/Right/Up/Down` | Focus window in that direction. |
| `SUPER + 1..9` | Switch to workspace 1..9. |
| `SUPER + Shift + 1..9` | Move focused window to workspace 1..9. |
| `SUPER + Ctrl + Left/Right` | Focus previous/next workspace using helper script. |
| `SUPER + Ctrl + Shift + Left/Right` | Move focused window to previous/next workspace using helper script. |
| `SUPER + S` | Toggle special workspace `magic`. |
| `SUPER + Shift + S` | Move focused window to special workspace `magic`. |
| `SUPER + Mouse wheel` | Switch workspaces. |
| `SUPER + Left mouse drag` | Move window. |
| `SUPER + Right mouse drag` | Resize window. |
| `SUPER + Ctrl + Left mouse drag` | Resize window. |
| `XF86AudioRaiseVolume` | Increase volume with `wpctl`. |
| `XF86AudioLowerVolume` | Decrease volume with `wpctl`. |
| `XF86AudioMute` | Toggle output mute. |
| `XF86AudioMicMute` | Toggle microphone mute. |
| `XF86MonBrightnessUp` | Increase brightness with `brightnessctl` (laptop profile). |
| `XF86MonBrightnessDown` | Decrease brightness with `brightnessctl` (laptop profile). |
| `XF86AudioNext` | Next media item with `playerctl`. |
| `XF86AudioPause` | Play/pause media with `playerctl`. |
| `XF86AudioPlay` | Play/pause media with `playerctl`. |
| `XF86AudioPrev` | Previous media item with `playerctl`. |

The previous/next workspace helpers cycle through numeric workspaces assigned to the active monitor. With the portable monitor configuration, they fall back to cycling through all numeric workspaces.

`SUPER + D`, `SUPER + E`, `SUPER + T`, `SUPER + B`, `SUPER + L`, `SUPER + X` and `Print` are left free for a desktop shell.

## Using a desktop shell

The base has no bar, launcher, notifications, lock screen or wallpaper. Those belong to a desktop shell such as Rhyven, Noctalia or DankMaterialShell, installed separately by following its own instructions.

To connect one, create `~/.config/hypr/shell.lua`. `hyprland.lua` loads it last when it exists, and the installer never creates, changes or removes it. If the file has an error, Hyprland reports it and keeps the base configuration.

Rhyven:

```lua
hl.on("hyprland.start", function()
  hl.exec_cmd("rhyven")
  hl.exec_cmd("rhyven polkit")
end)

hl.bind("SUPER + D", hl.dsp.exec_cmd("rhyven launcher"))
hl.bind("SUPER + E", hl.dsp.exec_cmd("rhyven files"))
hl.bind("SUPER + T", hl.dsp.exec_cmd("rhyven theme"))
hl.bind("SUPER + B", hl.dsp.exec_cmd("rhyven wallpaper"))
hl.bind("SUPER + X", hl.dsp.exec_cmd("rhyven powermenu"))
hl.bind("Print", hl.dsp.exec_cmd("rhyven screenshot"))
```

`rhyven polkit` is its authentication agent, which lets graphical applications ask for your password. Run only one agent per session.

Noctalia:

```lua
hl.on("hyprland.start", function()
  hl.exec_cmd("noctalia")
end)

hl.bind("SUPER + D", hl.dsp.exec_cmd("noctalia msg panel-toggle launcher"))
```

Log out and back in after adding the file, because `hyprland.start` only runs when the session starts. To replace a base keybinding, call `hl.unbind` first, for example `hl.unbind("XF86AudioRaiseVolume")`; otherwise both actions run.

Personal cursor and GTK themes can go in the same file, once installed:

```lua
hl.env("XCURSOR_THEME", "Sweet-cursors")
hl.env("HYPRCURSOR_THEME", "Sweet-cursors")
```

Avoid setting `GTK_THEME` there: it overrides the theme chosen by the shell.

## Hyprland monitor layout

The default monitor rule is portable:

```lua
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "1" })
```

That works well for laptops, VMs, and changing monitor setups. A fixed three-monitor example is kept commented in `.config/hypr/hyprland.lua`; enable and edit it only when you know your real output names from:

```sh
hyprctl monitors
```

When the NVIDIA kernel module is present, Hyprland also exports `LIBVA_DRIVER_NAME`, `NVD_BACKEND`, and `__GLX_VENDOR_LIBRARY_NAME`. Other GPUs keep the portable defaults.

## Zsh

The installer copies `.zshrc`, attempts to set Zsh as the default shell when possible, and keeps `$HOME/.local/bin` in `PATH`.

Pacman installs Starship before the installer copies `.zshrc`. Zsh initializes it directly using `~/.config/starship/starship.toml`. If migrating manually from the Zinit version, install the `starship` package first. The installer does not delete old Zinit downloads.

Put personal paths, variables, aliases and functions in `~/.zshrc.local`. `.zshrc` loads it when it exists, and the installer never creates, changes or removes it. Move there any lines that other tools append to `~/.zshrc`, because the installer replaces that file when it differs from the repository.

First Zsh startup needs internet access to download Zinit, the completion plugins, autosuggestions, syntax highlighting and the `sudo` snippet (double Escape). If Zinit is unavailable, Zsh warns and continues with built-in completion. The shell no longer loads the `command-not-found` snippet and does not require `pkgfile`.

## Neovim

The installer installs the `neovim` binary only. It does not copy or manage a Neovim configuration.

Use your own Neovim configuration if you want one. This keeps the desktop installer focused and avoids forcing editor preferences onto the machine.

## Optional files

These stay in the repository for manual use. The installer never copies them:

| Path | Purpose |
| --- | --- |
| `.config/nvim` | Personal Neovim configuration. |
| `root` | Bash and Neovim configuration for the root user. |
| `x11` | Qtile session for X11, with Rofi, Picom and Dunst. |

Back up any existing files before copying them.

## After installation checklist

1. Reboot or log out/in if Zsh, Greetd, TTY colors, or Plymouth changes need to apply.
2. If you deferred the Plymouth rebuild or changed the boot hooks afterwards, follow the initramfs instructions above for your system.
