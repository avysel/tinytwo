# PRD: TinyTwo

22 December 2026

TinyTwo is a small menu bar app for Mac. It inserts ² with a single shortcut, and 36 symbols that are missing or hard to reach in two gestures, in any app, on the active keyboard layout. The interface is in English.

## Problem and objective

The Mac “French” layout has no ² key, while PC AZERTY does. Other symbols are also missing (³ × ½ →) or require combinations that are hard to memorize (≠ ≥ √).

The inconvenience is long-standing and still present: it appears on the [MacGeneration forums](https://forums.macg.co/mac-os-x/exposant-133136.html) as well as in the [Apple community](https://communities.apple.com/fr/thread/256231271), under macOS 26.2.

**Objective:** type ² without leaving the keyboard, without switching layout, and without opening a search window.

**Audience:** anyone who writes in French on a Mac AZERTY keyboard and often uses a few symbols, always the same ones.

| Existing solution | What is missing |
| --- | --- |
| macOS character viewer | You have to open a window and search |
| “French - PC” layout | The keys no longer match what is printed on them |
| [PopChar](https://ergonis.com/en/popchar/) | Full table, paid, too large for a few symbols |
| [Espanso](https://github.com/espanso/espanso) | Settings live in YAML files |
| [Ukelele](https://software.sil.org/ukelele/) | You have to build your own layout |

TinyTwo stands out for speed and the lack of configuration, not for the number of characters.

## Scope

### Version 1

- Direct shortcuts for ² and ³
- Palette of 36 symbols that are missing from the keyboard or hard to reach, by keyboard or mouse
- Menu bar icon
- Customizable shortcuts and cells
- Launch at login

### Later, if the need is confirmed

- Multiple palettes (mathematics, typography, currencies)
- Settings sync across several Macs

### Out of scope

- Common letters and punctuation: the starting palette contains only hard-to-reach characters, including π, µ, Δ, Ø and •
- A table of every Unicode character, search by drawing, font comparison
- Abbreviation replacement while typing
- Superscript formatting: the app inserts the ² character; it does not change the text style

## Flows and palette

The most frequent symbol is typed in one gesture; the others take two.

1. **Direct:** ⌃⌥2 inserts ² at the caret position.
2. **Palette:** ⌃⌥S opens the grid near the caret, then one key inserts the symbol and closes the grid.
3. **Mouse:** a click on the icon opens the same grid under the menu bar, then a click inserts the symbol.

The grid uses the 40 main keys of the keyboard, in 4 rows of 10: the position on screen indicates the key to press. The physical key codes, left to right, are 18 19 20 21 23 22 26 28 25 29, then 12 13 14 15 17 16 32 34 31 35, then 0 1 2 3 5 4 38 40 37 41, then 6 7 8 9 11 45 46 43 47 44. Key codes 10 and 50 have no role.

On every layout, ¹ through ⁰ stay on the digit row, ↑ on 13, ← on 0, ↓ on 1, → on 2, ≈ on 12, ≤ on 6, ÷ on 47, and ± on 44. Each other symbol goes on the key that types its letter, then on its AZERTY reference key, then on the first free cell. On French AZERTY the result is the table below.

Each cell shows the character that key actually types, in uppercase if it is a letter. The top row always shows 1 to 0. If the layout changes, the grid and labels update without relaunching the app.

In this table, the bold symbol is inserted; the key in parentheses is the one to press. A dash indicates an empty cell, hidden until a symbol is placed there.

| Row | | | | | | | | | | |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Digits | **¹** (1) | **²** (2) | **³** (3) | **⁴** (4) | **⁵** (5) | **⁶** (6) | **⁷** (7) | **⁸** (8) | **⁹** (9) | **⁰** (0) |
| Top | **≈** (A) | **↑** (Z) | **≠** (E) | **√** (R) | **Δ** (T) | – | **⁻** (U) | **∞** (I) | **Ø** (O) | **π** (P) |
| Middle | **←** (Q) | **↓** (S) | **→** (D) | **¼** (F) | **≥** (G) | **½** (H) | **¾** (J) | **‰** (K) | – | **µ** (M) |
| Bottom | **≤** (W) | **×** (X) | **₂** (C) | **✓** (V) | **•** (B) | **✗** (N) | – | – | **÷** (:) | **±** (=) |

**Memory cues**

- Digits: the superscript of the same digit. U: the minus superscript, to write 10⁻³
- Z, Q, S, D: the arrows, arranged like movement keys in games
- F, H, J: ¼, ½, ¾ in order (F as in fraction, H as in *half*)
- A: approximately. E: slashed equals. R: root. T: triangle. I: infinity. O: slashed O. P: pi
- G: greater than or equal. W: neighbor of the < key. K: kilo, for per mille. M: micro
- X: cross. C: CO₂. V: the shape of the check. B: *bullet*. N: no. Colon: division. Equals: plus or minus

### Usage rules

- While the layout stays the same, the cell order does not change on its own.
- Each cell displays its key.
- Digits are typed without Shift.
- A key is accepted even if ⌃ or ⌥ is still held.
- Arrow keys move the selection, Return inserts, and Esc or a click outside closes the grid without inserting anything.
- Edited cells are stored per layout.

### Icon

Left click opens the palette; right click opens a menu (Settings, Launch at login, Quit). If the icon is hidden, relaunching the app opens Settings.

## Shortcuts and customization

Shortcuts work from installation and all remain editable, including the one that opens the palette. A shortcut the user already saved is not replaced. If ⌃⌥S is already used by another app, the user replaces it in Settings, accessible by right-clicking the icon. Settings show keys for the active layout.

| Action | Default shortcut |
| --- | --- |
| Open the palette | ⌃⌥S |
| Insert ² | ⌃⌥2 |
| Insert ³ | ⌃⌥3 |
| Insert another grid symbol | None, to be set as desired |

The ⌃⌥ family is chosen because it normally produces no character, whereas almost every combination with ⌥ alone produces one.

### Settings

- A field records the combination that is typed, with immediate effect.
- A single key or ⇧ + key is rejected, because it would block normal typing.
- A conflict with a system shortcut triggers a warning.
- A Test button confirms that the shortcut does reach the app.
- Each cell of the grid can receive another character or be moved by drag and drop.
- Reset to defaults undoes all changes, after confirmation.

## Requirements

Version 1 is ready when every Must requirement passes its criterion. The numerical thresholds are proposed targets, to be confirmed on a prototype.

| No. | Requirement | Acceptance criterion | Priority |
| --- | --- | --- | --- |
| E1 | Direct insertion | ⌃⌥2 inserts ² in TextEdit, Safari, Chrome, Word, VS Code and Terminal | Must |
| E2 | Keyboard palette | The 36 assigned keys insert the correct symbol, an empty cell inserts nothing, with or without ⌃⌥ held | Must |
| E3 | Text field retained | After insertion, typing continues in the same place without a click | Must |
| E4 | Clipboard intact | Its content is identical before and after an insertion | Must |
| E5 | Fast opening | The palette appears in less than 100 ms | Must |
| E6 | Fallback position | If the caret position is unknown, the palette opens near the mouse | Must |
| E7 | Editable shortcuts, including the palette shortcut | A new shortcut replaces the old one, works without relaunching the app, and remains after a restart | Must |
| E8 | First-launch welcome | A screen explains the Accessibility permission and opens the correct setting | Secondary |
| E9 | Privacy | No keystroke recorded, no network connection | Must |
| E10 | Mouse palette | A click on the icon then on a cell inserts into the app used just before | Must |
| E11 | Editable cells | A modified or moved cell is kept after a restart | Important |
| E12 | Accessibility | Each cell is announced by VoiceOver, and contrast follows the system settings | Secondary |
| E13 | Hideable icon | The app remains usable and its settings accessible without the icon | Secondary |

## Technical choices

The app is native, in Swift, for macOS 13 and later. These choices remain to be validated on a prototype.

| Need | Choice | Reason |
| --- | --- | --- |
| Icon | `NSStatusItem` | Distinguishes left click from right click |
| Palette | Non-activating `NSPanel` | The current app keeps the foreground |
| Settings | SwiftUI | Short interface to write |
| Shortcuts | `KeyboardShortcuts` library | Recording, saving, and system conflicts already handled |
| Insertion | `CGEvent` with a Unicode character | Does not use the clipboard |
| Caret position | Accessibility API | Same permission as insertion |
| Login | `SMAppService` | Mechanism provided by macOS 13 and later |

**Permission:** the app requests only Accessibility. The signature must remain stable, otherwise macOS may ask for the permission again after an update.

## Risks

The main technical risk is insertion into apps that handle the keyboard in their own way. The first prototype must therefore test E1, E3 and E6 before any interface work.

| Risk | Planned response |
| --- | --- |
| An app ignores the simulated character | Identify it from the prototype and document the exception |
| The @ key has a different code on some external keyboards | Editable shortcut; ⌃⌥2 is not affected |
| ⌃⌥ is already used by VoiceOver or a window manager | Test button and editable shortcut |
| ⁴ to ⁹ do not have the same size as ² and ³ in some fonts | Font limitation, to be checked in the apps used |
| Password fields may block insertion | Accepted limitation in version 1 |
