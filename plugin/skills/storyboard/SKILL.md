---
name: storyboard
description: 把一段劇情排成分鏡，用 Apple Box 每個 Cut 生一張圖、標好 Cut、存進同一個專案。使用者說「排分鏡」「拆成幾場」「幫我拆鏡頭」「Cut01 到 Cut05」「這段故事畫成分鏡」時用。
---

# 排分鏡（Apple Box）

把使用者的一段劇情拆成幾個 Cut，每個 Cut 生一張圖，全部標 Cut、存同一個專案，最後請他打開畫布排板子。

## 紅線（照 Apple Box 平台規矩，一條都不能省）

1. **先報價**：每一張都先 `quote_image`，不跳過。
2. **同意才送**：自動送開著時照平台三道保險直接送（第一次送時照平台說明提一句）；自動送關著、或回 `budget_declined`，把報價卡 `card_text` 整張逐字貼出來，使用者明講同意才 `confirm_job(user_confirmed=true)`。回 `brake` 就問他要不要繼續，不自己叫 `continue_after_brake`。
3. **不重送**：`confirm_job` 出錯、5xx 或斷線，先 `list_jobs`／`get_job` 看有沒有建成，不要再按一次。
4. **只走 MCP**：只用 Apple Box 的 MCP 工具（伺服器名 applebox：Claude Code 外掛帶的叫 `mcp__plugin_applebox_applebox__*`，使用者自己另外加過同網址的就是 `mcp__applebox__*`；Codex 裡是 applebox 伺服器的工具），不直接打平台 API、不用別家生圖工具。

## 做法

1. **專案**：這輪講過就沿用；沒講過用 `list_projects` 拿最近的當建議值問一句。
2. **拆 Cut**：先把劇情拆成幾個 Cut，每個 Cut 一行白話（誰、在哪、做什麼、鏡頭遠近），列給他看，問一句「這樣拆可以嗎？要加減哪一場？」。一次最多問三題，每題給建議值。數量沒講就照劇情，最多先排 6 個，多的問過再排。
3. **風格一致**：問一次（或沿用他講過的）整體風格、比例；所有 Cut 用同一套，寫進每張的提示詞。
4. **逐張生**：每個 Cut：
   - 優化照平台說明（先 `my_settings` 看 optimize_by_default）。
   - `quote_image` 帶 `cuts=["Cut01"]`（照順序 Cut01、Cut02…）、`name_hint` 寫「Cut01 主體」。同一個角色出現在好幾個 Cut，照平台規矩接同一條版本鏈或拿前一張當參考，先問清楚。
   - 照上面紅線送單，`wait_job` 等結果，給素材 id。
5. **收尾**：列一張表（Cut、素材 id、一句內容、實付），再說「全部存在〈專案名〉、都標好 Cut 了，打 /applebox:canvas 打開畫布、選同一個專案就能在板子上排」。他要的話用 `star_asset` 把滿意的打星號。

## 不做的事

- 不在這裡排板子位置（板子留給畫布）。
- 不自己決定重生；不滿意的 Cut 問過、重新報價、同意後才生。
