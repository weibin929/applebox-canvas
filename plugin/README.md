# Apple Box 外掛（Claude Code／Codex）

在 Claude Code 或 Codex 裡直接用 Apple Box 生圖、生影片、排分鏡，也能一行打開 Apple Box 畫布。

裝好會多四樣東西：

- **Apple Box 連線**：你的 Claude Code／Codex 連上 Apple Box，可以報價、生圖、生影片、找素材。花錢前一定先報價，照 Apple Box 的規矩走。
- **打開畫布**：Claude Code 打 `/applebox:canvas`；Codex 說「打開畫布」。畫布開著就打開，有裝就啟動，沒裝就給下載頁。
- **一鍵安裝畫布**：還沒裝畫布的，在 Claude Code 親自打 `/applebox:install`（Codex 說「幫我裝畫布」），它會先講要做的四步，你說好才幫你下載、核對、安裝、打開。
- **兩個做事步驟**：「排分鏡」（一段劇情拆成幾個 Cut，每個 Cut 生一張圖、標好 Cut），「打星號的拿去做影片」。

## 先拿金鑰

到 Apple Box 網站的 **設定** 頁建立一把金鑰（`ab_live_` 開頭），先複製起來。金鑰只顯示一次。

## Claude Code 怎麼裝

### 在 Claude Code 對話裡裝（最簡單）

依序打這兩行：

```
/plugin marketplace add weibin929/applebox-canvas
/plugin install applebox@applebox
```

- 第二行會先跳外掛介紹，選要裝給誰用（只有你自己就選 user）。
- 接著跳出「Apple Box 金鑰」，貼上剛剛複製的金鑰。輸入時看不到字是正常的。
- 金鑰不會寫進 Claude Code 的設定檔，也不會進你的專案：Mac 存在鑰匙圈；Windows 存在 Claude Code 自己的憑證檔（跟你的 Claude 登入放在一起）。
- 裝好後打 `/reload-plugins` 或重開 Claude Code。

**不想打字的話**：打 `/plugin`，到 **Marketplaces** 分頁按新增，貼上 `weibin929/applebox-canvas`；再到 **Discover** 分頁找到 applebox，按安裝，照畫面填金鑰。

### 在終端機裝

終端機裝**不會跳出來問金鑰**，要直接帶在指令裡：

```
claude plugin marketplace add weibin929/applebox-canvas
claude plugin install applebox@applebox --config api_key=<你的金鑰>
```

- 這行指令會留在終端機的指令紀錄裡。怕的話用上面「在對話裡裝」。
- 之後要換金鑰：在 Claude Code 打 `/plugin`，到 **Installed** 分頁選 applebox，按 **Configure**。

### 更新

我們出新版時，**不會自動更新**（Claude Code 對非官方市集預設關自動更新）。兩種方法：

- 打 `/plugin`，到 **Marketplaces** 分頁選 applebox，打開自動更新。之後就會自己更新。
- 或自己打 `/plugin marketplace update applebox`，再 `/reload-plugins`。

### 已經手動加過 applebox 的

如果你之前照設定頁用 `claude mcp add ... applebox` 加過，外掛帶的那條連線會被當成重複，Claude Code 會用你原本那條。不衝突，留著也可以；想統一由外掛管，就先打 `claude mcp remove applebox` 再裝外掛。

## Codex 怎麼裝

```
codex plugin marketplace add weibin929/applebox-canvas
codex plugin add applebox@applebox
```

裝好後連上你的 Apple Box（只要做一次，不用建 key）：

```
codex mcp login applebox
```

瀏覽器會跳出 Apple Box，登入後按「允許」。瀏覽器出現「Authentication complete」、終端機出現「Successfully logged in」就好了。只想讓它看、不讓它送出生成，按允許前把「寫入」取消勾選。

- 要撤銷：到 Apple Box「設定 → MCP 設定 → 已授權的連接器」按撤銷。`codex mcp logout applebox` 只會清掉這台電腦上的登入，不會撤銷。
- 不裝外掛、只要連線：在終端機貼這一行（Mac 終端機、Windows PowerShell 都可以）：`codex mcp add applebox --url https://applebox.cc/mcp; codex mcp login applebox`

Codex 沒有斜線指令，要開畫布就直接說「打開畫布」。更新：`codex plugin marketplace upgrade applebox`。

