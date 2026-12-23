# tinytwo Specification

## Purpose

TinyTwo is a macOS menu bar app that inserts ² and other hard-to-reach symbols on the active keyboard layout, from direct shortcuts or a small palette, without using the clipboard.

## Requirements

### Requirement: Direct superscript shortcuts
The system SHALL insert ¹ when the user presses the direct ¹ shortcut, ² for the direct ² shortcut, ³ for the direct ³ shortcut, ⁴ for the direct ⁴ shortcut, ⁵ for the direct ⁵ shortcut, ⁶ for the direct ⁶ shortcut, ⁷ for the direct ⁷ shortcut, ⁸ for the direct ⁸ shortcut, ⁹ for the direct ⁹ shortcut, and ⁰ for the direct ⁰ shortcut. The default shortcuts SHALL be ⌃⌥1, ⌃⌥2, ⌃⌥3, ⌃⌥4, ⌃⌥5, ⌃⌥6, ⌃⌥7, ⌃⌥8, ⌃⌥9, and ⌃⌥0.

#### Scenario: Insert ² with the default shortcut
- **WHEN** a text field is focused and the user presses ⌃⌥2
- **THEN** ² is inserted at the caret

#### Scenario: Insert ³ with the default shortcut
- **WHEN** a text field is focused and the user presses ⌃⌥3
- **THEN** ³ is inserted at the caret

#### Scenario: Insert ¹ with the default shortcut
- **WHEN** a text field is focused and the user presses ⌃⌥1
- **THEN** ¹ is inserted at the caret

#### Scenario: Insert ⁴ with the default shortcut
- **WHEN** a text field is focused and the user presses ⌃⌥4
- **THEN** ⁴ is inserted at the caret

#### Scenario: Insert ⁰ with the default shortcut
- **WHEN** a text field is focused and the user presses ⌃⌥0
- **THEN** ⁰ is inserted at the caret

### Requirement: Insertion does not use the clipboard
The system SHALL insert symbols without reading or changing the clipboard contents.

#### Scenario: Clipboard stays identical
- **WHEN** the clipboard contains known text and a symbol is inserted
- **THEN** the clipboard contents are identical before and after the insertion

### Requirement: Typing continues in the same field
After an insertion, the system SHALL leave the previously focused text field focused so typing continues at the caret without an extra click.

#### Scenario: Continue typing after ²
- **WHEN** ² is inserted into a focused text field
- **THEN** the next typed characters appear in that same field at the caret

### Requirement: Direct insertion in common apps
The system SHALL insert ² from ⌃⌥2 in TextEdit, Safari, Chrome, Word, VS Code, and Terminal when those apps accept simulated Unicode input. If an app ignores the simulated character, the system SHALL leave that exception documented.

#### Scenario: TextEdit insertion
- **WHEN** TextEdit has a focused document and the user presses ⌃⌥2
- **THEN** ² appears in the document

#### Scenario: Safari insertion
- **WHEN** a Safari text field is focused and the user presses ⌃⌥2
- **THEN** ² appears in that field

#### Scenario: Chrome insertion
- **WHEN** a Chrome text field is focused and the user presses ⌃⌥2
- **THEN** ² appears in that field

#### Scenario: Word insertion
- **WHEN** Microsoft Word has a focused document and the user presses ⌃⌥2
- **THEN** ² appears in the document

#### Scenario: VS Code insertion
- **WHEN** a VS Code editor is focused and the user presses ⌃⌥2
- **THEN** ² appears in the editor

#### Scenario: Terminal insertion
- **WHEN** Terminal is focused and the user presses ⌃⌥2
- **THEN** ² appears at the Terminal prompt or input line

### Requirement: Active layout characters
The system SHALL read the character produced by each of the 40 palette key codes on the active keyboard layout, with dead keys ignored. Key codes 10 and 50 SHALL NOT be part of that grid.

#### Scenario: French AZERTY letter keys
- **WHEN** the active layout is French and the system reads the palette keys
- **THEN** key code 12 produces A, key code 0 produces Q, key code 13 produces Z, and key code 6 produces W

#### Scenario: Grid excludes unstable key codes
- **WHEN** the system reads the palette keys
- **THEN** the read set contains exactly the 40 grid key codes and contains neither 10 nor 50

### Requirement: Digit row labels stay numeric
The system SHALL label the ten digit-row keys 1, 2, 3, 4, 5, 6, 7, 8, 9, 0, even when the active layout types other characters on those keys without Shift.

