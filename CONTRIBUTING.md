# Contributing

Bug reports and pull requests are welcome.

## Build

Local build, signing, and tests are described in [DEVELOPERS.md](DEVELOPERS.md).

To try TinyTwo without building it, download the zip from the GitHub Release.

## Pull requests

Open a pull request against `main`.

- Keep the change small and focused.
- If the change affects the app, rebuild locally and run `App/test.sh`.
- Do not commit `TinyTwo.app`.
- Update `README.md` when the user-facing behaviour changes.
- Do not commit a `.p12` file, a certificate password, or any other secret.

TinyTwo asks only for the Accessibility permission. It does not record keystrokes, open a network connection, or insert text through the clipboard. Keep those constraints.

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

Releases read these messages to choose the next version. `fix` bumps the patch, `feat` bumps the minor, and a breaking change bumps the major. Other types do not bump the version.
