# AGENTS.md — TinyTwo

## Purpose

TinyTwo is a macOS menu bar app. It inserts `²` and other hard-to-reach symbols on the active keyboard layout.

Work in `/Users/alexandre/Documents/Perso/projects/tiny-two`. This directory is the project root.

## Stack

- Swift, AppKit, ApplicationServices, Carbon, ServiceManagement
- macOS 13 or later, Apple Silicon
- Command Line Tools and `swiftc`. Full Xcode is not required
- Vendored KeyboardShortcuts in `Vendor/KeyboardShortcuts`
- No SwiftPM app target, no Google Fonts, no network client

## Layout

```text
App/Sources/          app sources
App/Info.plist        bundle id fr.tinytwo.app, version fields
App/build.sh          build and sign TinyTwo.app
TinyTwo.app           local build output, not committed
scripts/              release helpers
.github/workflows/    GitHub Actions
openspec/             one current product spec
README.md             user documentation
DEVELOPERS.md         local build and release
```

## Commands

```bash
App/build.sh
```

The script writes `TinyTwo.app`. Local signing uses `TinyTwo Local Code Signing`.

## Branches

Branch names follow the conventional commit type:

```text
type/short-description
```

Allowed types: `feat`, `fix`, `docs`, `chore`, `ci`, `refactor`, `perf`, `test`, `build`, `style`.

Examples: `feat/direct-superscript-digits`, `fix/palette-pin`, `docs/readme-shortcuts`.

## Commits

Every commit message must be conventional:

```text
type: short description
```

Allowed types: `feat`, `fix`, `docs`, `chore`, `ci`, `refactor`, `perf`, `test`, `build`, `style`.

A scope is optional: `feat(palette): add pin`.

A breaking change uses `!` or a `BREAKING CHANGE:` footer:

```text
feat!: remove the menu bar icon
```

Every commit that lands on `main` must be conventional, including a squash merge. Versioning reads those types.

## Pull requests and merge

The pull request title is the branch name.

```text
feat/direct-superscript-digits
```

Merge with squash. GitHub proposes the pull request title as the squash commit title. Replace it with a conventional message before merging.

```text
feat: insert every superscript digit with one shortcut
```

## Versioning

Releases are manual. The GitHub Action runs only from `workflow_dispatch`. It reads conventional commits since the last `vX.Y.Z` tag:

- `fix` → patch
- `feat` → minor
- `!` or `BREAKING CHANGE:` → major
- other types do not bump the version

The first release is `1.0.0` when no tag exists.

The built app receives that version in `CFBundleShortVersionString`. `CFBundleVersion` is incremented for the release. The published asset is named `TinyTwo-X.Y.Z.zip`. Inside the zip, the app stays `TinyTwo.app`. Do not commit `TinyTwo.app`.

## Release signing

The release Action signs with the repository secrets `MACOS_CERTIFICATE_P12` and `MACOS_CERTIFICATE_PASSWORD`. Do not commit the `.p12` or its password.

## Product constraints

- Ask only for the Accessibility permission
- Do not record keystrokes
- Do not open a network connection
- Do not insert through the clipboard
- Keep `PRD.md` unchanged unless the user asks
