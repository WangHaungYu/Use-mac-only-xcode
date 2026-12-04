# 給機器人(AI 代理)讀的規則

這個 repo 讓 Linux 透過 SSH 使用 Mac 的 Xcode 編譯 iOS 專案並取回未簽章 IPA。使用或修改前請遵守:

## 禁止
- 不要讀取、印出、提交、貼出 `.env`、SSH 私鑰、密碼、token、憑證(.p12、.mobileprovision)。
- 不要向使用者索取 Apple ID、密碼、驗證碼、憑證。需要時請使用者自己操作。
- 不要把使用者的帳號、IP、網域寫進 repo(公開 repo)。
- 不要在 Mac 上執行 `rm -rf` 於 `MAC_DIR` 以外的路徑;不要改 `MAC_DIR` 指向既有資料夾。
- 不要加入簽章、安裝、上傳 App Store 的功能,除非使用者明確要求。
- **未經使用者明確同意(例如「上傳」)不要 `git push`。**

## 使用方式
1. 確認 `.env` 存在且有 `MAC_SSH`(只檢查是否存在,不要輸出內容)。
2. 先測連線:`ssh -o BatchMode=yes <MAC_SSH> 'xcodebuild -version'`。失敗就請使用者處理,不要改用密碼。
3. 執行 `./mac-build.sh <專案資料夾> [--name N] [--scheme S]`;長時間編譯請用足夠的 timeout 或背景執行,並查看 `build-<N>.log`。
4. 成功後只回報 `out/<N>-mac-unsigned.ipa` 的路徑與大小;提醒使用者尚未簽章。
5. 失敗時用 `grep -n 'error:' build-<N>.log` 找原因;貼給使用者前移除個人資訊(使用者名稱、路徑、IP)。

## 修改本 repo 時
- 腳本必須 `bash -n` 通過;用假的 ssh/rsync/scp/xcodebuild 測流程。
- `--name` 只允許 `[A-Za-z0-9._-]`;保留此檢查(避免 shell 注入)。
- 傳給遠端的參數要正確加引號。
- 沒在真實 Mac 驗證的事,不要寫成「已驗證」。
- 文件用繁體中文;改行為要同步更新 `README.md` 與 `docs/`。