#### Scenario: French digit row
- **WHEN** the active layout is French
- **THEN** the digit-row labels are 1 through 0

### Requirement: Letter labels are uppercase
When a palette key types a letter, the system SHALL show that letter in uppercase. Other readable characters SHALL be shown as typed.

#### Scenario: French letter label
- **WHEN** the active layout is French and the cell for key code 12 is shown
- **THEN** the cell label is A

### Requirement: Latin fallback when a character is unreadable
If the active layout yields no readable character for a key, the system SHALL label that key from the system ASCII-capable Latin layout.

#### Scenario: Unreadable key uses Latin fallback
- **WHEN** the active layout yields no readable character for a palette key
- **THEN** the label comes from the ASCII-capable Latin layout

### Requirement: Layout change updates the palette
When the active keyboard layout changes, the system SHALL update palette labels without relaunching the app. Default symbol positions SHALL stay the same. An input method SHALL use its underlying keyboard layout for this reading.

#### Scenario: Switch layout while running
- **WHEN** TinyTwo is running and the user switches the keyboard layout
- **THEN** the next palette opening shows the labels of the new layout and the same default symbol positions, unless that layout has saved edits

#### Scenario: Japanese or Chinese input method
- **WHEN** a Japanese or Chinese input method is active
- **THEN** palette labels use that input method's keyboard layout

### Requirement: Default grid layout
The system SHALL show a 4×10 grid matching the 40 main keys. Assigned cells SHALL display the symbol and its key for the active layout. Empty cells SHALL stay hidden until a symbol is placed there. The default assigned symbols SHALL be: ¹ ² ³ ⁴ ⁵ ⁶ ⁷ ⁸ ⁹ ⁰, ₂ ↑ ≈ ≠ ≤ ≥ × ÷ ± ⁻, ← ↓ → ¼ ½ ¾ ‰, and √ ∞ Δ π µ Ø ✓ ✗ •.

#### Scenario: Default assigned count
- **WHEN** the palette opens with default cells
- **THEN** 36 cells show a symbol and a key, and 4 cells are empty and hidden

#### Scenario: French AZERTY matches the default grid
- **WHEN** the active layout is French and the cells are the default grid
- **THEN** the symbols sit on these keys:

| Row | | | | | | | | | | |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Digits | ¹ (1) | ² (2) | ³ (3) | ⁴ (4) | ⁵ (5) | ⁶ (6) | ⁷ (7) | ⁸ (8) | ⁹ (9) | ⁰ (0) |
| Top | ₂ (A) | ↑ (Z) | ≈ (E) | ≠ (R) | ≤ (T) | ≥ (Y) | × (U) | ÷ (I) | ± (O) | ⁻ (P) |
| Middle | ← (Q) | ↓ (S) | → (D) | ¼ (F) | ½ (G) | ¾ (H) | ‰ (J) | empty | empty | empty |
| Bottom | √ (W) | ∞ (X) | Δ (C) | π (V) | µ (B) | Ø (N) | ✓ (,) | ✗ (;) | • (:) | empty |

### Requirement: Default symbols keep their keys
On every layout, the default grid SHALL place each symbol on the same physical key. Superscripts ¹ through ⁰ SHALL stay on the digit row. ↑ SHALL stay on key 13, ← on 0, ↓ on 1, and → on 2. Fractions ¼ ½ ¾ and ‰ SHALL stay on adjacent keys 3, 5, 4, and 38. Comparisons ≈ ≠ ≤ ≥ SHALL stay on adjacent keys 14, 15, 17, and 16. Operators × ÷ ± ⁻ SHALL stay on adjacent keys 32, 34, 31, and 35.

#### Scenario: Arrows stay on the same keys
- **WHEN** a default grid is built for a layout other than French
- **THEN** ↑ ← ↓ → stay on key codes 13, 0, 1, and 2

#### Scenario: Fractions stay together
- **WHEN** a default grid is built for any layout
- **THEN** ¼ ½ ¾ sit on adjacent keys, in that order

#### Scenario: Comparisons stay together
- **WHEN** a default grid is built for any layout
- **THEN** ≤ and ≥ sit on adjacent keys

### Requirement: The default grid contains each symbol once
The default grid SHALL contain each of the 36 symbols once.

#### Scenario: No symbol is lost
- **WHEN** a default grid is built for any layout
- **THEN** all 36 symbols are present and none is duplicated

### Requirement: Unmodified previous defaults migrate
If a saved grid still shows the previous default symbols for that layout, the system SHALL replace it with the new default grid. A saved grid whose symbols the user has edited SHALL stay unchanged.

