#!/bin/bash
set -e

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="$PROJECT_ROOT/build"
MACOS_DIR="$PROJECT_ROOT/macos"
ZIG_LIB_DIR="$PROJECT_ROOT/zig-out/lib"
ZIG_INCLUDE_DIR="$PROJECT_ROOT/zig-out/include"

echo "=== Launch Board Build Script ==="
echo "Project root: $PROJECT_ROOT"

# 1. Zigライブラリをビルド
echo ""
echo ">>> Building Zig core library..."
cd "$PROJECT_ROOT"
zig build -Doptimize=ReleaseSafe

# ビルド結果を確認
if [ ! -f "$ZIG_LIB_DIR/liblaunch_board_core.a" ]; then
    echo "Error: Zig library not found at $ZIG_LIB_DIR/liblaunch_board_core.a"
    exit 1
fi
echo "Zig library built successfully"

# 2. SwiftUIアプリをビルド
echo ""
echo ">>> Building SwiftUI app..."

APP_NAME="LaunchBoard"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
SWIFT_SOURCES=(
    "$MACOS_DIR/LaunchBoard/LaunchBoardApp.swift"
    "$MACOS_DIR/LaunchBoard/AppDelegate.swift"
    "$MACOS_DIR/LaunchBoard/Views/InputBarView.swift"
    "$MACOS_DIR/LaunchBoard/Core/ZigBridge.swift"
)

# アプリバンドルのディレクトリ構造を作成
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

# Swiftをコンパイル
swiftc \
    -o "$APP_BUNDLE/Contents/MacOS/$APP_NAME" \
    -I "$PROJECT_ROOT/src/core" \
    -L "$ZIG_LIB_DIR" \
    -llaunch_board_core \
    -framework Cocoa \
    -framework SwiftUI \
    -framework Carbon \
    -parse-as-library \
    "${SWIFT_SOURCES[@]}"

echo "SwiftUI app built successfully"

# 3. Info.plistを作成
echo ""
echo ">>> Creating Info.plist..."
cat > "$APP_BUNDLE/Contents/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundleIdentifier</key>
    <string>com.launchboard.app</string>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>0.1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <false/>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
</dict>
</plist>
EOF

# アイコンを生成
echo ""
echo ">>> Generating app icon..."
cat > "$BUILD_DIR/icon.svg" << 'ICONEOF'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <defs>
    <linearGradient id="bg" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" style="stop-color:#6366f1"/>
      <stop offset="100%" style="stop-color:#8b5cf6"/>
    </linearGradient>
  </defs>
  <rect width="1024" height="1024" rx="200" fill="url(#bg)"/>
  <rect x="162" y="412" width="700" height="200" rx="100" fill="white" opacity="0.95"/>
  <circle cx="312" cy="512" r="50" fill="#6366f1"/>
</svg>
ICONEOF

sips -s format png "$BUILD_DIR/icon.svg" --out "$BUILD_DIR/icon.png" 2>/dev/null
sips -s format icns "$BUILD_DIR/icon.png" --out "$APP_BUNDLE/Contents/Resources/AppIcon.icns" 2>/dev/null

echo ""
echo "=== Build Complete ==="
echo "App bundle: $APP_BUNDLE"
echo ""
echo "To run the app:"
echo "  open $APP_BUNDLE"
echo ""
echo "Or run directly:"
echo "  $APP_BUNDLE/Contents/MacOS/$APP_NAME"
