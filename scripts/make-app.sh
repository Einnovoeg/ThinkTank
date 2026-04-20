#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="ThinkTank"
BUNDLE_IDENTIFIER="com.thinktankapp.desktop"
VERSION="$(<"$ROOT_DIR/VERSION")"
BUILD_INFO_VERSION="$(awk -F '"' '/static let version =/ { print $2; exit }' "$ROOT_DIR/Sources/ThinkTank/Support/BuildInfo.swift")"
BUILD_DIR="$ROOT_DIR/.build/release"
APP_DIR="$ROOT_DIR/dist/$APP_NAME.app"
PLIST_TEMPLATE="$ROOT_DIR/Packaging/Info.plist.template"
APP_ICON_SOURCE="$ROOT_DIR/Packaging/AppIcon.icns"
APP_ICON_PREVIEW="$ROOT_DIR/Packaging/AppIcon-preview.png"

if [[ "$VERSION" != "$BUILD_INFO_VERSION" ]]; then
  echo "Version mismatch: VERSION has '$VERSION' but BuildInfo.swift has '$BUILD_INFO_VERSION'." >&2
  exit 1
fi

mkdir -p "$ROOT_DIR/dist"

# Generate the icon every build so the packaged app stays reproducible and the
# repository does not depend on manually edited binary icon assets.
swift "$ROOT_DIR/scripts/generate_app_icon.swift" "$APP_ICON_SOURCE" "$APP_ICON_PREVIEW"

swift build -c release --package-path "$ROOT_DIR"

rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"

cp "$BUILD_DIR/$APP_NAME" "$APP_DIR/Contents/MacOS/$APP_NAME"
cp "$APP_ICON_SOURCE" "$APP_DIR/Contents/Resources/AppIcon.icns"

sed \
  -e "s/__APP_NAME__/$APP_NAME/g" \
  -e "s/__BUNDLE_IDENTIFIER__/$BUNDLE_IDENTIFIER/g" \
  -e "s/__VERSION__/$VERSION/g" \
  "$PLIST_TEMPLATE" > "$APP_DIR/Contents/Info.plist"

plutil -lint "$APP_DIR/Contents/Info.plist" >/dev/null

echo "Created app bundle at: $APP_DIR"
