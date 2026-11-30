use zizmor_dev::{Zizmor, input_under_test};

#[test]
fn test_superfluous_actions() -> anyhow::Result<()> {
    insta::assert_snapshot!(
        Zizmor::cargo_bin()
            .input(input_under_test("superfluous-actions.yml"))
            .args(["--persona=pedantic"])
            .run()?,
        @"
    info[superfluous-actions]: action functionality is already included by the runner
      --> @@INPUT@@:16:15
       |
    15 |       - name: setup rust
       |         ---------------- this step
    16 |         uses: dtolnay/rust-toolchain@086dfa4efe372cfb6b375460a56e26a62a873d2e # 1.93.1
       |               ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ use `rustup` and/or `cargo` in a script step
       |
       = note: audit confidence → Medium

    info[superfluous-actions]: action functionality is already included by the runner
      --> @@INPUT@@:19:15
       |
    18 |       - name: update comment
       |         -------------------- this step
    19 |         uses: peter-evans/create-or-update-comment@e8674b075228eee787fea43ef493e45ece1004c9 # v5.0.0
       |               ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ use `gh pr comment` or `gh issue comment` in a script step
       |
       = note: audit confidence → Low

    info[superfluous-actions]: action functionality is already included by the runner
      --> @@INPUT@@:22:15
       |
    21 |       - name: trigger workflow
       |         ---------------------- this step
    22 |         uses: benc-uk/workflow-dispatch@31e2b3319479a63f0ab15bf800eff9e913504e26 # v1.3.2
       |               ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ use `gh workflow run` in a script step
       |
       = note: audit confidence → High

    4 findings (1 ignored): 3 informational, 0 low, 0 medium, 0 high
    ");

    Ok(())
}
