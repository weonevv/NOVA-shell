#!/usr/bin/env bash
set -euo pipefail

# NOVA Shell: minimal desktop tools for Arch Linux.
# This script installs packages only; it does not change Niri configuration.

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
  kitty
  quickshell
  fuzzel
)

printf 'The following packages will be installed: %s\n' "${packages[*]}"
sudo pacman -S --needed -- "${packages[@]}"

printf '\nNOVA base packages are installed.\n'
printf 'Kitty: terminal emulator\nQuickshell: shell and panel framework\nFuzzel: application launcher\n'
