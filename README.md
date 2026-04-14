# KeyReclaimer

A ~50 line Swift daemon that prevents apps from hijacking `Cmd+Shift+.` and `Cmd+.` on macOS.

## What it does

Installs a `CGEventTap` at the **head** of the session event tap list (`headInsertEventTap`), which means it processes keyboard events _before_ any other app's event tap. It passes `Cmd+Shift+.` and `Cmd+.` through to the OS untouched, effectively blocking downstream apps from swallowing them.

## Install

```bash
chmod +x install.sh
./install.sh install
```

Then grant Accessibility permission when prompted (System Settings → Privacy & Security → Accessibility).

## Uninstall

```bash
./install.sh uninstall
```

Clean removal — deletes the binary, launch agent, and log file.

## Check status

```bash
./install.sh status
```

## How it works

- **No dependencies** — pure Swift, compiles with `swiftc`
- **~50 lines** of actual logic
- **LaunchAgent** keeps it running across reboots
- **Zero data collection** — it only looks at keycodes and modifier flags, passes everything through
- Uses `cgSessionEventTap` + `headInsertEventTap` to win the event tap priority race

## Files

- `KeyReclaimer.swift` — the daemon source
- `com.amar.keyreclaimer.plist` — LaunchAgent config
- `install.sh` — install/uninstall/status script
