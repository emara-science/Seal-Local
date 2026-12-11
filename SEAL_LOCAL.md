# Seal Local

Seal Local is a personal derivative of LocalSend, customized for the Seal Local project.

## Branding

The user-facing application name is **Seal Local** in the Flutter app title, in-app branding, Android/iOS launch labels, macOS display name/menu/window, and Windows product metadata. Linux executable/package identifiers remain unchanged intentionally; the app title shown by Flutter is Seal Local. Internal package identifiers and Rust/Dart crate names remain unchanged intentionally to preserve native channel compatibility, saved settings, deep links, and build configuration.

## Upstream and license

This project is based on LocalSend. The upstream source notices and license files are retained. See `LICENSE` and the upstream project at https://github.com/localsend/localsend.

## Requested customization roadmap

- [x] Rename the visible application label to Seal Local across supported desktop/mobile launchers.
- [x] Preserve existing folder selection/transfer, multi-recipient, QR display, Arabic locale, and Android share integration already present upstream.
- [x] Add persistent outgoing transfer-session history (up to 500 sessions), including target, file count, byte total, successful/failed files, outcome, and timestamp.
- [x] Add a transfer statistics dashboard derived from retained send and receive history.
- [ ] Add per-file outgoing history, unified searchable/filterable send + receive timeline, and retention controls.
- [ ] Add QR scanning/device pairing flow (beyond the existing QR link display).
- [ ] Design and implement resumable transfers end-to-end in the Rust protocol and Flutter UI.

The remaining items are not marked complete until implemented and tested.
