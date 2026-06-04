# T0

A native macOS menu bar utility for converting between Unix epoch timestamps and human-readable dates. A fast, local alternative to [epochconverter.com](https://www.epochconverter.com/).

Built with Swift + SwiftUI. Zero third-party dependencies. Minimal memory footprint. No Dock icon.

## Features

- **Menu bar app** — always one click away, no Dock clutter
- **Live clock** — current epoch (seconds + milliseconds) ticking in real time; click either row to copy
- **Epoch → date**: paste any Unix timestamp (seconds or milliseconds — auto-detected)
- **ISO 8601 → epoch**: paste any ISO 8601 string, including timezone offsets and fractional seconds
- **Date → epoch**: type a date into the input field and get the epoch back
- **UTC + local time**: both timezones shown for every conversion
- **One-click copy** for every output value
- **Paste-on-open**: opening the popover auto-loads a valid timestamp from the clipboard
- **Global hotkey** (default `⌘⇧E`): press the shortcut while any app is in focus — T0 reads your clipboard and shows a floating panel with the conversion result
- **Configurable shortcut**: change the hotkey in Settings without restarting the app
- **Start at login**: optionally launch T0 automatically when you sign in
- **Error panel**: unparseable clipboard content shows a clear error instead of silently failing

## Requirements

- macOS 13 Ventura or later

## Building

Open `T0.xcodeproj` in Xcode 15+, select the **T0** scheme, and press **⌘R**.

No package dependencies to fetch. Code signing is set to manual / unsigned for local development.

## Usage

### Menu bar popover

Click the clock icon (↻🕐) in the menu bar to open the popover.

| Action | Result |
|---|---|
| Click epoch row in the live clock | Copies that value to clipboard |
| Type or paste an epoch number | Shows UTC, local time, and both epoch units |
| Type or paste an ISO 8601 string | Same output |
| Click any copy button | Copies that row's value |
| Click **Now** | Clears the input, returns to live clock |
| Click **⚙** | Opens Settings |

### Global hotkey

1. Copy a Unix timestamp or ISO 8601 string to your clipboard
2. Press `⌘⇧E` (or your configured shortcut) from any app
3. A floating panel appears with the conversion — press `Escape` or click the × to dismiss

### Settings

Open Settings (⚙ in the popover) and click the shortcut field. Press any key combination to record it. The new shortcut takes effect immediately.

Use the Start at Login toggle to launch T0 automatically when you sign in.

## Supported input formats

| Format | Example |
|---|---|
| Epoch seconds | `1711370400` |
| Epoch milliseconds (≥ 10 digits) | `1711370400000` |
| ISO 8601 with UTC | `2024-03-25T12:00:00Z` |
| ISO 8601 with offset | `2024-03-25T17:30:00+05:30` |
| ISO 8601 with fractional seconds | `2024-03-25T12:00:00.123Z` |
| Date only | `2024-03-25` |

## License

MIT — see [LICENSE](LICENSE).
