# Use-mac-only-xcode

只把 Mac 當成「Xcode 編譯機」:所有操作都在 Linux(Ubuntu/Docker)上下指令,透過 SSH 叫 Mac 編譯 iOS 專案,取回**未簽章 IPA**。簽章與安裝自己處理。

> 狀態:只用假的 ssh/rsync/scp/xcodebuild 測過流程,**尚未在真的 Mac 上驗證**。第一次請用小專案試。

文件:
- [安裝與設定](docs/安裝.md)
- [使用方式](docs/使用.md)
- [使用者注意事項](docs/注意事項.md)
- [給機器人讀的規則](AGENTS.md)(同內容的 [CLAUDE.md](CLAUDE.md) 會指向它)

## 一分鐘版
```bash
git clone https://github.com/WangHaungYu/Use-mac-only-xcode.git && cd Use-mac-only-xcode
cp .env.simple .env      # 填 MAC_SSH=帳號@Mac位置
./mac-build.sh ~/專案資料夾 --name MyApp [--out 指定資料夾]
# 結果:out/MyApp-mac-unsigned.ipa(或 --out 指定的資料夾)
```

## 用機器人操作(建議)
1. 把這個 repo clone 下來,叫機器人先讀 [AGENTS.md](AGENTS.md)(Claude Code 會自動讀)。
2. 機器人會測 SSH、跑 `./mac-build.sh`,並告訴你 IPA 在 `out/` 的哪裡與下一步指令。
3. 編譯失敗時,把 `build-<名稱>.log` 最後的 `error:` 給機器人,它會協助修正。
4. 輸出是**未簽章** IPA,簽章與安裝由你自己處理。

**機器人無法代做、你要先完成的設定**(詳見 [安裝](docs/安裝.md)):
- Mac 開「遠端登入」並裝好 Xcode。
- Linux 用 **SSH 金鑰**登入 Mac(不支援密碼)。
- `cp .env.simple .env`,填 `MAC_SSH`。

## 流程
```
Linux ──ssh/rsync──▶ Mac(xcodegen → xcodebuild,不簽章)──scp──▶ Linux out/*.ipa
```
