#!/bin/bash
# Builds, signs, notarizes and packages QuickCapture. Publishes nothing.
#
#   ./scripts/release.sh          Developer ID signature + Apple notarization
#   ./scripts/release.sh --test   ad-hoc signature, no notarization (local test only)
#
# Requirements: Xcode installed, a "Developer ID Application" certificate in the
# keychain, and credentials saved once with:
#   xcrun notarytool store-credentials "QuickCapture"
# No secret or team identifier is stored in this repository.
set -euo pipefail
cd "$(dirname "$0")/.."

PROFILE="${NOTARY_PROFILE:-QuickCapture}"
PROJECT="QuickCapture.xcodeproj"
APP="build/Build/Products/Release/QuickCapture.app"
OUT="build/release"

fail() { echo "ERROR: $*" >&2; exit 1; }
step() { echo; echo "==> $*"; }

TEST=0
case "${1:-}" in
  "") ;;
  --test) TEST=1 ;;
  *) fail "unknown option: $1 (only --test is supported)" ;;
esac

VERSION=$(sed -n 's/.*MARKETING_VERSION = \([0-9.]*\);.*name = Release;.*/\1/p' "$PROJECT/project.pbxproj")
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "could not read the project version"

if [ "$TEST" = 1 ]; then
  DMG="$OUT/QuickCapture-$VERSION-test.dmg"
  SIGNING=(CODE_SIGN_IDENTITY=-)
else
  DMG="$OUT/QuickCapture-$VERSION-universal.dmg"
  step "Checking certificate and notarization access"
  LINE=$(security find-identity -v -p codesigning | grep '"Developer ID Application: ' | head -n 1 || true)
  [ -n "$LINE" ] || fail "no valid Developer ID Application certificate in the keychain"
  IDENTITY=$(echo "$LINE" | awk '{print $2}')
  TEAM=$(echo "$LINE" | sed -n 's/.*(\([A-Z0-9]*\))".*/\1/p')
  [ -n "$TEAM" ] || fail "could not read the team identifier"
  echo "$LINE"
  xcrun notarytool history --keychain-profile "$PROFILE" >/dev/null \
    || fail "notarization access failed for profile $PROFILE (see the message above)"
  SIGNING=(CODE_SIGN_IDENTITY="$IDENTITY" DEVELOPMENT_TEAM="$TEAM" OTHER_CODE_SIGN_FLAGS=--timestamp)
fi

notarize() {
  local result status id
  result=$(xcrun notarytool submit "$1" --keychain-profile "$PROFILE" --wait --output-format json) \
    || fail "notarization request failed: ${result:-no answer}"
  status=$(echo "$result" | plutil -extract status raw -o - -)
  id=$(echo "$result" | plutil -extract id raw -o - -)
  if [ "$status" != "Accepted" ]; then
    xcrun notarytool log "$id" --keychain-profile "$PROFILE" >&2 || true
    fail "Apple returned: $status"
  fi
  echo "Accepted ($id)"
}

step "Building QuickCapture $VERSION (arm64 + x86_64)"
xcodebuild -quiet -project "$PROJECT" -scheme QuickCapture -configuration Release \
  -destination 'generic/platform=macOS' -derivedDataPath ./build \
  ARCHS="arm64 x86_64" ONLY_ACTIVE_ARCH=NO "${SIGNING[@]}" clean build

step "Checking the app"
codesign --verify --deep --strict --verbose=2 "$APP"
ARCHITECTURES=" $(lipo -archs "$APP/Contents/MacOS/QuickCapture") "
for arch in arm64 x86_64; do
  case "$ARCHITECTURES" in *" $arch "*) ;; *) fail "missing architecture $arch (found:$ARCHITECTURES)" ;; esac
done
ENTITLEMENTS=$(codesign -d --entitlements - "$APP" 2>&1) || fail "could not read entitlements"
case "$ENTITLEMENTS" in *get-task-allow*) fail "debugging entitlement found in the Release build" ;; esac
echo "Signature, architectures and entitlements are correct."

rm -rf "$OUT"
mkdir -p "$OUT/dmg"

if [ "$TEST" = 0 ]; then
  step "Notarizing the app (usually a few minutes)"
  ditto -c -k --keepParent "$APP" "$OUT/QuickCapture.zip"
  notarize "$OUT/QuickCapture.zip"
  xcrun stapler staple "$APP"
  rm "$OUT/QuickCapture.zip"
fi

step "Creating the DMG"
ditto "$APP" "$OUT/dmg/QuickCapture.app"
ln -s /Applications "$OUT/dmg/Applications"
hdiutil create -quiet -volname QuickCapture -srcfolder "$OUT/dmg" -format UDZO "$DMG"
rm -rf "$OUT/dmg"

if [ "$TEST" = 0 ]; then
  step "Signing and notarizing the DMG"
  codesign --sign "$IDENTITY" --timestamp "$DMG"
  notarize "$DMG"
  xcrun stapler staple "$DMG"
  spctl --assess --type execute --verbose=2 "$APP"
  spctl --assess --type open --context context:primary-signature --verbose=2 "$DMG"
fi

step "Done (nothing was published)"
(cd "$OUT" && shasum -a 256 "$(basename "$DMG")" | tee "$(basename "$DMG").sha256")
[ "$TEST" = 0 ] || echo "TEST BUILD: not notarized, do not distribute."
