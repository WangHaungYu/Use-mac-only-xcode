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
./mac-build.sh ~/專案資料夾 --name MyApp
# 結果:out/MyApp-mac-unsigned.ipa
```

## 流程
```
Linux ──ssh/rsync──▶ Mac(xcodegen → xcodebuild,不簽章)──scp──▶ Linux out/*.ipa
```
