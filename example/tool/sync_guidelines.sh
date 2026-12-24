#!/usr/bin/env bash
# Copies the guidelines into the gallery's assets. Flutter assets must live
# inside the app package, so the gallery ships a copy; run after editing
# docs/GUIDELINES.md. The test in test/guidelines_sync_test.dart fails if
# the copy drifts.
set -euo pipefail
cd "$(dirname "$0")/.."
cp ../docs/GUIDELINES.md assets/GUIDELINES.md
echo "Synced docs/GUIDELINES.md -> example/assets/GUIDELINES.md"
