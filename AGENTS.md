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
3. 執行 `./mac-build.sh <專案資料夾> [--name N] [--scheme S] [--out 資料夾]`(使用者指定 IPA 放哪就用 `--out`);長時間編譯請用足夠的 timeout 或背景執行,並查看 `build-<N>.log`。
4. 成功後只回報 `out/<N>-mac-unsigned.ipa` 的路徑與大小;提醒使用者尚未簽章。
5. 失敗時用 `grep -n 'error:' build-<N>.log` 找原因;貼給使用者前移除個人資訊(使用者名稱、路徑、IP)。

## 情境:你(AI)剛寫完 iOS 專案,下一步要在 Mac 編譯成 IPA
照順序做,每一步沒過就停下來告訴使用者,不要硬做:
1. **確認專案能編**:資料夾要有 `.xcodeproj`、`.xcworkspace` 或 `project.yml`。只有 `Package.swift` 不行,要先告訴使用者。
2. **取得本工具**:若還沒有,請使用者 clone `https://github.com/WangHaungYu/Use-mac-only-xcode.git`(或你自己 clone 到工作區)。先讀 `README.md` 與 `docs/注意事項.md`。
3. **檢查設定**:`.env` 是否存在、有沒有 `MAC_SSH`(不要印出內容)。沒有就請使用者照 `docs/安裝.md` 完成(Mac 開遠端登入、SSH 金鑰),**不要代填密碼或金鑰**。
4. **測連線**:`ssh -o BatchMode=yes <MAC_SSH> 'xcodebuild -version'`。失敗就把失敗訊息(去除個資)告訴使用者。
5. **檢查專案裡的機密**:專案內若有 `.p12`、`.mobileprovision`、私鑰,會被 rsync 傳到 Mac。先請使用者移走。
6. **編譯**:`./mac-build.sh <專案資料夾> --name <英數名稱> --out <使用者指定的資料夾>`。編譯可能超過數分鐘,用夠長的 timeout 或背景執行。
7. **驗證結果**:確認 `<資料夾>/<名稱>-mac-unsigned.ipa` 存在且大小合理(`ls -lh`);必要時 `unzip -l` 確認有 `Payload/*.app`。
8. **回報使用者**(簡短,繁體中文):IPA 路徑與大小、「尚未簽章」、下一步由使用者簽章安裝。失敗則附 `error:` 摘要(去個資)與建議。

### 與使用者及其他 AI 溝通
- 需要使用者動手的事(開遠端登入、放金鑰、填 `.env`)用清單列出具體指令,一次講完。
- 交給另一個 AI(例如使用者的 Claude)時,請它讀本檔,並附上:專案資料夾路徑、`--name`、`--out`、目前做到第幾步、遇到的錯誤(去個資)。不要傳 `.env` 內容、金鑰或密碼。
- 不確定時照實說「尚未在真實 Mac 驗證」,不要宣稱成功。

## 修改本 repo 時
- 腳本必須 `bash -n` 通過;用假的 ssh/rsync/scp/xcodebuild 測流程。
- `--name` 只允許 `[A-Za-z0-9._-]`;保留此檢查(避免 shell 注入)。
- 傳給遠端的參數要正確加引號。
- 沒在真實 Mac 驗證的事,不要寫成「已驗證」。
- 文件用繁體中文;改行為要同步更新 `README.md` 與 `docs/`。
