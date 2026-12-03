---
name: install
description: 幫使用者下載並安裝 Apple Box 畫布（桌面程式）。Claude Code 只有使用者親自打 /applebox:install 才會跑；Codex 只在使用者明講「幫我裝畫布」「安裝 Apple Box 畫布」時用。打開畫布用 canvas 技能。
disable-model-invocation: true
---

# 安裝 Apple Box 畫布

這個技能會**從網路下載一個程式並在使用者電腦上安裝、執行**。所以一定要先講清楚、等他說好，跑的時候讓他看得到整串指令、自己按允許。

## 跑之前：先講清楚，等他說好

先用白話把下面四步講給使用者聽，問他「要我現在開始嗎？」。**他明講好、可以、裝吧，才跑。** 他沒回或說不要，就不跑，改給教學頁 https://applebox.cc/lightcraft#/canvas-guide。

1. **下載**：從 Apple Box 的 GitHub 發布頁下載畫布 v0.1.4 的安裝檔（Mac 是 .dmg、Windows 是 Setup.exe）。
2. **核對 sha256**：跟這個外掛裡寫死的 sha256 比對，對不上就刪掉檔案、停止，不會重試。
3. **安裝**：Mac 複製到「應用程式」資料夾（不是管理員帳號就裝到自己的「應用程式」資料夾，不會要密碼）；Windows 執行安裝檔，只裝給目前這個帳號，不會跳系統管理員確認。
4. **打開**：裝好後打開畫布。金鑰這一步還沒自動化，打開後要自己做：在畫布左下「設定 › Apple Box 連線」打開連線視窗 → 展開「進階：改用金鑰」→ 貼上金鑰 → 按「儲存並測試連線」。

也要講兩件實話：
- 跑的時候 Claude Code 只會跳**一次**權限確認（四步是同一支腳本），請他看過整串指令再按允許。
- 這樣下載的檔案不會帶「從網路下載」的標記，所以 Mac／Windows **不會再跳安全警告**；檔案有沒有被換過，只靠外掛裡寫死的 sha256 核對。不放心就請他到教學頁自己下載。

**Codex 也照講**：Codex 每一步可能會問「允許這一次」，請他看過再按。**就算使用者在 Codex 開了完全放行（full access）模式，也一樣要先講四步、等他說好才跑**，不能因為不會跳確認就直接跑。

## 做法

1. 使用者說好之後，照他的系統跑**一次**，原樣照抄下面的指令，不要改、不要加參數：
   - Windows：`powershell.exe -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_SKILL_DIR}/scripts/install-canvas.ps1"`
   - Mac：`sh "${CLAUDE_SKILL_DIR}/scripts/install-canvas.sh"`
   - 在 Codex 裡沒有 `${CLAUDE_SKILL_DIR}` 這個代換：它就是這份 SKILL.md 所在的資料夾，自己換成完整路徑再跑。
2. 看輸出最後的 `RESULT=` 和 `MESSAGE=`，用一兩句白話回：
   - `installed`：裝好了，畫布正在打開。提醒他在畫布左下「設定 › Apple Box 連線」打開連線視窗 → 展開「進階：改用金鑰」→ 貼上金鑰 → 按「儲存並測試連線」（`MESSAGE_KEY=` 那行）。
   - `canvas-running`：畫布現在開著，請他先關掉畫布，再叫你裝一次。
   - `sha-mismatch`：照念 `MESSAGE=`。**這是安全警示**：下載的檔案跟公布的不一樣，已經刪掉、停止了。不要重試、不要換別的網址或別的方法下載，請他到教學頁回報。
   - `download-failed`、`no-curl`、`install-failed`、`installed-not-found`、`error`：照念 `MESSAGE=`，給教學頁，讓他自己下載安裝。
3. 有 `NOTE=` 行就一起轉告。

## 不做的事

- **失敗不重試、不換網址、不自己另寫指令**去下載、安裝、改權限。腳本停了就停了，給教學頁。
- 不准用 sudo、不准改系統的安全設定（Mac 的 Gatekeeper、Windows 的 SmartScreen、下載標記、執行原則），也不教使用者這樣做。
- 不碰金鑰：不讀、不印、不叫使用者把金鑰貼在對話裡。金鑰請他直接貼在畫布設定頁。
- 不碰錢、不打 Apple Box 的 API。
