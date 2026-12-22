# NOVA panel prototype

Run the prototype from the repository root:

```bash
quickshell -p panel/shell.qml
```

It draws the first top-bar layout: NOVA mark, focused Niri workspace number, and a centered 5x7 dot-matrix clock.

The workspace number is read from `niri msg -j workspaces`. When the panel is tested outside Niri, it stays on workspace 1.
