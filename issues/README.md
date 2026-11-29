# GitHub issues work queue

Daily real work for this public repo: attempt still-open issues from
permissively licensed, actively maintained projects. Work stays in
`payback-test`. Do not open pull requests, comments, or issues on upstream
repos, and do not grant GitHub access to any other repository.

## Layout

- `issues/queue.tsv` — pending issues (`issue_url`, `repo`, `spdx`,
  `pinned_commit_sha`, `title`). Licenses were checked against each project's
  LICENSE file (MIT, Apache-2.0, BSD-2-Clause, BSD-3-Clause, or ISC).
- `issues/status.tsv` — attempt progress (`attempt_dir`, `issue_url`,
  `status`, `started`, `last_day`). Status values: `in-progress`, `blocked`,
  `done-pass`, `done-fail`.
- `issues/prepare.sh <issue_url>` — creates one attempt directory from the
  queue row. Daily runs call this before the coding session. Do not commit a
  token or use GitHub authentication for upstream repos.

## One attempt per issue

Each issue gets a single directory, reused across days until it is done:

```
attempts/<YYYY-MM-DD>-<owner>-<repo>-<n>/
  ISSUE.md      # title, body, URL, and SPDX license from the public issue API
  NOTES.md      # session notes
  STATUS.md     # in-progress | blocked | done-pass | done-fail
  work/         # snapshot of the upstream repo at the pinned commit,
                # including its LICENSE, with no .git directory
```

The date in the directory name is the day the attempt was first prepared,
in America/New_York. If `status.tsv` already has an `in-progress` row for an
issue, continue that directory instead of creating a new one.

`prepare.sh` downloads the pinned tree from `codeload.github.com` (a
commit tarball, not a git clone) and writes `ISSUE.md` from the public
GitHub Issues API, unauthenticated.

## Rules

- Do not modify `.cursor/` or `environment.json`.
- Do not copy an existing official fix or merged pull request into `work/`.
- Do not push to, fork (as a GitHub fork), or open PRs against upstream.
  A finished patch can later be offered upstream only if Devin asks.
- Some upstream issue threads (for example PyCalendar/icalendar) ask automated
  agents not to comment except with a verification code. Never comment there.
- Official tests should be the project's normal suite (`pytest`, `npm test`,
  `cargo test`, `go test`). These queued projects do not require Docker.