#### Scenario: Previous French default is updated
- **WHEN** the saved French grid is still the previous default and TinyTwo launches
- **THEN** the palette shows the new grouped default grid

#### Scenario: Edited grid stays
- **WHEN** the user has changed a cell and TinyTwo launches
- **THEN** the saved edited grid is kept

### Requirement: Keyboard palette flow
The system SHALL open the palette with the default shortcut ⌃⌥S. After the palette is open, pressing an assigned key SHALL insert that cell's symbol. The match SHALL use the physical key code. If the pin is off, the palette SHALL close after that insertion. If the pin is on, the palette SHALL stay open. Pressing an empty cell key SHALL insert nothing. Digit keys SHALL work without Shift. A key SHALL be accepted even if ⌃ or ⌥ is still held. A key event that includes Command SHALL pass through and SHALL NOT insert a symbol.

#### Scenario: Insert from an assigned key
- **WHEN** the palette is open, the pin is off, the active layout is French, and the user presses E
- **THEN** ≈ is inserted and the palette closes

#### Scenario: Empty cell inserts nothing
- **WHEN** the palette is open, the active layout is French, and the user presses L
- **THEN** no character is inserted

#### Scenario: Keys work while modifiers remain held
- **WHEN** the palette is open and ⌃ or ⌥ is still held
- **THEN** an assigned key still inserts its symbol

#### Scenario: Command shortcut passes through
- **WHEN** the palette is open, the active layout is French, and the user presses ⌘C
- **THEN** no symbol is inserted and the Command shortcut reaches the frontmost app

### Requirement: Palette keyboard navigation
While the palette is open, arrow keys SHALL move a selection among visible cells, Return SHALL insert the selected cell, Escape SHALL close without inserting, and a click SHALL still insert. This SHALL work on every layout. An arrow key or Return that includes Command SHALL pass through and SHALL NOT move the selection or insert a symbol.

#### Scenario: Arrows and Return insert
- **WHEN** the palette is open and the user moves the selection with an arrow key, then presses Return
- **THEN** the selected cell's symbol is inserted

#### Scenario: Command arrow passes through
- **WHEN** the palette is open and the user presses Command with an arrow key
- **THEN** the selection does not move and the Command shortcut reaches the frontmost app

### Requirement: Mouse palette flow
A click on a visible palette cell SHALL insert that cell's symbol into the app that is frontmost at insertion time. If the pin is off, the palette SHALL close after that insertion. If the pin is on, the palette SHALL stay open.

#### Scenario: Click inserts into the previous app
- **WHEN** the user opens the palette from the menu bar icon and clicks a cell
- **THEN** that cell's symbol is inserted in the app used just before

#### Scenario: Pinned click follows the current app
- **WHEN** the pin is on, the palette is open, the user switches to another app, and then clicks a cell
- **THEN** that cell's symbol is inserted in the app that is frontmost at the click

### Requirement: Palette position
The system SHALL open the keyboard palette near the caret. If the caret position is unknown, the system SHALL open the palette near the mouse. The vertical placement SHALL use the primary screen height when converting that point. The system SHALL show the palette in less than 100 ms as a proposed target.

#### Scenario: Unknown caret falls back to the mouse
- **WHEN** the caret position cannot be read and the user opens the palette from the keyboard
- **THEN** the palette appears near the mouse

#### Scenario: Secondary screen above the primary screen
- **WHEN** a secondary screen extends above the primary screen and the user opens the keyboard palette
- **THEN** the palette appears near the caret or the mouse on the screen that contains that point

### Requirement: Dismiss without inserting
Escape or a click outside the palette SHALL close it without inserting a symbol. This SHALL happen whether the pin is on or off. A click on the pin SHALL NOT count as an outside click.

#### Scenario: Escape cancels
- **WHEN** the palette is open and the user presses Escape
- **THEN** the palette closes and no symbol is inserted

#### Scenario: Outside click cancels
- **WHEN** the palette is open and the user clicks outside the palette
- **THEN** the palette closes and no symbol is inserted

#### Scenario: Outside click closes a pinned palette
- **WHEN** the pin is on, the palette is open, and the user clicks outside the palette
- **THEN** the palette closes and no symbol is inserted

### Requirement: Palette does not take the text focus
Opening the palette SHALL leave the current app in the foreground so insertion still targets that app's text field. Toggling the pin SHALL leave that app in the foreground. Inserting while the pin is on SHALL leave the app that is frontmost at insertion time in the foreground.

