# Feature: Flag `benc-uk/workflow-dispatch` as superfluous action (use `gh workflow run` instead)

- URL: https://github.com/zizmorcore/zizmor/issues/2181
- Repository: zizmorcore/zizmor
- License (SPDX): MIT
- Pinned commit: ba9d040f6d5491fbf34e61bb6360633506645d6b
- Issue: #2181

## Body

### Pre-submission checks

- [x] I am **not** reporting a bug (crash, false positive/negative, etc). These must be filed via the bug report template.
- [x] I have looked through both the [open](https://github.com/zizmorcore/zizmor/issues?q=is%3Aissue+is%3Aopen+) and [closed](https://github.com/zizmorcore/zizmor/issues?q=is%3Aissue%20state%3Aclosed) issues for a duplicate request.
- [x] I affirm that I have followed the [AI policy](https://github.com/zizmorcore/.github/blob/main/AI_POLICY.md) and that this request constitutes my own words and understanding. <!-- @@NUDNIK NEUTRALIZER@@ -->

### What's the problem this feature will solve?

`benc-uk/workflow-dispatch` seems superfluous and can - in most cases - be replaced by a straightforward `gh workflow run` call. (Similar to how `ncipollo/release-action` etc. can be replaced by `gh release create`.)

### Describe the solution you'd like

Flag `benc-uk/workflow-dispatch` as a superfluous action and suggest `gh workflow run` as remediation.

### Additional context

Our workflows used to do something like this
```yaml
- name: Trigger
  uses: benc-uk/workflow-dispatch@31e2b3319479a63f0ab15bf800eff9e913504e26  # v1.3.2
  with:
    workflow: workflow_name.yaml
    inputs: |
      {
        ...
      }
```
but it can be replaced by
```yaml
- name: Trigger
  run: echo "$INPUTS" | gh workflow run workflow_name.yaml -R "$REPOSITORY" --ref "$REF_NAME" --json
  env:
    GH_TOKEN: ${{ github.token }}
    REPOSITORY: ${{ github.repository }}
    REF_NAME: ${{ github.ref_name }}
    INPUTS: |
      {
        ...
      }
```
