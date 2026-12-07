<div align="center">

# AGORA

**A quiet, native macOS menu bar Pomodoro timer.**

Built with SwiftUI and AppKit · macOS 14+ · Swift 6 · Local-only · Zero dependencies

<br />

<img src="Docs/preview.png" alt="Agora timer popover" width="360" />

</div>

---

## Highlights

- **Menu bar native** — Lives in the macOS menu bar as a dockless accessory app (`LSUIElement`), showing an adaptive countdown beside the timer icon with smooth animated entrance and exit transitions.
- **Instrument-grade dial** — Circular progress arc paired with a 60-tick bezel, crisp tabular digits, and a live projected finish time (`Ends at …`).
- **Flexible Pomodoro cycles** — Configurable focus, short break, and long break durations, cycle length (`1–12` sessions), and optional auto-start sequencing.
- **Session notifications** — Native macOS notifications when a focus session or break ends, when notification permission is granted.
- **Persistent session history** — Tracks completed focus sessions, calculates daily and all-time focus totals, handles midnight rollover, and stores history locally in Application Support (`Agora/session-history.json`).
- **Five accent themes** — Switch live between Green, Coral, Purple, Blue, and Red across the dial, controls, cycle markers, and backdrop.
- **Private by design** — Everything stays on your Mac. No accounts, analytics, or network access.

## Quick Start

### Build & launch

```sh
./Scripts/run.sh
```

Builds `dist/Agora.app` and opens it in the menu bar.

### Build only

```sh
./Scripts/build-app.sh debug
# or
./Scripts/build-app.sh release
```

You can also open `Package.swift` in Xcode and run the `Agora` scheme.

## Controls & Shortcuts

| Action | Trigger |
| --- | --- |
| Open / close popover | Click the menu bar timer |
| Start, pause, or resume | `Space` or primary button |
| Close popover | `Esc` or click outside |
| View daily & total history | History button or footer card |
| Configure timer & theme | Settings button |

## Requirements

- macOS 14 or newer
- Swift 6 toolchain (Xcode 16+ or Xcode Command Line Tools)
- Apple silicon or Intel Mac
