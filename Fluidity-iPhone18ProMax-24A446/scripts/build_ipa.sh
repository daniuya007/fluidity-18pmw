#!/usr/bin/env bash
# Build Fluidity.ipa on macOS with Xcode.
#   ./scripts/build_ipa.sh                 -> unsigned (ad-hoc) IPA, re-sign with Sideloadly / AltStore / 爱思助手
#   ./scripts/build_ipa.sh --team <TEAMID> -> signed with your Apple Development team (auto provisioning)
# Optional: BUNDLE_ID=com.example.fluidity ./scripts/build_ipa.sh ...
set -euo pipefail
cd "$(dirname "$0")/.."

TEAM=""
if [[ "${1:-}" == "--team" ]]; then
  TEAM="${2:?usage: $0 [--team TEAMID]}"
fi

OUT="dist"
APP="build/Release-iphoneos/Fluidity.app"
COMMON=(
  -project Fluidity.xcodeproj
  -target Fluidity
  -configuration Release
  -sdk iphoneos
  CONFIGURATION_BUILD_DIR="$PWD/build/Release-iphoneos"
  ARCHS=arm64e
  ONLY_ACTIVE_ARCH=NO
)
if [[ -n "${BUNDLE_ID:-}" ]]; then
  COMMON+=(PRODUCT_BUNDLE_IDENTIFIER="$BUNDLE_ID")
fi

if [[ -z "$TEAM" ]]; then
  echo "==> building ad-hoc signed (unsigned for distribution) IPA"
  xcodebuild "${COMMON[@]}" \
    CODE_SIGN_STYLE=Manual \
    CODE_SIGN_IDENTITY="-" \
    DEVELOPMENT_TEAM="" \
    PROVISIONING_PROFILE_SPECIFIER="" \
    build
  NAME="Fluidity-unsigned.ipa"
else
  echo "==> building IPA signed with team $TEAM"
  xcodebuild "${COMMON[@]}" \
    CODE_SIGN_STYLE=Automatic \
    DEVELOPMENT_TEAM="$TEAM" \
    -allowProvisioningUpdates \
    build
  NAME="Fluidity-signed.ipa"
fi

test -d "$APP"
mkdir -p "$OUT"
rm -rf "$OUT/Payload"
mkdir -p "$OUT/Payload"
cp -R "$APP" "$OUT/Payload/"
rm -f "$OUT/$NAME"
( cd "$OUT" && zip -qry "$NAME" Payload )
echo "done: $PWD/$OUT/$NAME"