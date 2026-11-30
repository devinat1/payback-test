## Summary

Added `benc-uk/workflow-dispatch` to the `superfluous-actions` audit (zizmor #2181), recommending `gh workflow run` in a script step with Regular persona and High confidence—same pattern as `ncipollo/release-action` → `gh release`.

## Changes

- `crates/zizmor/src/audit/superfluous_actions.rs`: registry entry
- `crates/zizmor/tests/integration/test-data/superfluous-actions.yml`: repro step (pinned ref from issue)
- `crates/zizmor/tests/integration/audit/superfluous_actions.rs`: updated insta snapshot
- `docs/audits.md`: remediation table row

## Verification

- `cargo test -p zizmor superfluous` passes on linux (Rust 1.83.0).

## Gaps

- No `release-notes.md` entry (upstream convention for new superfluous actions).
- Did not run full integration suite (356 tests).