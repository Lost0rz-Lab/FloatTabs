# FloatTabs v0.5.17

Build: **35**

## Summary

Supersedes the transitional v0.5.16 release. Restores the v0.5.15 group presentation behavior while keeping responsive window sizing and adding Tab context-menu group assignment.

## Changes

- Restore the established group controls and group border behavior from v0.5.15.
- Add responsive Portrait, Landscape, Large and Custom window size presets. Save the current window size as a reusable custom preset and apply it to another Tab without changing the saved template.
- Preserve per-Tab sizing, fixed window sizing, advanced device presets, and backup/restore compatibility.
- Move a Tab to an existing group from its context menu, including the default group. Create a new group and move the Tab in one persisted transaction, including when only the default group exists.
- Keep the original group selected after a move; preserve Tab identity and configuration, and roll back failed configuration writes.
- Update the pinned Engineering Governance CI references to the canonical Organization repository without changing the router version or weakening verification.

## Verification

- Product PR #225: all eight selected lanes and both Ready verification gates passed (run 46216837239).
- Package architecture, signature integrity, DMG verification and SHA-256 checksums are checked by the existing Publish Release workflow.
- Installed-app UI, real multi-display interaction and WebKit acceptance remain manual checks. A build without Developer ID and notarization credentials is not a notarized public build.