#### Scenario: Frontmost app stays frontmost
- **WHEN** the palette opens from the keyboard
- **THEN** the previously focused app remains frontmost

#### Scenario: Typing continues after a pinned insertion
- **WHEN** the pin is on and the user inserts a symbol from the palette
- **THEN** the next typed characters appear in the same text field at the caret

#### Scenario: Pinned insertion stays in the current app
- **WHEN** the pin is on, the palette is open, the user switches to another app, and then inserts a symbol from the palette
- **THEN** the symbol is inserted in that other app and that app stays frontmost

### Requirement: Palette pin control
The palette SHALL show a small pin control. The pin SHALL start off. A click on the pin SHALL toggle it and SHALL NOT insert a symbol. While the palette is open, the pin SHALL show whether it is on or off.

#### Scenario: Pin starts off
- **WHEN** the palette opens and the pin has never been turned on
- **THEN** the pin is off

#### Scenario: Pin click toggles without inserting
- **WHEN** the palette is open and the user clicks the pin
- **THEN** the pin changes state and no symbol is inserted

### Requirement: Pinned palette stays open after insertion
When the pin is off, inserting a symbol from the palette SHALL close the palette. When the pin is on, inserting a symbol from the palette SHALL leave the palette open so another symbol can be inserted. This SHALL apply to insertion from a cell click and from the matching key.

#### Scenario: Unpinned click closes the palette
- **WHEN** the pin is off and the user clicks a filled cell
- **THEN** that cell's symbol is inserted and the palette closes

#### Scenario: Pinned click keeps the palette open
- **WHEN** the pin is on and the user clicks a filled cell
- **THEN** that cell's symbol is inserted and the palette stays open

#### Scenario: Pinned key keeps the palette open
- **WHEN** the pin is on, the palette is open, and the user presses an assigned key
- **THEN** that cell's symbol is inserted and the palette stays open

#### Scenario: Several pinned insertions
- **WHEN** the pin is on and the user inserts two symbols from the palette
- **THEN** both symbols are inserted and the palette is still open after the second insertion

### Requirement: Pin state is remembered
The system SHALL remember whether the pin is on or off for the next palette opening and after a restart.

#### Scenario: Pin survives restart
- **WHEN** the user turns the pin on and later restarts TinyTwo
- **THEN** the next palette opening shows the pin on

### Requirement: Left click opens the palette under the menu bar
A left click on the menu bar icon SHALL open the same palette grid under the menu bar.

#### Scenario: Icon click shows the grid
- **WHEN** the user left-clicks the TinyTwo menu bar icon
- **THEN** the palette appears under the menu bar

### Requirement: Right click opens the app menu
A right click on the menu bar icon SHALL open a menu with Settings, Launch at login, and Quit.

#### Scenario: Right-click menu items
- **WHEN** the user right-clicks the TinyTwo menu bar icon
- **THEN** the menu offers Settings, Launch at login, and Quit

### Requirement: Hidden icon remains usable
The user SHALL be able to hide the menu bar icon. If the icon is hidden, relaunching the app SHALL open Settings. Shortcuts SHALL remain usable while the icon is hidden.

#### Scenario: Relaunch with a hidden icon
- **WHEN** the icon is hidden and the user launches TinyTwo again
- **THEN** Settings opens

#### Scenario: Shortcuts work without the icon
- **WHEN** the icon is hidden and the user presses ⌃⌥2
- **THEN** ² is still inserted

### Requirement: Launch at login is available
The user SHALL be able to turn launch at login on or off from the right-click menu. When it is on, TinyTwo SHALL start at the next login.

#### Scenario: Enable launch at login
- **WHEN** the user turns Launch at login on
- **THEN** TinyTwo is registered to start at the next login

#### Scenario: Disable launch at login
- **WHEN** the user turns Launch at login off
- **THEN** TinyTwo is no longer registered to start at login

### Requirement: Default shortcuts work after install
After installation, the system SHALL open the palette with ⌃⌥S and insert ¹ through ⁰ with ⌃⌥1 through ⌃⌥0. Other grid symbols that are not those superscripts SHALL have no default direct shortcut.

#### Scenario: Fresh install shortcuts
- **WHEN** TinyTwo has just been installed and Accessibility is granted
- **THEN** ⌃⌥S opens the palette and ⌃⌥1 through ⌃⌥0 insert ¹ through ⁰

