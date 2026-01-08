#!/bin/bash
set -e

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="$PROJECT_ROOT/build"
APP_BUNDLE="$BUILD_DIR/LaunchBoard.app"

# ビルド
"$PROJECT_ROOT/scripts/build.sh"

# 実行
echo ""
echo ">>> Starting LaunchBoard..."
open "$APP_BUNDLE"
