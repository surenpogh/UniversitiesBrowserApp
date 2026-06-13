#!/bin/bash
#
# Runs the unit-test suite of every local package on an iOS Simulator.
#
# Each package is tested from its own directory: when SwiftPM treats a package
# as the root, its generated scheme includes the test target. (Running the
# package schemes from the app project context reports "not configured for the
# test action", because there they resolve to the app's library schemes.)
#
# Usage:
#   ./run-tests.sh                 # uses the default simulator below
#   DESTINATION='platform=iOS Simulator,name=iPhone 15' ./run-tests.sh

set -euo pipefail

DESTINATION="${DESTINATION:-platform=iOS Simulator,name=iPhone 17 Pro}"
PACKAGES=(NetworkKit PersistenceKit ListingFeature DetailsFeature)
ROOT="$(cd "$(dirname "$0")" && pwd)"

for pkg in "${PACKAGES[@]}"; do
    echo "==============================="
    echo "  Testing $pkg"
    echo "==============================="
    (
        cd "$ROOT/Packages/$pkg"
        if command -v xcbeautify >/dev/null 2>&1; then
            set -o pipefail
            xcodebuild test -scheme "$pkg" -destination "$DESTINATION" | xcbeautify
        else
            xcodebuild test -scheme "$pkg" -destination "$DESTINATION"
        fi
    )
done

echo
echo "All package test suites passed."
