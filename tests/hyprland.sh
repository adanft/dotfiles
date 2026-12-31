#!/usr/bin/env bash
# Parse the Hyprland config alone and with a desktop shell file, in a temporary directory.
set -Eeuo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
command -v Hyprland >/dev/null 2>&1 || { echo "Hyprland is not installed; skipping config checks."; exit 0; }

config_dir="$(mktemp -d)"
trap 'rm -rf -- "$config_dir"' EXIT
cp .config/hypr/hyprland.lua "$config_dir/"

expect_result() {
  local output
  output="$(Hyprland --verify-config --config "$config_dir/hyprland.lua" 2>&1 || true)"
  [[ "$output" == *"$1"* ]] || { printf 'Expected "%s" in:\n%s\n' "$1" "$output" >&2; exit 1; }
}

# The base must work without a desktop shell.
expect_result "config ok"

# A shell can start itself, add keybinds and replace base ones.
cat > "$config_dir/shell.lua" <<'LUA'
hl.on("hyprland.start", function()
  hl.exec_cmd("true")
end)
hl.unbind("XF86AudioRaiseVolume")
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("true"))
hl.bind("SUPER + D", hl.dsp.exec_cmd("true"))
LUA
expect_result "config ok"

# Errors must be reported instead of being silently ignored.
echo 'error("broken shell file")' > "$config_dir/shell.lua"
expect_result "broken shell file"
echo "Hyprland config checks passed."
