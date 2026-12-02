---
name: starred
description: 列出 Apple Box 裡打星號的素材，挑幾張接去生影片。使用者說「我挑出來的」「打星號的」「喜歡的那幾張」「把挑好的拿去做影片」「標起來的圖」時用。
---

# 挑星號素材、接去生影片（Apple Box）

## 紅線（照 Apple Box 平台規矩，一條都不能省）

1. **先報價**：生影片一律先 `quote_video`，不跳過。
2. **同意才送**：自動送開著時照平台三道保險直接送；自動送關著、或回 `budget_declined`，把報價卡 `card_text` 整張逐字貼出來，使用者明講同意才 `confirm_job(user_confirmed=true)`。回 `brake` 就問他要不要繼續，不自己叫 `continue_after_brake`。
3. **不重送**：`confirm_job` 出錯、5xx 或斷線，先 `list_jobs`／`get_job` 看有沒有建成，不要再按一次。
4. **只走 MCP**：只用 Apple Box 的 MCP 工具（伺服器名 applebox：Claude Code 外掛帶的叫 `mcp__plugin_applebox_applebox__*`，使用者自己另外加過同網址的就是 `mcp__applebox__*`；Codex 裡是 applebox 伺服器的工具），不直接打平台 API。

## 做法

1. **專案**：這輪講過就沿用；沒講過用 `list_projects` 拿最近的當建議值問一句。
2. **列出來**：`list_assets(only_starred=true)`（他講了 Cut 就加 `cuts`）。用表列：編號、素材 id、Cut、一句內容。回覆最後附「在 GRID 打開這組篩選」的連結。沒有星號素材就說一聲，問要不要先挑（`star_asset`）。
3. **挑**：問他要哪幾張、每張怎麼用：當首幀、首尾幀、還是多參考。多張時誰是首幀誰是尾幀用選項問，不自己猜。
4. **生影片**：每支照平台說明：問缺的（發生什麼事、時長、要不要聲音），優化照 `my_settings`，`quote_video` 帶參考素材和原本的 `cuts`；照上面紅線送單，`wait_job` 等結果。
5. **收尾**：列素材 id、實付，給平台回的 next_steps；提醒「打 /applebox:canvas 打開畫布，選同一個專案就看得到」。

## 不做的事

- 不幫他打星號或取消星號，除非他講。
- 不一次把所有星號素材都送去生；每支都要他挑過。
