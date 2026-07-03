# mdeditor

**mdeditor** is Jason's personal open-source Markdown editor for macOS — a
fork of **MacDown by Tzu-ping Chung** (MIT License). That's the FORK-ORIGIN
note: upstream authorship is gratefully acknowledged; full license texts for
all third-party components live in the `LICENSE` directory and the **About**
panel in the app.

This fork is renamed, security-hardened (see `docs/SECURITY-AUDIT.md`), grown
an MCP control surface (`docs/MCP-TRANSPORT.md`), and maintained fork-and-own:
stability over upstream-chasing.

## Build

Requires Xcode, CocoaPods, and git submodules:

    git submodule update --init --recursive
    pod install
    open mdeditor.xcworkspace

Headless test loop (the canonical gate): `Scripts/test.sh` — see
`docs/TEST-HARNESS.md`. Full setup for a fresh machine: `DARWIN-SETUP.sh`.

## Development

The dev loop, test matrix, security audit, and session-continuation docs all
live in `docs/`. Start with `docs/MASTER-PLAN.md`.

## License

MIT — see `LICENSE`. Forked from [MacDown](https://github.com/MacDownApp/macdown)
by Tzu-ping Chung.
