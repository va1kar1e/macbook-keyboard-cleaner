# Macbook Keyboard Cleaner

A tiny macOS app that temporarily disables every keyboard key (including media/brightness keys) so you can wipe dust off your MacBook keyboard without typing anything. Mouse and trackpad keep working.

## Use
1. Pick a duration (30 s – 5 min) and click **Start**.
2. First run: allow it in *System Settings → Privacy & Security → Accessibility*, then click Start again.
3. Wipe the keyboard. It unlocks automatically when the timer ends, or click **Stop** with the mouse.

The power / Touch ID button cannot be blocked by software.

## Build
Requires Xcode Command Line Tools.

```bash
./build.sh
open "Macbook Keyboard Cleaner.app"
```

The app is ad-hoc signed; if Gatekeeper complains, right-click → Open.

## How it works
A `CGEventTap` swallows keyDown / keyUp / flagsChanged / system-defined events while locked. Source: `src/main.swift`. The icon is drawn by `icon/make_icon.swift`.
