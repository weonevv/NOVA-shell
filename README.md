# NOVA Shell

A custom desktop shell for Arch Linux, built around Niri and Quickshell.

## Current state

- `kitty` — terminal emulator
- `quickshell` — shell and panel framework
- `fuzzel` — application launcher
- `pipewire` + `wireplumber` — audio services
- `playerctl` — MPRIS media-player control
- `releases/nothing-shell-0.1.1.zip` — early monochrome panel prototype

The prototype's media, workspace and system indicators are visual placeholders. The clock is live.

## Install the minimal package set

On Arch Linux:

```bash
git clone https://github.com/weonevv/NOVA-shell.git
cd NOVA-shell
bash install/install-packages.sh
```

The installer uses `pacman -S --needed` and does not modify your Niri configuration or enable/disable user services. Review the script before running it.

## Audio services

PipeWire and WirePlumber are normally managed through systemd user units. Check their status with:

```bash
systemctl --user status pipewire pipewire-pulse wireplumber
```

Media players that expose MPRIS can be controlled with `playerctl`.

## Project direction

NOVA is being developed incrementally. The first milestone is a stable minimal environment; Niri integration, live media controls, system indicators and further shell components will be added later.
