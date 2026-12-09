#!/usr/bin/env bash
#
# 安全版のチェック: アプリ本体と検索エンジンのソースに、
# 通信・外部コマンド実行・認証情報アクセスのコードが入っていないことを確かめる。
# 元のリポジトリの更新を取り込んだときは、ビルドの前に必ず実行してください。
set -euo pipefail
cd "$(dirname "$0")/.."

# 見つかったら失敗にするパターン（説明: 正規表現）
patterns=(
  "通信:URLSession|URLRequest|NWConnection|NWListener|CFSocket|CFStream|WKWebView"
  "Webアドレス:\"https?://"
  "外部コマンド:Process\\(|NSTask|posix_spawn|(^|[^.[:alnum:]_])system\\(|popen\\("
  "スクリプト実行:osascript|NSAppleScript|OSAScript|/bin/(ba|z)?sh"
  "ネットワークのマウント:NetFS|FSMountServer"
  "キーチェーン:SecItem|SecKeychain|kSecClass"
  "自動アップデート:Sparkle|SUUpdater"
  "外部パッケージ:\\.package\\(url"
)

failed=0
for entry in "${patterns[@]}"; do
  label="${entry%%:*}"
  regex="${entry#*:}"
  if hits=$(grep -rnE "$regex" App/Sources Sources Package.swift 2>/dev/null); then
    printf '✗ %s が見つかりました:\n%s\n\n' "$label" "$hits"
    failed=1
  fi
done

if [[ -n "$(git ls-files 'Package.resolved')" ]]; then
  echo "✗ Package.resolved があります（外部パッケージが追加された可能性）"
  failed=1
fi

if [[ $failed -ne 0 ]]; then
  echo "安全チェック失敗: 上のコードを確認してください。"
  exit 1
fi
echo "✓ 安全チェック OK（通信・外部コマンド・キーチェーン・外部パッケージなし）"