### Requirement: Shortcuts are editable and persist
The user SHALL be able to replace the palette shortcut and the ² shortcut. A new shortcut SHALL replace the old one, work without relaunching, and remain after a restart. The other digit shortcuts SHALL keep the ⌃⌥ plus digit rule and SHALL NOT appear as a list of separate Settings recorders.

#### Scenario: Replace the palette shortcut
- **WHEN** the user records a new palette shortcut in Settings
- **THEN** the new shortcut opens the palette immediately and still works after a restart

#### Scenario: Replace the ² shortcut
- **WHEN** the user records a new ² shortcut in Settings
- **THEN** the new shortcut inserts ² immediately and still works after a restart

### Requirement: Direct superscripts ignore palette edits
Each direct digit shortcut SHALL insert that digit's superscript character. Editing the matching palette cell SHALL NOT change the character inserted by that direct shortcut.

#### Scenario: Edited digit cell does not change the direct shortcut
- **WHEN** the palette cell for key 4 is changed to another symbol and the user presses ⌃⌥4
- **THEN** ⁴ is inserted at the caret

### Requirement: Saved superscript shortcuts survive the digit shortcut update
The system SHALL keep a ² or ³ shortcut the user already saved. After the update, a digit that had no direct shortcut SHALL use its new default.

#### Scenario: Saved ² shortcut stays
- **WHEN** the user has already saved a custom ² shortcut and TinyTwo is updated
- **THEN** the saved shortcut still inserts ²

#### Scenario: New digit shortcut uses the default after update
- **WHEN** TinyTwo is updated and the user has never saved a ⁴ shortcut
- **THEN** ⌃⌥4 inserts ⁴

### Requirement: Settings highlight the ² shortcut
Settings SHALL provide a shortcut recorder for the palette and for ². Settings SHALL explain that ⌃⌥ + key inserts the matching character, with ⌃⌥ + key in bold. Settings SHALL NOT list a recorder for each digit from ¹ to ⁰.

#### Scenario: Settings shows the featured ² shortcut
- **WHEN** the user opens Settings
- **THEN** a shortcut recorder is shown for the palette and for ², and Settings explains that ⌃⌥ + key inserts the matching character

#### Scenario: Settings does not list every digit shortcut
- **WHEN** the user opens Settings
- **THEN** Settings does not show a separate recorder for ¹, ³, ⁴, ⁵, ⁶, ⁷, ⁸, ⁹, or ⁰

### Requirement: Unsafe shortcuts are rejected
The system SHALL reject a shortcut that is a single key or Shift plus a key, because that would block normal typing.

#### Scenario: Single key is refused
- **WHEN** the user tries to save the letter A as a shortcut
- **THEN** the shortcut is refused and the previous shortcut stays in place

### Requirement: Shortcut recorder and test
Settings SHALL provide a field that records the typed combination with immediate effect, a warning when the combination conflicts with a system shortcut, and a Test control that confirms the shortcut reaches the app.

#### Scenario: Test confirms receipt
- **WHEN** the user presses Test and then the configured shortcut
- **THEN** the app confirms that the shortcut arrived

### Requirement: Settings reachable from the icon
If ⌃⌥S is already used by another app, the user SHALL be able to replace it in Settings opened by right-clicking the icon.

#### Scenario: Open settings from the icon
- **WHEN** the user chooses Settings from the right-click menu
- **THEN** the shortcut settings are shown

### Requirement: Custom shortcuts survive the default change
The system SHALL keep a palette shortcut the user already saved, unless that saved shortcut is the previous default ⌃⌥ and key code 10. In that case the system SHALL replace it with the new default ⌃⌥S.

#### Scenario: Saved palette shortcut stays
- **WHEN** the user has already saved a custom palette shortcut other than the previous default and TinyTwo is updated
- **THEN** the saved shortcut still opens the palette

#### Scenario: Previous default is updated
- **WHEN** the saved palette shortcut is still the previous default on key code 10 and TinyTwo is updated
- **THEN** the palette shortcut becomes ⌃⌥S

### Requirement: Settings show keys for the active layout
Settings SHALL display shortcut keys according to the active keyboard layout.

#### Scenario: Shortcut label follows the layout
- **WHEN** Settings is open and the user switches the keyboard layout
- **THEN** the displayed shortcut keys match the new layout

### Requirement: Cell order stays stable
The system SHALL NOT change cell order on its own while the keyboard layout stays the same. Each visible cell SHALL display its key. When the layout changes, the system SHALL show that layout's saved grid, or the default grid with the new labels.

