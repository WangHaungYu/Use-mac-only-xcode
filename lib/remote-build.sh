#!/usr/bin/env bash
# 在 Mac 上執行:編譯任意 iOS 專案資料夾,產生未簽章 IPA。通常由 ../mac-build.sh 呼叫。
# 用法:remote-build.sh <專案資料夾> <工作資料夾> <輸出 ipa> [scheme]
set -euo pipefail
SRC=$(cd "$1" && pwd); WORK=$2; IPA=$3; SCHEME=${4:-}
command -v xcodebuild >/dev/null || { echo "這台 Mac 沒有 xcodebuild(xcode-select -p 檢查)" >&2; exit 1; }
rm -rf "$WORK"; mkdir -p "$WORK"
cd "$SRC"
if [ -f project.yml ] && ! ls -d ./*.xcodeproj >/dev/null 2>&1; then
  command -v xcodegen >/dev/null || { echo "專案用 project.yml,需要 xcodegen(brew install xcodegen)" >&2; exit 1; }
  xcodegen generate
fi
if ls -d ./*.xcworkspace >/dev/null 2>&1; then
  TARGET=(-workspace "$(ls -d ./*.xcworkspace | head -n 1)")
elif ls -d ./*.xcodeproj >/dev/null 2>&1; then
  TARGET=(-project "$(ls -d ./*.xcodeproj | head -n 1)")
else
  echo "找不到 .xcodeproj、.xcworkspace 或 project.yml(只有 Package.swift 的專案這支腳本不支援)" >&2; exit 1
fi
if [ -z "$SCHEME" ]; then
  SCHEME=$(xcodebuild "${TARGET[@]}" -list -json | python3 -c 'import json,sys; d=json.load(sys.stdin); s=(d.get("project") or d.get("workspace"))["schemes"]; print(s[0] if s else "")')
  [ -n "$SCHEME" ] || { echo "找不到 scheme,請用 --scheme 指定" >&2; exit 1; }
  echo "使用 scheme:$SCHEME"
fi
xcodebuild "${TARGET[@]}" -scheme "$SCHEME" -configuration Release -sdk iphoneos \
  -destination 'generic/platform=iOS' -derivedDataPath "$WORK/build" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" build
APP=$(find "$WORK/build/Build/Products" -maxdepth 2 -name '*.app' | head -n 1)
[ -n "$APP" ] || { echo "沒有產生 .app(scheme 可能不是 App)" >&2; exit 1; }
mkdir -p "$WORK/ipa/Payload"; cp -R "$APP" "$WORK/ipa/Payload/"
( cd "$WORK/ipa" && zip -qry out.ipa Payload )
mkdir -p "$(dirname "$IPA")"
cp "$WORK/ipa/out.ipa" "$IPA.tmp" && mv -f "$IPA.tmp" "$IPA"
echo "完成:$IPA(尚未簽章)"
