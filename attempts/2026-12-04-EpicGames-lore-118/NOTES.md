# Session 2026-12-05

## Issue mapping

EpicGames/lore#118 asks for a how-to on `.loreignore` and view filters, motivated by slow full-tree `lore status --scan` on Unreal projects when build artifacts are not excluded.

## Upstream state at pinned commit

The snapshot already includes `docs/how-to/write-view-filters-and-ignore-files.md` (comprehensive syntax and examples) and UE starter rules in the Unreal Editor tutorial. There is no `lore status --scan --no-ignore` CLI flag; scoped scan roots remain the audit workaround.

## Changes this session

- Added **Speed up `lore status --scan` and `lore stage --scan`** to the how-to: why ignore rules matter for scan cost, UE-scale timing context from the issue, and the scoped-path audit pattern.
- Cross-linked from `getting-started-with-lore-for-unreal-editor.md`.

## Verification

- `cargo test` fails in this environment: workspace requires Rust **edition2024** (Cargo 1.83.0 here).
- Lore CLI binary not installed; integration tests (`scripts/test/test_urcignore.py`, etc.) not run.
- `npx markdownlint-cli2` on the two edited markdown files: exit 0.

## Assessment

Documentation now addresses the issue reporter's performance motivation explicitly. Remaining product gap (`--no-ignore`) is called out in the how-to; implementing it would be a separate CLI change.