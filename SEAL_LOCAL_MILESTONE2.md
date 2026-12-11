# Seal Local — milestone 2

## Implemented in source

- Completed the remaining user-visible Seal Local branding in the app title, logo text, home navigation, initialization error title, macOS menu/window/display name, and Android debug label. Internal package identifiers remain unchanged.

- Added persistent outgoing transfer-session history in SharedPreferences (latest 500 sessions).
- Captures destination alias/model, file count, total bytes, successful and failed file counts, each file name/size/status, final outcome, and UTC timestamp.
- Replaces a previous record with the same session ID so retries do not create duplicate session rows.
- Added an in-app statistics dashboard accessible from the Receive screen.
- Dashboard aggregates retained incoming history and outgoing session history, and shows recent outgoing sessions.
- Added Arabic/English dashboard labels, using the active app locale to select the language.

## Existing requested features preserved

Folder transfer, multi-recipient sending, Arabic locale/RTL, Android share-sheet intents, and existing QR URL display were not removed or replaced.

## Not yet implemented

- Camera QR scanning and device pairing: requires selecting and adding a maintained scanner dependency, camera permissions per platform, and a validated pairing payload/confirmation flow.
- True interrupted-transfer resume: requires a coordinated protocol extension on both peers, durable partial-file metadata, validated byte offsets, and integrity checks. Retrying a file from byte zero is not resume and is not presented as such.
- A unified searchable history timeline, retention controls, and additional automated persistence tests are still outstanding.

## Verification

Source-level edits were made. Flutter/Dart/FVM are not installed in the execution environment, so `dart format`, `flutter analyze`, tests, code generation, and APK builds could not be run. Treat this as an implementation milestone, not a verified release build.
