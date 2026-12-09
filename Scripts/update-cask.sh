#!/bin/zsh
set -euo pipefail

USAGE="usage: update-cask.sh <path/to/agora.rb> <version> <sha256>"
CASK_PATH="${1:?$USAGE}"
VERSION="${2:?$USAGE}"
SHA256="${3:?$USAGE}"

VERSION="$VERSION" SHA256="$SHA256" perl -0pi -e '
    s{^  version ".*"$}{  version "$ENV{VERSION}"}m;
    s{^  sha256 ".*"$}{  sha256 "$ENV{SHA256}"}m;
' "$CASK_PATH"

grep -q "version \"$VERSION\"" "$CASK_PATH"
grep -q "sha256 \"$SHA256\"" "$CASK_PATH"

echo "Updated $CASK_PATH to $VERSION ($SHA256)"
