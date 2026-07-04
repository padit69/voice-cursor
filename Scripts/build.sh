#!/usr/bin/env bash
set -euo pipefail

PROJECT="VoiceCursor/VoiceCursor.xcodeproj"
SCHEME="VoiceCursor"
CONFIGURATION="${CONFIGURATION:-Release}"
DERIVED_DATA_PATH="${DERIVED_DATA_PATH:-VoiceCursor/build}"
SIGNING="${SIGNING:-disabled}"

xcodebuild_args=(
  -project "$PROJECT"
  -scheme "$SCHEME"
  -configuration "$CONFIGURATION"
  -derivedDataPath "$DERIVED_DATA_PATH"
)

case "$SIGNING" in
  disabled)
    xcodebuild_args+=(
      CODE_SIGN_IDENTITY=
      CODE_SIGNING_REQUIRED=NO
      CODE_SIGNING_ALLOWED=NO
    )
    ;;
  developer-id)
    signing_identity="${CODE_SIGN_IDENTITY:-Developer ID Application}"
    xcodebuild_args+=(
      CODE_SIGN_ENTITLEMENTS=VoiceCursor/VoiceCursor.entitlements
      CODE_SIGN_IDENTITY="$signing_identity"
      CODE_SIGN_STYLE=Manual
      OTHER_CODE_SIGN_FLAGS=--timestamp
      PROVISIONING_PROFILE_SPECIFIER=
    )
    if [[ -n "${APPLE_TEAM_ID:-}" ]]; then
      xcodebuild_args+=(DEVELOPMENT_TEAM="$APPLE_TEAM_ID")
    fi
    ;;
  automatic)
    ;;
  *)
    echo "Unknown SIGNING mode: $SIGNING" >&2
    echo "Expected one of: disabled, developer-id, automatic" >&2
    exit 2
    ;;
esac

if [[ $# -eq 0 ]]; then
  xcodebuild_args+=(build)
else
  xcodebuild_args+=("$@")
fi

xcodebuild "${xcodebuild_args[@]}"
