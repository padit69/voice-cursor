#!/usr/bin/env bash
set -euo pipefail

xcodebuild \
  -project VoiceCursor/VoiceCursor.xcodeproj \
  -scheme VoiceCursor \
  -configuration Debug \
  -derivedDataPath /tmp/VoiceCursorDerivedData \
  build
