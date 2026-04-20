#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="ThinkTank"
VERSION="$(<"$ROOT_DIR/VERSION")"
RELEASE_DIR="$ROOT_DIR/dist/$APP_NAME-$VERSION"
ZIP_PATH="$ROOT_DIR/dist/$APP_NAME-$VERSION-macos.zip"
RELEASE_NOTES_SOURCE="$ROOT_DIR/docs/releases/$VERSION.md"

"$ROOT_DIR/scripts/make-app.sh"

rm -rf "$RELEASE_DIR"
mkdir -p "$RELEASE_DIR"

cp -R "$ROOT_DIR/dist/$APP_NAME.app" "$RELEASE_DIR/"
cp "$ROOT_DIR/README.md" "$RELEASE_DIR/"
cp "$ROOT_DIR/CHANGELOG.md" "$RELEASE_DIR/"
cp "$ROOT_DIR/LICENSE" "$RELEASE_DIR/"
cp "$ROOT_DIR/DEPENDENCIES.md" "$RELEASE_DIR/"
cp "$ROOT_DIR/THIRD_PARTY_NOTICES.md" "$RELEASE_DIR/"
cp "$RELEASE_NOTES_SOURCE" "$RELEASE_DIR/RELEASE_NOTES.md"

rm -f "$ZIP_PATH"
ditto -c -k --sequesterRsrc --keepParent "$RELEASE_DIR" "$ZIP_PATH"

echo "Created release folder at: $RELEASE_DIR"
echo "Created release zip at: $ZIP_PATH"
