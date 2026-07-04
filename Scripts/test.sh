#!/usr/bin/env bash
set -euo pipefail

CONFIGURATION="${CONFIGURATION:-Debug}" \
DERIVED_DATA_PATH="${DERIVED_DATA_PATH:-/tmp/VoiceCursorDerivedData}" \
SIGNING="${SIGNING:-disabled}" \
  "$(dirname "$0")/build.sh" "$@"