#### Scenario: Order unchanged after use
- **WHEN** the user inserts several symbols and reopens the palette without changing layout
- **THEN** every cell is still in the same position and still shows its key

#### Scenario: Layout change shows that layout's grid
- **WHEN** the user changes the keyboard layout and reopens the palette
- **THEN** the palette shows the key labels of the new layout, and that layout's saved grid or the default grid

### Requirement: Cells can be edited and moved
The user SHALL be able to assign another character to a cell and move a cell by drag and drop. A modified or moved cell SHALL remain after a restart, for the layout on which it was edited.

#### Scenario: Edited cell survives restart
- **WHEN** the user changes a cell and later restarts TinyTwo with the same layout
- **THEN** the palette shows the modified cell

### Requirement: Restore defaults after confirmation
Settings SHALL provide Restore defaults. After confirmation, the system SHALL undo all shortcut changes and all cell changes on every layout.

#### Scenario: Confirmed restore
- **WHEN** the user confirms Restore defaults
- **THEN** shortcuts return to the current defaults and every layout returns to its default grid

### Requirement: Edits are stored per layout
The system SHALL save cell edits separately for each keyboard layout. A layout with no edits SHALL use that layout's default grid.

#### Scenario: Other layout keeps its default
- **WHEN** the user edits a cell on one layout and then switches to a layout never edited
- **THEN** the palette shows the default grid of the new layout

### Requirement: Existing edits migrate to the active layout
On the first launch after this change, the system SHALL attach the previously saved grid to the keyboard layout active at that launch.

#### Scenario: Old custom grid stays on the current layout
- **WHEN** a saved grid exists from before this change and TinyTwo launches
- **THEN** that grid is kept for the layout active at launch

### Requirement: First-launch Accessibility welcome
On first launch, the system SHALL show a screen that explains the Accessibility permission and opens the matching system setting.

#### Scenario: First launch explains permission
- **WHEN** TinyTwo launches for the first time and Accessibility is not granted
- **THEN** a welcome screen explains the permission and can open the Accessibility setting

### Requirement: VoiceOver announces each cell
Each palette cell SHALL be announced by VoiceOver.

#### Scenario: VoiceOver reads a cell
- **WHEN** VoiceOver is on and the palette is open
- **THEN** moving to a cell announces that cell's symbol and key

### Requirement: Contrast follows the system
Palette contrast SHALL follow the system appearance and contrast settings.

#### Scenario: Increased contrast
- **WHEN** the system uses increased contrast
- **THEN** the palette uses the matching contrast

### Requirement: VoiceOver announces the pin
The palette pin SHALL be announced by VoiceOver, including whether it is on or off.

#### Scenario: VoiceOver reads the pin
- **WHEN** VoiceOver is on and the palette is open
- **THEN** moving to the pin announces the pin and whether it is on or off

### Requirement: App interface is English
The system SHALL show its menu, Settings, first-launch window, alerts, and palette accessibility labels in English. The names TinyTwo and Tiny Two SHALL stay unchanged.

#### Scenario: Settings labels are English
- **WHEN** the user opens Settings
- **THEN** the window title and its controls are in English

#### Scenario: Menu labels are English
- **WHEN** the user right-clicks the menu bar icon
- **THEN** the menu offers Settings, Launch at login, and Quit

#### Scenario: First-launch window is English
- **WHEN** TinyTwo shows the first-launch window
- **THEN** the explanation and its buttons are in English

### Requirement: Shortcut recorder stays English
The shortcut recorder in Settings SHALL use English labels even when the Mac language is French.

#### Scenario: Recorder prompt is English
- **WHEN** Settings is open on a French Mac and a shortcut field is idle
- **THEN** the recorder prompt is in English

### Requirement: No keystroke recording
The system SHALL NOT record or store the user's keystrokes.

#### Scenario: Typing is not logged
- **WHEN** the user types normally or uses a TinyTwo shortcut
- **THEN** TinyTwo does not write those keystrokes to disk or send them elsewhere

### Requirement: No network connection
The system SHALL NOT open a network connection.

#### Scenario: App stays offline
- **WHEN** TinyTwo launches and the user inserts a symbol
- **THEN** TinyTwo makes no network request

### Requirement: Accessibility is the only requested permission
The system SHALL request only Accessibility permission.

#### Scenario: No extra permission prompt
- **WHEN** TinyTwo first needs to insert a symbol or read the caret
- **THEN** the only permission it asks for is Accessibility
