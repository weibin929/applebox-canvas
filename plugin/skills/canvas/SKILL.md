---
name: canvas
description: 打開 Apple Box 畫布。使用者說「打開畫布」「畫布在哪」「開 Apple Box 畫布」「我要在板子上排」「去畫布看」時用；畫布開著就打開，有裝就啟動，沒裝就給下載頁。
allowed-tools: Bash(powershell.exe -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_SKILL_DIR}/scripts/find-canvas.ps1") Bash(sh "${CLAUDE_SKILL_DIR}/scripts/find-canvas.sh") PowerShell(powershell.exe -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_SKILL_DIR}/scripts/find-canvas.ps1")
---

# 打開 Apple Box 畫布

Apple Box 畫布是裝在使用者自己電腦上的桌面程式（只在 127.0.0.1:5211 開）。這個技能只負責找到它、打開它。

## 做法

1. 照使用者的系統跑**一次**偵測腳本，原樣照抄下面的指令，不要改參數：
   - Windows：`powershell.exe -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_SKILL_DIR}/scripts/find-canvas.ps1"`
   - Mac：`sh "${CLAUDE_SKILL_DIR}/scripts/find-canvas.sh"`
   - 在 Codex 裡沒有 `${CLAUDE_SKILL_DIR}` 這個代換：它就是這份 SKILL.md 所在的資料夾，自己換成完整路徑再跑。
2. 看輸出的 `STATUS=` 那行，用一兩句白話回：
   - `running`＋`ACTION=focus-app`：畫布已經開著，剛把畫布視窗叫到前面了。
   - `running`＋`ACTION=none`：畫布在跑，但這台電腦找不到安裝好的畫布程式；請他直接切到畫布視窗，或照 `GUIDE=` 教學頁下載安裝。不要自己另外去開網址。
   - `installed`：畫布有裝，剛幫你啟動了，等幾秒視窗會跳出來。
   - `missing`：這台電腦還沒裝畫布。把 `DOWNLOAD=` 的網址給他，說「下載安裝後再打一次 /applebox:canvas」；`GUIDE=` 是教學頁，一起給。
3. 腳本跑不起來（找不到 powershell／sh、被擋）：不要自己另外寫指令去翻資料夾或登錄，直接給教學頁 https://applebox.cc/lightcraft#/canvas-guide。

## 不做的事

- **不把這段對話接到畫布**：畫布裡的 agent 是另外一個 Claude，兩邊的對話接不起來。使用者問到就說：在這裡生的圖和影片都存在 Apple Box 專案裡，打開畫布選同一個專案就看得到素材；對話本身不會搬過去。
- 這個技能不碰錢、不打 API、不讀金鑰。要生圖、生影片只走 Apple Box 的 MCP 工具（照平台規矩先報價）。
- 畫布裡要再貼一次 Apple Box 金鑰（畫布左下「設定 › Apple Box 連線」），跟這個外掛的金鑰分開存；可以用同一把。
