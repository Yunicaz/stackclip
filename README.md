# StackClip

A lightweight macOS menu bar app that remembers everything you copy. Access your clipboard history instantly, pin what matters, and let the rest clear itself every night.

![macOS](https://img.shields.io/badge/macOS-13%2B-blue) ![Swift](https://img.shields.io/badge/Swift-6.0-orange) ![License](https://img.shields.io/badge/license-MIT-green)

---

## Features

- **Clipboard History** — automatically captures everything you copy: text, images, and file paths
- **Instant Re-copy** — click any item to copy it back to your clipboard immediately
- **Pin to Keep** — pin items you want to save; they survive the nightly auto-clear
- **Daily Auto-Clear** — unpinned items are automatically deleted at midnight (follows your Mac's local time)
- **Search** — filter your history in real time by typing in the search bar
- **Delete Individually** — hover over any item to reveal a trash icon and remove it manually
- **Menu Bar Only** — lives quietly in your menu bar, no Dock icon, no clutter
- **Supports Text, Images & File Paths** — recognizes all common clipboard content types
- **Offline & Private** — no internet connection, no accounts, no data leaves your Mac

---

## Requirements

- macOS 13 or later
- Xcode Command Line Tools

To install Command Line Tools if you don't have them:
```bash
xcode-select --install
```

---

## Installation

### Option 1 — Build from source

```bash
# Clone the repo
git clone https://github.com/Yunicaz/stackclip.git
cd stackclip

# Build and launch
make run
```

### Option 2 — Build only (no auto-launch)

```bash
make build
# App bundle is created at .build/StackClip.app
```

### Option 3 — Install to Applications folder

```bash
make install
# Copies the app to ~/Applications/
```

---

## Usage

Once running, StackClip appears as a clipboard icon in your menu bar.

| Action | How |
|---|---|
| Open history | Click the menu bar icon |
| Re-copy an item | Click the item |
| Search history | Type in the search bar at the top |
| Pin an item | Hover over it → click the 📌 pin icon |
| Unpin an item | Hover over it → click the pin icon again |
| Delete an item | Hover over it → click the 🗑 trash icon |
| Clear all unpinned | Click **清除未固定** at the bottom |
| Quit | Click **退出** at the bottom |

---

## Auto-Start on Login

To have StackClip launch automatically when you log in:

1. Open **System Settings → General → Login Items & Extensions**
2. Click **+** and select `StackClip.app`

---

## How It Works

StackClip polls the system clipboard (`NSPasteboard`) every 0.5 seconds. When it detects a change, it reads the new content and prepends it to your local history. History is saved to `UserDefaults` so it persists across restarts. The nightly cleanup runs as a scheduled timer that fires at the next local midnight and repeats every 24 hours.

No background services, no daemons, no internet.

---

## Build Commands

| Command | Description |
|---|---|
| `make build` | Compile and create the app bundle |
| `make run` | Build and launch immediately |
| `make install` | Build and copy to `~/Applications/` |
| `make clean` | Remove the build folder |

---

## License

MIT — do whatever you want with it.
