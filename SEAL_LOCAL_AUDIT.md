# Seal Local — implementation audit

This is a private derivative workspace based on LocalSend. The upstream source and license notices are retained.

## Requested feature audit

| Requested feature | Current source status | Work still required |
|---|---|---|
| Folder transfer | Already implemented in the upstream app (`FilePickerOption.folder`, Android directory picker, recursive directory selection). | Preserve and regression-test it; no duplicate implementation is needed. |
| Automatic recovery after temporary interruption | Added automatic retry for transient transport failures and retryable HTTP responses, up to 3 attempts per file. The receiver keeps the file pending while attempts remain. | Each attempt restarts that file from byte 0. It does not continue from a byte offset and does not restore a session after either app process is closed. Durable cross-restart / byte-offset resume still requires persistent partial-file state and protocol support. |
| Multi-device/group sending | Already implemented as `SendMode.multiple` (1-to-many sessions). | Preserve and test. |
| Detailed transfer history | Receive history persists up to 30 entries. Seal Local now also persists outgoing session records (up to 500) with device, file count, byte total, per-file names/sizes/statuses, successful/failed file counts, outcome, and timestamp. | A unified searchable timeline, retention controls, and persistence tests remain. |
| QR pairing | QR display exists for web-share URLs only. No camera-based device pairing/scanning flow was found. | Add a scanner, a versioned pairing payload, validation, and a safe confirmation step. |
| Arabic localization / RTL | Arabic translation file exists and the app uses Flutter localization/locale direction behavior. | Audit missing/poor translations and test RTL layouts; do not overwrite existing translations blindly. |
| Android share-sheet integration | Already implemented through Android `SEND` / `SEND_MULTIPLE` intent filters and `share_handler` processing. | Preserve and regression-test cold-start and warm-start intents. |
| Statistics dashboard | Added a dashboard for send sessions, received items, sent/received bytes, outcomes, successful/failed files, and recent outgoing sessions. | Add time-range filters and more granular per-file analytics; verify with Flutter tests. |

## Important technical limitation

Seal Local's automatic recovery retries are not byte-offset resume: a retry restarts the affected file from the beginning, and it only works while the transfer session remains active on both devices. Closing either app ends that session.

The repository's current transfer implementation uses the LocalSend v2 upload flow. A retry of a failed file starts that file again; it does not continue from a verified byte offset. A real resume feature cannot safely be represented by a UI-only change. It needs compatible protocol work on both peers and durable receiver-side partial state. Until that protocol exists on both ends, the app must not claim that a transfer can resume mid-file.

## Build / verification status

The uploaded archive was inspected and extracted. Seal Local milestone 2 adds outgoing session persistence and a dashboard, and completes additional user-visible branding surfaces. The environment used for this pass does not have Flutter, Dart, or FVM installed, so a Flutter analyze/test run or Android APK build cannot be truthfully claimed. Before release, run the repository-pinned Flutter 3.41.9 toolchain and its documented code-generation, analyze, test, and Android build commands.

## Upstream policy and license

The upstream `AGENTS.md` says AI-generated contributions are disallowed except for bug fixes, very small changes, or demonstrated expertise. This work is intended only as the user's private derivative; it must not be submitted upstream as an AI-generated contribution contrary to that policy. The project includes an Apache-2.0 license; retain its license and copyright notices in redistributed derivatives.
