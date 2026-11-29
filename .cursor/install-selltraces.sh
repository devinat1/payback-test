#!/bin/sh
# Install the Board AI Sell Traces CLI (selltraces.ai) on this machine.
# Install only: no login, no upload, no hooks, no source/project approval.
set -eu

VERSION=0.1.7
BIN_DIR="$HOME/.selltraces/bin"
LINK_DIR="$HOME/.local/bin"
BIN="$BIN_DIR/selltraces"

os="$(uname -s)"
arch="$(uname -m)"
case "$os" in
  Linux) os=linux ;;
  *) echo "selltraces installer: unsupported OS: $os" >&2; exit 1 ;;
esac
case "$arch" in
  x86_64|amd64) arch=x64; SHA=5c861035d9b9649e5c1a20e7f164c248ba59557d35257cc51799779e2506d5c3 ;;
  arm64|aarch64) arch=arm64; SHA=dfe8a60fbeeeee1db70212356706875137b347721df692b07578cde89aebcbe3 ;;
  *) echo "selltraces installer: unsupported CPU: $arch" >&2; exit 1 ;;
esac

if [ -x "$BIN" ] && [ "$("$BIN" --version 2>/dev/null || true)" = "$VERSION" ]; then
  mkdir -p "$LINK_DIR"
  ln -sfn "$BIN" "$LINK_DIR/selltraces"
  exit 0
fi

TARGET="${os}-${arch}"
URL="https://selltraces.ai/cli/latest/${TARGET}.zip"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

curl -fsSL --proto '=https' --tlsv1.2 --retry 3 -o "$TMP/selltraces.zip" "$URL"
actual="$(sha256sum "$TMP/selltraces.zip" | cut -d' ' -f1)"
[ "$actual" = "$SHA" ] || {
  echo "selltraces installer: checksum mismatch for ${TARGET}.zip (expected $SHA, got $actual)" >&2
  exit 1
}

if command -v unzip >/dev/null 2>&1; then
  unzip -q -o "$TMP/selltraces.zip" -d "$TMP/out"
elif command -v python3 >/dev/null 2>&1; then
  python3 -c 'import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])' "$TMP/selltraces.zip" "$TMP/out"
else
  echo "selltraces installer: unzip or python3 is required" >&2
  exit 1
fi

found="$(find "$TMP/out" -type f -name selltraces | head -n 1)"
[ -n "$found" ] || { echo "selltraces installer: archive missing selltraces binary" >&2; exit 1; }

mkdir -p "$BIN_DIR" "$LINK_DIR"
chmod 755 "$found"
mv -f "$found" "$BIN"
ln -sfn "$BIN" "$LINK_DIR/selltraces"

got="$("$BIN" --version 2>/dev/null || true)"
[ "$got" = "$VERSION" ] || {
  echo "selltraces installer: installed binary reported '$got', expected $VERSION" >&2
  exit 1
}
