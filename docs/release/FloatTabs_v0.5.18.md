# FloatTabs v0.5.18

Build: **36**

## Changes

- Replace the single reusable Custom slot with a shared library of editable, named window size presets. Three defaults are provided and may be replaced, renamed, deleted or restored.
- Save the current floating window size through a compact sheet: choose an existing name to replace it or enter a new name. The Tab context menu and settings share the preset library.
- In Fixed mode, select a preset for management without changing the applied window size; use Apply explicitly.
- Keep applied per-Tab and fixed sizes independent of later template changes. Preserve legacy Custom migration and backup/restore compatibility.
- Provide a confirmed recovery path for unreadable preset data, retaining the original payload locally and preserving applied sizes and other preferences.
- Preserve existing group presentation, active Tab styling, browser identity and runtime ownership.

## Verification

- Product PR #228: seven selected governed macOS lanes and both final verification gates passed (run 46228259090, head 83ee9086491eedda73adfdfb3279d1a4818088ac).
- AppKit tests exercised creation, replacement, cancellation and the Tab context-menu save path, fixed-size selection and unreadable-library recovery.
- Package architecture, signature integrity, DMG verification and SHA-256 checksums are checked by the existing Publish Release workflow.
- Installed-app UI, real multi-display interaction and WebKit acceptance remain manual checks. A build without Developer ID and notarization credentials is not a notarized public build.
