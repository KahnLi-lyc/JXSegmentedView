#!/bin/bash
set -euo pipefail
SIMULATOR_ID="${1:?Usage: scripts/test-demo.sh <dedicated-booted-simulator-uuid> <derived-data-path> <fresh-output-directory> [xcodebuild arguments...]}"
DERIVED_DATA="${2:?Supply a DerivedData path}"
OUTPUT="${3:?Supply a fresh output directory}"
shift 3
cd "$(dirname "$0")/.."
mkdir -p "$OUTPUT"
OUTPUT="$(cd "$OUTPUT" && pwd)"
if [[ -e "$OUTPUT/Demo.xcresult" ]]; then
  echo "Refusing to overwrite existing Demo.xcresult" >&2
  exit 1
fi
xcodebuild -project Demo/JXSegmentedViewDemo.xcodeproj -scheme JXSegmentedViewDemo \
  -destination "platform=iOS Simulator,id=$SIMULATOR_ID" \
  -derivedDataPath "$DERIVED_DATA" -resultBundlePath "$OUTPUT/Demo.xcresult" \
  -jobs "${XCODEBUILD_JOBS:-2}" -parallel-testing-enabled NO \
  -maximum-concurrent-test-simulator-destinations 1 \
  CODE_SIGNING_ALLOWED=YES CODE_SIGN_IDENTITY=- "$@" test 2>&1 | tee "$OUTPUT/demo.log"
