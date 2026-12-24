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

This build is signed with a local certificate and is not notarized. macOS can block the first launch for that reason. If macOS says TinyTwo is damaged, delete that copy and download the zip again from the latest GitHub Release.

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
| Open the palette | Press and release `⌃⌥⌘` |

The palette is a 4×10 grid with 36 symbols. Each filled cell shows a symbol and the key that inserts it. Default symbols of the same kind sit together: superscripts, comparisons, operators, fractions, and marks. Press that key, click the cell, or move with the arrow keys and press Return. `Esc` or a click outside the palette closes it and inserts nothing. The digit row is always labelled 1 to 0. Other labels follow the active layout. If you edit a cell, that edit stays with the layout where you made it. `⌃⌥⌘` plus the key inserts the symbol currently on that cell. An empty cell has no direct shortcut.

A second 4×10 extended palette appears under the keyboard grid when at least one extended-palette cell is filled. Those cells show one character and no key. They have no shortcut. Click an extended-palette cell, or move to it with the arrow keys and press Return, to insert it. The extended palette starts empty and stays hidden until you fill a cell. Extended-palette cells stay the same on every keyboard layout.

<p align="center">
  <img src="docs/palette.png" alt="TinyTwo palette" width="640">
</p>

The palette title is Tiny Two. A small pin sits on the same row. A label under the grid says that `⌃⌥⌘ + key` inserts the matching character. When a symbol is inserted, the activated cell presses like a key. With the pin off, inserting a symbol closes the palette. With the pin on, the palette stays open so you can insert another symbol. A click outside the palette still closes it.

Left-click the menu bar icon to open the same palette. Right-click it for Settings, Launch at login, About TinyTwo, and Quit.

In Settings you can assign a shortcut to a chosen palette cell, edit or move palette cells, hide the menu bar icon, and restore the defaults. Settings also has an Extended palette accordion. It stays collapsed while every extended-palette cell is empty. Open it to fill a cell. If any cell is filled, the accordion opens. Type or paste one character into an extended-palette field. Extra characters are discarded. Drag an extended-palette field onto another to reorder it. Clear a field to remove that character. Restore defaults resets shortcuts and the keyboard palette, and keeps the extended palette. Settings shows `⌃⌥⌘` as the way to open the palette. If the icon is hidden, open TinyTwo again to get Settings back.

## How it works

TinyTwo stays in the menu bar and listens for its shortcuts. When you trigger one, it inserts the Unicode character into the app you are already using. It keeps the current keyboard layout, and it leaves the clipboard alone.

`⌃⌥⌘1` through `⌃⌥⌘0` insert `¹` through `⁰` at the caret. `⌃⌥⌘` plus another filled cell key inserts that cell's current symbol. Pressing and releasing `⌃⌥⌘` opens the palette near the caret. If the caret position is unknown, the palette opens near the mouse. The app you were using stays in front, so you can keep typing after the insertion.

## Permission

TinyTwo needs one permission. macOS uses it to let an app type into another app and read the caret. TinyTwo needs that to insert a symbol and to place the palette.

On first launch, the window calls this setting **Accessibility**. The page in System Settings uses a newer label on current macOS.

| macOS | Where to allow TinyTwo |
| --- | --- |
| 13 to 26 | **System Settings → Privacy & Security → Accessibility** |
| 27 | **System Settings → Privacy & Security → Device Control and Data Access** |

Turn on TinyTwo. If it is not in the list, add `/Applications/TinyTwo.app`. Then quit TinyTwo and open it again.

Without this permission the palette can open, but no character is inserted.

TinyTwo asks for Accessibility. Launch at login uses the standard macOS login item. TinyTwo does not store or send keystrokes. It makes no network request of its own. Opening the website from About uses the system browser.

Searching System Settings for “Accessibility” often opens VoiceOver and Zoom. That is a different page.

## Build from source

Local build steps are in [DEVELOPERS.md](DEVELOPERS.md). The script writes `TinyTwo.app` at the root of the repository. That app is not committed.

KeyboardShortcuts is vendored under `Vendor/KeyboardShortcuts` and is under the MIT license.

## Feedback

If something does not work, or if you want a change, [open an issue](https://github.com/avysel/tinytwo/issues). Bug reports and evolution requests are welcome.
