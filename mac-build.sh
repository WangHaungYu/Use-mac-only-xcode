#!/usr/bin/env bash
# 用 Mac 的 Xcode 編譯任意 iOS 專案資料夾,產生未簽章 IPA 到 out/<名稱>-mac-unsigned.ipa。簽章與安裝自己處理。
# 用法:./mac-build.sh <專案資料夾> [--name 名稱] [--scheme scheme] [--out 輸出資料夾]
# 連線設定見 .env.simple(.env,只用 SSH 金鑰)。專案要有 .xcodeproj、.xcworkspace 或 project.yml(xcodegen)。
set -uo pipefail
cd "$(dirname "$0")"; HERE=$(pwd)
[ $# -ge 1 ] || { echo "用法:$0 <專案資料夾> [--name 名稱] [--scheme scheme] [--out 輸出資料夾]"; exit 2; }
PROJ=$(cd "$1" 2>/dev/null && pwd) || { echo "找不到資料夾:$1"; exit 1; }; shift
NAME=$(basename "$PROJ"); SCHEME=""; OUT="$HERE/out"
while [ $# -gt 0 ]; do
  case "$1" in
    --name) NAME=${2:?--name 要接名稱}; shift 2 ;;
    --scheme) SCHEME=${2:?--scheme 要接名稱}; shift 2 ;;
    --out) OUT=${2:?--out 要接資料夾}; shift 2 ;;
    *) echo "不認得的選項:$1"; exit 2 ;;
  esac
done
case "$NAME" in *[!A-Za-z0-9._-]*|"") echo "名稱只能用英數字、點、底線、減號:$NAME"; exit 2 ;; esac
[ -f "$HERE/.env" ] || { echo "請先複製 .env.simple 成 .env 並填好"; exit 1; }
set -a; . "$HERE/.env"; set +a
: "${MAC_SSH:?.env 少了 MAC_SSH}"
PORT_ARGS=(); [ -n "${MAC_PORT:-}" ] && PORT_ARGS=(-p "$MAC_PORT")
SSH=(ssh "${PORT_ARGS[@]}" -o BatchMode=yes -o ConnectTimeout=15 "$MAC_SSH")
BASE="${MAC_DIR:-mac-xcode-build}/any/$NAME"
"${SSH[@]}" 'echo 連線成功:$(sw_vers -productVersion)' || { echo "SSH 連不上 $MAC_SSH(要用金鑰登入)"; exit 1; }
# 工具腳本放到 Mac(不依賴本專案的其他檔案)
"${SSH[@]}" "mkdir -p \"\$HOME/$BASE/src\" \"\$HOME/${MAC_DIR:-mac-xcode-build}/tools\"" || exit 1
scp "${PORT_ARGS[@]/-p/-P}" -q "$HERE/lib/remote-build.sh" "$MAC_SSH:${MAC_DIR:-mac-xcode-build}/tools/" || exit 1
echo "== 傳送專案:$PROJ"
rsync -az --delete -e "ssh ${PORT_ARGS[*]:-} -o BatchMode=yes" \
  --exclude .git --exclude build --exclude DerivedData --exclude '*.ipa' --exclude .env --exclude '.env.*' \
  "$PROJ"/ "$MAC_SSH:$BASE/src/" || exit 1
LOG="$HERE/build-$NAME.log"
echo "== 在 Mac 編譯(記錄在 build-$NAME.log)"
"${SSH[@]}" "bash \"\$HOME/${MAC_DIR:-mac-xcode-build}/tools/remote-build.sh\" \"\$HOME/$BASE/src\" \"\$HOME/$BASE/work\" \"\$HOME/$BASE/out/$NAME-mac-unsigned.ipa\" '$SCHEME'" 2>&1 | tee "$LOG"
[ "${PIPESTATUS[0]}" = 0 ] || { echo "編譯失敗,看 $LOG 最後的錯誤(貼出前先確認沒有個人資料)"; grep -nE 'error:' "$LOG" | head; exit 1; }
mkdir -p "$OUT" && OUT=$(cd "$OUT" && pwd) || { echo "無法建立輸出資料夾"; exit 1; }
scp "${PORT_ARGS[@]/-p/-P}" -q "$MAC_SSH:$BASE/out/$NAME-mac-unsigned.ipa" "$OUT/.any.tmp" && mv -f "$OUT/.any.tmp" "$OUT/$NAME-mac-unsigned.ipa" || exit 1
ls -lh "$OUT/$NAME-mac-unsigned.ipa"
echo "完成(尚未簽章)。"
