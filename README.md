# Macbook Keyboard Cleaner

A tiny macOS app that temporarily disables every keyboard key (including media/brightness keys) so you can wipe dust off your MacBook keyboard without typing anything. Mouse and trackpad keep working.

## Use
1. Pick a duration (30 s – 5 min) and click **Start**.
2. First run: allow it in *System Settings → Privacy & Security → Accessibility*, then click Start again.
3. Wipe the keyboard. It unlocks automatically when the timer ends, or click **Stop** with the mouse.

The power / Touch ID button cannot be blocked by software.

## Download
Grab `Macbook-Keyboard-Cleaner.zip` from the [Releases](../../releases) page, unzip, and right-click → Open the first time (the app is ad-hoc signed, not notarized).

## Build
Requires Xcode Command Line Tools. Produces a universal (Apple Silicon + Intel) app.

```bash
./build.sh
open "Macbook Keyboard Cleaner.app"
```

The app is ad-hoc signed; if Gatekeeper complains, right-click → Open.

## How it works
A `CGEventTap` swallows keyDown / keyUp / flagsChanged / system-defined events while locked. Source: `src/main.swift`. The icon is drawn by `icon/make_icon.swift`.

## Releases
Pushing a tag like `v1.0.0` makes GitHub Actions build the app and attach the zip to a Release. Every push to `main` also uploads the build as a workflow artifact.

```bash
git tag v1.0.0 && git push origin v1.0.0
```

## License
MIT — see [LICENSE](LICENSE).
