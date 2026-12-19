#!/usr/bin/env bash
set -euo pipefail

# NOVA Shell: minimal desktop tools and runtime dependencies for Arch Linux.
# This script installs packages only; it does not change Niri configuration
# or enable/disable user services.

if [[ ! -f /etc/arch-release ]]; then
  printf 'Error: this installer currently supports Arch Linux only.\n' >&2
  exit 1
fi

if ! command -v pacman >/dev/null 2>&1; then
  printf 'Error: pacman was not found.\n' >&2
  exit 1
fi

if ! command -v sudo >/dev/null 2>&1; then
  printf 'Error: sudo is required. Install sudo and configure your user first.\n' >&2
  exit 1
fi

packages=(
  # User interface
  kitty
  quickshell
  fuzzel

  # Audio and media controls
  pipewire
  pipewire-audio
  pipewire-pulse
  wireplumber
  playerctl
)

printf 'The following packages will be installed: %s\n' "${packages[*]}"
sudo pacman -S --needed -- "${packages[@]}"

printf '\nNOVA base packages are installed.\n'
printf 'UI: Kitty, Quickshell, Fuzzel\n'
printf 'Audio: PipeWire, WirePlumber\n'
printf 'Media controls: playerctl (MPRIS)\n'
printf '\nUser services are managed by systemd user units; this script does not enable them.\n'
