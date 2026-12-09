#!/usr/bin/env bash
#
# 安全版 EverythingMac を自分の Mac でビルドして /Applications に入れる。
#
# 1. 安全チェック（通信・外部コマンド・キーチェーン・外部パッケージがないか）
# 2. Release ビルド（Debug だと検索が約100倍遅い）
# 3. この Mac 専用の署名（ad-hoc）で /Applications/EverythingMac.app に配置
#
# 使い方: ./scripts/build-dev.sh
set -euo pipefail

cd "$(dirname "$0")/.."
./scripts/check-safety.sh

cd App
xcodegen generate
xcodebuild -project EverythingMac.xcodeproj -scheme EverythingMac \
  -configuration Release -derivedDataPath ../.build/xcode clean build

APP="../.build/xcode/Build/Products/Release/EverythingMac.app"
if [[ ! -d "$APP" ]]; then
    printf 'ビルド結果が見つかりません: %s\n' "$APP" >&2
    exit 1
fi
codesign --verify --deep --strict "$APP"

ditto "$APP" "/Applications/EverythingMac.app"

echo
echo "完了: /Applications/EverythingMac.app"
echo "初回（とビルドし直した後）は、システム設定 > プライバシーとセキュリティ >"
echo "フルディスクアクセス で EverythingMac をオンにしてください。"
