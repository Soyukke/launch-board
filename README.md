# Launch Board

キーボード駆動のランチャー + カスタマイズ可能なダッシュボードアプリ

## 技術スタック

- **コアロジック**: Zig
- **GUI (macOS)**: SwiftUI

## ビルド方法

### 必要環境

- macOS 13.0以上
- Zig 0.13.0以上
- Xcode Command Line Tools（swiftc）

### ビルド

```bash
# ビルドスクリプトを実行
./scripts/build.sh
```

### 実行

```bash
# ビルドして実行
./scripts/run.sh

# または直接実行
open build/LaunchBoard.app
```

## 使い方

1. `Cmd + Space` でランチャーを表示
2. コマンドや検索ワードを入力
3. `ESC` または `Cmd + Space` で閉じる

> **注意**: `Cmd + Space` はmacOSのSpotlightと競合する可能性があります。
> Spotlightのショートカットを変更するか、本アプリのショートカットを変更してください。

## プロジェクト構造

```
launch-board/
├── build.zig           # Zigビルド設定
├── src/
│   └── core/
│       ├── main.zig        # Zigコアロジック
│       └── launch_board.h  # C ABIヘッダ
├── macos/
│   └── LaunchBoard/
│       ├── LaunchBoardApp.swift  # アプリエントリポイント
│       ├── AppDelegate.swift     # アプリデリゲート
│       ├── Views/
│       │   └── InputBarView.swift  # 入力バーUI
│       └── Core/
│           └── ZigBridge.swift     # Zig連携
├── scripts/
│   ├── build.sh        # ビルドスクリプト
│   └── run.sh          # 実行スクリプト
└── build/              # ビルド出力
```

## 開発

### Zigテスト

```bash
zig build test
```
