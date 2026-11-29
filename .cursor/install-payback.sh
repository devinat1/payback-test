#!/bin/sh
set -eu
VERSION=0.3.0
PLATFORM=linux-x86_64
FILE="payback-${VERSION}-${PLATFORM}.tar.gz"
SHA=dc41cbffaf454e53209858d47701c34407bb5ca4b12178749e7cec57943085f2
ROOT="$HOME/.local/share/payback"
BIN_DIR="$HOME/.local/bin"
if [ -x "$ROOT/versions/$VERSION/payback/payback" ]; then ln -sfn "versions/$VERSION" "$ROOT/current"; mkdir -p "$BIN_DIR"; ln -sf "$ROOT/current/payback/payback" "$BIN_DIR/payback"; exit 0; fi
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
curl -fsSL "https://payback.sh/cli/bin/$FILE" -o "$TMP/$FILE"
[ "$(sha256sum "$TMP/$FILE" | cut -d' ' -f1)" = "$SHA" ] || { echo checksum mismatch >&2; exit 1; }
mkdir -p "$ROOT/versions" "$BIN_DIR" "$TMP/x"
tar xzf "$TMP/$FILE" -C "$TMP/x"
rm -rf "$ROOT/versions/$VERSION"; mv "$TMP/x" "$ROOT/versions/$VERSION"
ln -sfn "versions/$VERSION" "$ROOT/current"
ln -sf "$ROOT/current/payback/payback" "$BIN_DIR/payback"
