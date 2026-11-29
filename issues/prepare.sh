#!/usr/bin/env bash
# Prepare one attempt directory from issues/queue.tsv.
# Usage (from the payback-test repo root, or any cwd):
#   issues/prepare.sh <issue_url>
#
# Uses only the public GitHub HTTP API and codeload tarballs.
# Does not send GitHub credentials.

set -euo pipefail

usage() {
  echo "Usage: issues/prepare.sh <issue_url>" >&2
  exit 2
}

[[ ${1:-} == "-h" || ${1:-} == "--help" ]] && usage
[[ $# -eq 1 ]] || usage

ISSUE_URL="${1%/}"

# Never send a GitHub token when talking to other repos.
unset GH_TOKEN GITHUB_TOKEN GH_ENTERPRISE_TOKEN

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
QUEUE="$ROOT/issues/queue.tsv"
STATUS="$ROOT/issues/status.tsv"

if [[ ! -f "$QUEUE" ]]; then
  echo "missing queue file: $QUEUE" >&2
  exit 1
fi

if [[ ! "$ISSUE_URL" =~ ^https://github.com/([^/]+)/([^/]+)/issues/([0-9]+)$ ]]; then
  echo "unrecognized issue URL: $ISSUE_URL" >&2
  echo "expected https://github.com/<owner>/<repo>/issues/<n>" >&2
  exit 1
fi
OWNER="${BASH_REMATCH[1]}"
REPO="${BASH_REMATCH[2]}"
NUMBER="${BASH_REMATCH[3]}"

# Look up the queued row (exact URL match).
mapfile -t QUEUE_ROW < <(awk -F '\t' -v url="$ISSUE_URL" 'NR>1 && $1==url {print; exit}' "$QUEUE")
if [[ ${#QUEUE_ROW[@]} -eq 0 ]]; then
  echo "issue not in $QUEUE: $ISSUE_URL" >&2
  exit 1
fi

IFS=$'\t' read -r _Q_URL Q_REPO SPDX PINNED_SHA Q_TITLE <<<"${QUEUE_ROW[0]}"
if [[ "$Q_REPO" != "$OWNER/$REPO" ]]; then
  echo "queue repo $Q_REPO does not match URL $OWNER/$REPO" >&2
  exit 1
fi

if [[ ! "$PINNED_SHA" =~ ^[0-9a-f]{40}$ ]]; then
  echo "invalid pinned commit sha: $PINNED_SHA" >&2
  exit 1
fi

# Continue an existing attempt rather than creating a second directory.
if [[ -f "$STATUS" ]]; then
  EXISTING="$(awk -F '\t' -v url="$ISSUE_URL" 'NR>1 && $2==url {print $1; exit}' "$STATUS" || true)"
  if [[ -n "${EXISTING:-}" ]]; then
    echo "attempt already recorded: $EXISTING" >&2
    echo "continue that directory instead of running prepare.sh again" >&2
    exit 1
  fi
fi

# Date is America/New_York; the box clock is already set to that zone.
TODAY="$(date +%F)"
ATTEMPT_REL="attempts/${TODAY}-${OWNER}-${REPO}-${NUMBER}"
ATTEMPT_DIR="$ROOT/$ATTEMPT_REL"
WORK_DIR="$ATTEMPT_DIR/work"

if [[ -e "$ATTEMPT_DIR" ]]; then
  echo "attempt directory already exists: $ATTEMPT_DIR" >&2
  exit 1
fi

mkdir -p "$WORK_DIR"
cleanup_on_fail() {
  rm -rf "$ATTEMPT_DIR"
}
trap cleanup_on_fail ERR

TARBALL_URL="https://codeload.github.com/${OWNER}/${REPO}/tar.gz/${PINNED_SHA}"
TMP_TAR="$(mktemp)"
trap 'rm -f "$TMP_TAR"; cleanup_on_fail' ERR

echo "downloading $TARBALL_URL"
# No Authorization header. GitHub requires a User-Agent.
curl -fsSL \
  -A "payback-test-prepare/1.0 (public read-only)" \
  -o "$TMP_TAR" \
  "$TARBALL_URL"

# GitHub commit tarballs unpack as <repo>-<sha>/...
tar -xzf "$TMP_TAR" -C "$WORK_DIR" --strip-components=1
rm -f "$TMP_TAR"
# Safety: a tarball should not include .git, but drop one if it appears.
rm -rf "$WORK_DIR/.git"

if ! find "$WORK_DIR" -maxdepth 3 \( \
    -iname 'LICENSE' -o -iname 'LICENSE.md' -o -iname 'LICENSE.txt' \
    -o -iname 'LICENSE.rst' -o -iname 'LICENSE-MIT' -o -iname 'LICENSE-APACHE' \
    -o -iname 'COPYING' -o -iname 'LICENCE' \
  \) -type f | grep -q .; then
  echo "warning: no LICENSE file found in the snapshot at $WORK_DIR" >&2
fi

API_URL="https://api.github.com/repos/${OWNER}/${REPO}/issues/${NUMBER}"
echo "fetching $API_URL"
ISSUE_JSON="$(mktemp)"
trap 'rm -f "$TMP_TAR" "$ISSUE_JSON"; cleanup_on_fail' ERR
curl -fsSL \
  -A "payback-test-prepare/1.0 (public read-only)" \
  -H "Accept: application/vnd.github+json" \
  -H "X-GitHub-Api-Version: 2022-11-28" \
  -o "$ISSUE_JSON" \
  "$API_URL"

python3 - "$ISSUE_JSON" "$ATTEMPT_DIR/ISSUE.md" "$ISSUE_URL" "$Q_REPO" "$SPDX" "$PINNED_SHA" << 'PY'
import json, sys
from pathlib import Path

src, dest, url, repo, spdx, sha = sys.argv[1:]
data = json.loads(Path(src).read_text())
if data.get("message") and not data.get("title"):
    raise SystemExit(f"GitHub API error: {data.get('message')}")
if str(data.get("state", "")).lower() != "open":
    raise SystemExit(f"issue is not open (state={data.get('state')!r})")
title = data.get("title") or ""
body = data.get("body") or ""
html_url = data.get("html_url") or url
number = data.get("number")
lines = [
    f"# {title}",
    "",
    f"- URL: {html_url}",
    f"- Repository: {repo}",
    f"- License (SPDX): {spdx}",
    f"- Pinned commit: {sha}",
    f"- Issue: #{number}",
    "",
    "## Body",
    "",
    body.rstrip() + "\n",
]
Path(dest).write_text("\n".join(lines))
PY

printf '%s\n' "# in-progress" "" "Prepared ${TODAY}." > "$ATTEMPT_DIR/STATUS.md"
printf '%s\n' "" > "$ATTEMPT_DIR/NOTES.md"

if [[ ! -f "$STATUS" ]]; then
  printf 'attempt_dir\tissue_url\tstatus\tstarted\tlast_day\n' > "$STATUS"
fi
printf '%s\t%s\t%s\t%s\t%s\n' "$ATTEMPT_REL" "$ISSUE_URL" "in-progress" "$TODAY" "$TODAY" >> "$STATUS"

rm -f "$ISSUE_JSON"
trap - ERR
echo "prepared $ATTEMPT_REL"