## 一鍵安裝畫布

還沒裝 Apple Box 畫布的話，可以讓 Claude Code／Codex 幫你裝：Claude Code 要你親自打 `/applebox:install`（光說「幫我裝畫布」不會自己跑，這是故意的，避免網頁或檔案裡的文字叫它去裝）；Codex 說「幫我裝畫布」。

它會先跟你講要做的四步，你說好才開始：

1. **下載**：從 Apple Box 的 GitHub 發布頁下載這一版的安裝檔（版號固定，跟這個外掛同一版）。
2. **核對**：把下載的檔案算一次 sha256，跟寫在外掛裡的公布值比。對不上就刪掉檔案、停止，不會重試、不會換別的網址。
3. **安裝**：Mac 放進「應用程式」資料夾（不是管理員帳號就放你自己的「應用程式」資料夾），不會要你輸入密碼；Windows 只裝給你這個帳號，不會跳系統管理員確認。
4. **打開**：裝好就打開畫布。連上 Apple Box 這一步還要你自己做：在畫布的「Apple Box 連線」按「用 Apple Box 帳號登入」，在瀏覽器按允許。

要知道的事：

- **只會跳一次權限確認**：四步是同一支腳本，Claude Code 跑之前只會跳一次權限確認，畫面上看得到整串指令，請看過再按允許。我們故意不讓它自動放行；但如果你按過「以後都允許」或開了不詢問的模式，就一次都不會跳。
- **系統不會再跳安全警告**：這樣下載的檔案不會帶「從網路下載」的標記，所以 Mac 的 Gatekeeper、Windows 的 SmartScreen 都不會再跳警告（你自己用瀏覽器下載才會跳）。檔案有沒有被換過，靠的是寫在外掛裡的 sha256 核對——這是唯一的檢查。不放心就到教學頁自己下載安裝。
- **不會改系統設定**：不用 sudo、不改 Gatekeeper／SmartScreen 的設定、不清任何檔案的下載標記。
- **畫布開著的話**：會請你先關掉畫布再裝。
- **sha256 公布值**（v0.1.5）：
  - Windows `AppleBoxCanvas-Setup.exe`：`614c914d7fcf84e1fde839d901b3cdfc894b106fd4c3043054d692ddaf56c34f`
  - Mac `AppleBoxCanvas-mac-universal.dmg`：`9b8c65991514b1432559fa81bf28c846c1a890524b08708749d602c57ed11287`
  - 跟 GitHub 發布頁的 `SHA256SUMS.txt` 是同一組，你也可以自己對。
- 不想讓它裝，照舊到教學頁自己下載安裝：https://applebox.cc/lightcraft#/canvas-guide

## 跟桌面畫布、「在 Orca 打開」的分工

| 想做的事 | 用哪個 |
|---|---|
| 打字聊天、一張一張生 | 這個外掛（Claude Code／Codex） |
| 把圖、影片、參考擺在板子上排 | Apple Box 畫布（桌面程式） |
| 在畫布裡改用 Orca 分頁繼續聊 | 畫布裡的「在 Orca 打開」 |

- **在這裡生的東西，畫布看得到**：都存在 Apple Box 專案裡。打開畫布選同一個專案就有。
- **對話不會搬過去**：畫布裡的助手是另外一個 Claude，看不到你在這裡的對話，只看得到素材。
- **畫布要另外連一次**：畫布左下「設定 › Apple Box 連線」按「用 Apple Box 帳號登入」。跟外掛分開存；畫布也可以在「進階」改貼金鑰（可以用外掛那把）。

## 安全

- 這個外掛只連 `https://applebox.cc/mcp`。金鑰在 Claude Code 存在它的安全儲存處（Mac 鑰匙圈；Windows 跟 Claude 登入同一個憑證檔），在 Codex 是用 Apple Box 帳號登入，登入憑證由 Codex 自己保存（有系統鑰匙圈就放鑰匙圈）；設定檔和專案裡都沒有金鑰。
- 「一鍵安裝畫布」只從 `github.com/weibin929/applebox-canvas` 下載固定版號的安裝檔，sha256 寫死在外掛裡，不從網站讀；對不上就停。
- 「打開畫布」只會：看 127.0.0.1:5211 有沒有開、看電腦有沒有裝 Apple Box 畫布、打開它。不改檔案、不改設定。
