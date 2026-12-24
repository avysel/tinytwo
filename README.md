# TinyTwo

<p align="center">
  <img src="docs/logo.png" alt="TinyTwo logo" width="160">
</p>

TinyTwo is a menu bar app for Mac. It inserts `¹` through `⁰` and other missing symbols from a small palette. The palette follows the active keyboard layout. The interface is in English.

Some keyboard layouts have no `²` key, and other symbols such as `³`, `×`, `½`, or `→` are missing or slow to type. The character viewer works, but it interrupts writing. TinyTwo inserts those symbols and leaves the active layout unchanged.

Website: [https://avysel.github.io/tinytwo/](https://avysel.github.io/tinytwo/)

## Get the app

Download `TinyTwo-X.Y.Z.zip` from the [GitHub Releases](https://github.com/avysel/tinytwo/releases). Unpack it and copy `TinyTwo.app`.

1. Put `TinyTwo.app` in `/Applications`.
2. Open it. If macOS blocks the launch, close the alert, then open **System Settings → Privacy & Security**, scroll to Security, and click **Open Anyway**. Confirm with your login password, then open TinyTwo again. **Open Anyway** appears after a blocked launch and stays available for about an hour. If it is missing, try opening TinyTwo again.
3. A first-launch window asks for the permission described below.
4. TinyTwo has no Dock icon. Look for the small `²` key in the menu bar.

Requirements: macOS 13 or later, Apple Silicon.

macOS can block TinyTwo the first time you open it. Follow the steps above. If macOS says TinyTwo is damaged, delete that copy and download the zip again from the latest GitHub Release.

## Use

| Action | Default shortcut |
| --- | --- |
| Insert `¹` | `⌃⌥⌘1` |
| Insert `²` | `⌃⌥⌘2` |
| Insert `³` | `⌃⌥⌘3` |
| Insert `⁴` | `⌃⌥⌘4` |
| Insert `⁵` | `⌃⌥⌘5` |
| Insert `⁶` | `⌃⌥⌘6` |
| Insert `⁷` | `⌃⌥⌘7` |
| Insert `⁸` | `⌃⌥⌘8` |
| Insert `⁹` | `⌃⌥⌘9` |
| Insert `⁰` | `⌃⌥⌘0` |
| Insert another filled cell | `⌃⌥⌘` plus the key shown on that cell |
| Open the palette | Press `⌃⌥⌘` |

The palette is a grid of symbols. Each filled cell shows a symbol and the key that inserts it. Press that key, click the cell, or use the arrow keys and Return. `Esc` or a click outside closes the palette. Labels follow the active keyboard layout. An empty cell has no shortcut.

If you fill an extended-palette cell in Settings, a second grid appears under the first. Those cells have no shortcut: click one, or select it and press Return. They stay the same on every keyboard layout.

<p align="center">
  <img src="docs/palette.png" alt="TinyTwo palette" width="640">
</p>

With the pin off, inserting a symbol closes the palette. With the pin on, the palette stays open. A click outside still closes it.

Left-click the menu bar icon to open the same palette. Right-click it for Settings, Launch at login, About TinyTwo, and Quit.

In Settings you can change a cell shortcut, edit or move palette cells, hide the menu bar icon, and restore the defaults. The Extended palette holds extra characters, one per cell. Restore defaults resets shortcuts and the keyboard palette, and keeps the extended palette. If the icon is hidden, open TinyTwo again to get Settings back.

## How it works

TinyTwo inserts the character into the app you are already using, without changing the keyboard layout or the clipboard.

Press `⌃⌥⌘` to open the palette near the caret, or near the mouse if TinyTwo cannot see the caret. After insertion, you can keep typing in the same app.

## Permission

TinyTwo needs one permission. macOS uses it to let an app type into another app and read the caret. TinyTwo needs that to insert a symbol and to place the palette.

On first launch, the window calls this setting **Accessibility**. The page in System Settings uses a newer label on current macOS.

| macOS | Where to allow TinyTwo |
| --- | --- |
| 13 to 26 | **System Settings → Privacy & Security → Accessibility** |
| 27 | **System Settings → Privacy & Security → Device Control and Data Access** |

Turn on TinyTwo. If it is not in the list, add `/Applications/TinyTwo.app`. Then quit TinyTwo and open it again.

Without this permission the palette can open, but no character is inserted.

TinyTwo asks for Accessibility. It does not record keystrokes, and it does not connect to the internet.

Searching System Settings for “Accessibility” often opens VoiceOver and Zoom. That is a different page.

## Build from source

Local build steps are in [DEVELOPERS.md](DEVELOPERS.md). The script writes `TinyTwo.app` at the root of the repository. That app is not committed.

KeyboardShortcuts is vendored under `Vendor/KeyboardShortcuts` and is under the MIT license.

## Feedback

If something does not work, or if you want a change, [open an issue](https://github.com/avysel/tinytwo/issues). Bug reports and evolution requests are welcome.
