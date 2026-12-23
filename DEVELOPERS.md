# Developers

TinyTwo builds on the Mac. The compiled app is not stored in the repository. A public build is attached to a GitHub Release.

## Requirements

- macOS 13 or later
- Apple Silicon
- Xcode Command Line Tools

Check the tools with:

```bash
xcode-select -p
swiftc --version
```

## Signing identity

`App/build.sh` signs the app before it finishes. The default identity is `TinyTwo Local Code Signing`.

List the identities already on the Mac:

```bash
security find-identity -v -p codesigning
```

If that identity is missing, create a local codesigning certificate with that name in Keychain Access, or point the build at an identity you already have:

```bash
SIGNING_IDENTITY="Your Identity Name" App/build.sh
```

The certificate stays in the keychain. Do not commit a `.p12` file or its password.

## Build

From the repository root:

```bash
App/build.sh
```

The script compiles the Swift sources and the vendored KeyboardShortcuts library, writes `TinyTwo.app` at the repository root, and signs it. It also embeds the official logo from `docs/logo.png` as the app icon. `TinyTwo.app` is ignored by git.

Open the local build with:

```bash
open TinyTwo.app
```

macOS asks for Accessibility the first time TinyTwo inserts a symbol.

## Tests

```bash
App/test.sh
```

This compiles and runs the keyboard placement checks. It does not launch the menu bar app.

## Branches, pull requests, and merge

Branch names follow the conventional commit type:

```text
type/short-description
```

The pull request title is the branch name. Open the pull request against `main`.

Merge with squash. Every commit that lands on `main` must be conventional, including the squash commit, because the release reads those types to choose the next version.

GitHub proposes the pull request title as the squash commit title. Replace it with a conventional message before merging.

```text
feat: insert every superscript digit with one shortcut
```

## Release

A release starts only when `.github/workflows/release.yml` is run by hand from the GitHub Actions tab. The workflow builds `TinyTwo.app`, signs it with the repository secrets `MACOS_CERTIFICATE_P12` and `MACOS_CERTIFICATE_PASSWORD`, and publishes `TinyTwo-X.Y.Z.zip` on the GitHub Release `vX.Y.Z` when the conventional commits require a new version.

After the tag is created, the workflow writes the published `CFBundleShortVersionString` and `CFBundleVersion` into `App/Info.plist` and commits that change to `main`.
