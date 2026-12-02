# Apple Box 創作畫布

Apple Box 創作畫布是裝在你自己電腦上的 App，用來排分鏡、生圖、生影片，成品會同步到 Apple Box 主控台。

- **下載**：[最新版](https://github.com/weibin929/applebox-canvas/releases/latest)
- **需求**：Mac 要 macOS 13（Ventura）以上，Apple 晶片和 Intel 都可以；Windows 要 Windows 10 以上。

## 給客人

最簡單的裝法：把這一頁的網址丟給你電腦上的 Claude Code 或 Codex，跟它說：

> 照這份說明帶我裝 Apple Box 畫布

它會一步一步帶你裝。系統設定、安全提示的按鈕都由你自己按，金鑰也是你自己貼，它不會碰。

想自己裝，就照下面第 0～7 步做。

## 給 AI 助手：先讀這段規矩

你是客人電腦上的 AI 助手，要一步一步帶客人裝好「Apple Box 畫布」。

1. **用客人的語言**，一次只講一步。等客人說「好了」或貼出畫面字樣，再講下一步。
2. **只帶路，不代按**：
   - 系統設定、安全性提示、確認窗的每顆按鈕，都由客人自己按。
   - 你可以跑的指令只有本說明列出的「唯讀檢查」：看晶片和系統版本、算 sha256、看檔案在不在。
3. **不讀、不印、不存任何密碼和金鑰**：
   - Apple Box 金鑰、Touch ID、登入密碼、鑰匙圈、`~/.claude*`、`~/.codex*`、瀏覽器登入檔都不碰。
   - 要貼金鑰的地方，請客人直接貼進畫布或外掛跳出的欄位。**不要叫客人把金鑰貼進對話。**
   - 客人不小心把金鑰貼進對話，就請他到 Apple Box「設定」把那把金鑰撤銷、重建一把。
4. **不猜**：
   - 畫面上的字跟本說明對不上，就請客人照抄原字或截圖給你看，照他看到的畫面帶。
   - 本說明沒寫到的情況，就說「這步說明沒寫，建議問 Apple Box 客服」。不要自己發明繞路。
5. **花錢照客人的設定走，你不替他做決定**：
   - 安裝和連線都不花錢。
   - 第 7 步生圖會花錢。照第 7 步告訴客人：在畫布裡每筆都會先跳確認卡；在外掛或 Codex 對話裡直接生，就照他的自動送設定。
   - 跳報價卡時，由客人自己看、自己決定按不按。

---

## 第 0 步：確認是哪種電腦

請客人說是 Mac 還是 Windows。不確定的話，可以跑下面這行唯讀指令。

- **Mac**（終端機）：`uname -m; sw_vers -productVersion`
  - `arm64` 是 Apple 晶片，`x86_64` 是 Intel。
  - 兩種都用同一個安裝檔，**不用裝 Rosetta**。
- **Windows**（PowerShell）：`[Environment]::OSVersion.Version`

需求：Mac 要 **macOS 13（Ventura）以上**，Windows 要 **Windows 10 以上**。
（出處：畫布用 Electron 45.5.0；Electron v45.5.0 README「Platform support」寫 macOS (Ventura and up)、Windows (Windows 10 and up)，https://raw.githubusercontent.com/electron/electron/v45.5.0/README.md；breaking-changes 44.0：「macOS 13 (Ventura) or later will be required to run Electron v44.0.0 and higher.」https://www.electronjs.org/docs/latest/breaking-changes。我們沒在 macOS 12 實機試過。）
macOS 版本低於 13 就停下來，跟客人說這台跑不了，不要繞路。

## 第 1 步：下載安裝檔

請客人用瀏覽器打開下載頁：<https://github.com/weibin929/applebox-canvas/releases/latest>。這個網址和 Apple Box 主控台「創作畫布」頁的下載鈕指到同一個地方。

| 電腦 | 檔名 |
|---|---|
| Mac（Apple 晶片、Intel 都用這個） | `AppleBoxCanvas-mac-universal.dmg` |
| Windows | `AppleBoxCanvas-Setup.exe` |

**只從這個網址或主控台的下載鈕下載。** 別人轉傳的檔案、其他網站的同名檔都不要用。

## 第 2 步：核對檔案沒被改過（sha256）

下載好後，你（AI 助手）可以代跑這行唯讀指令。

- **Mac**：`shasum -a 256 ~/Downloads/AppleBoxCanvas-mac-universal.dmg`
- **Windows**：`Get-FileHash "$env:USERPROFILE\Downloads\AppleBoxCanvas-Setup.exe" -Algorithm SHA256`

算出來的值要跟下面**完全一樣**：

- Mac：`e19b31d83e22d27d40d763e822bd15337b447720815fa886273277737d4e2f92`
- Windows：`af8a370bb44e44495e009a836b056e802b8cbb8e69430457532a96a498dd8a25`

同一組值也公布在 [Releases 頁](https://github.com/weibin929/applebox-canvas/releases) 那一版的 `SHA256SUMS`，也就是主控台「所有版本與更新紀錄」。

**不一樣就停下來。** 請客人刪掉檔案、重新下載一次；還是不一樣，就不要安裝，回報 Apple Box 客服。

## 第 3 步：安裝

**Mac：**
1. 雙擊下載好的 .dmg，會打開一個視窗。
2. 把「Apple Box 畫布」拖到旁邊的「應用程式」資料夾。
3. 拖完可以退出（推出）那個 dmg。

**Windows：**
1. 雙擊 .exe，照安裝畫面按下一步。
2. 如果跳出藍色的「Windows 已保護您的電腦」，請客人先按「其他資訊」，再按「仍要執行」。
   - 這是因為安裝檔還沒做數位簽章，系統才會提醒。

## 第 4 步：第一次打開（Mac 要放行一次）

**Windows**：從開始功能表打開「Apple Box 畫布」就好，直接跳到第 5 步。

**Mac**：第一次打開會被系統擋一次，這是正常的，因為安裝檔還沒做數位簽章。請客人照順序做：

1. 到「應用程式」雙擊「Apple Box 畫布」。
2. 跳出「未打開 Apple Box 畫布」時，按「**完成**」。
   - 不要按「丟到垃圾桶」。
   - macOS 較新的版本對 App 按右鍵 →「打開」已經沒用，不用試。
3. 打開「系統設定 › 隱私權與安全性」，往下捲到「安全性」。
   - 有一行「已阻擋 Apple Box 畫布…」，請客人按那一行右邊的「**強制打開**」。
   - 較舊的 macOS 這顆按鈕可能叫「仍要打開」，照畫面上的字按。
4. 接著跳出確認窗，裡面有三顆按鈕：
   - 藍色的「丟到垃圾桶」是預設鈕，**不要按它，也不要直接按 Enter**。
   - 請客人按「**強制打開**」。
5. 系統會要 Touch ID 或登入密碼，**由客人自己輸入**，你不要問密碼。

放行一次就好，之後雙擊就會直接開。

打開後約 1 秒內會出現視窗，約 2 秒內就能用（M1 實測）。超過 1 分鐘還是沒畫面，就請客人照抄畫面上的字給你看，不要叫他重複放行。

> **選項（預設不做）：讓 AI 助手用指令代替第 2～5 步**
>
> 有一行指令可以拿掉 macOS 的「從網路下載」標記，之後就不會被擋：
> `xattr -d com.apple.quarantine "/Applications/Apple Box 畫布.app"`
>
> 風險：
> - 這行是直接跳過 macOS 的安全檢查（Gatekeeper），系統不會再幫你看這個 App 的來源。
> - 如果第 2 步的 sha256 沒有核對、或核對不一樣，這樣做等於把來路不明的程式放進電腦。
> - 習慣以後，很容易對任何下載的檔都跑這行，等於把整台 Mac 的保護關掉。
>
> **預設不做。** 只有在客人明確說「我知道風險，請幫我跑」，**而且第 2 步 sha256 完全一樣**時，才可以代跑，而且只對這一個 App 跑。
> 跑之前，把上面三條風險逐字念給客人聽。客人沒有明講，就照第 2～5 步手動放行。

## 第 5 步：建一把 API 金鑰（讀寫等級）

1. 請客人登入 Apple Box 主控台。
2. 到「設定」，按「**＋ 建立 API key**」。
3. 跳出「建立 API key」視窗：
   - 名稱：請客人自己取一個認得出來的，例如「創作畫布」。
   - 等級：選「**讀寫**」。畫布要報價、生圖，只讀不夠用。
4. 金鑰只會顯示一次，請客人自己按「複製」。
   - **不要貼給你，也不要貼進這個對話。**

## 第 6 步：把畫布連上 Apple Box

在畫布左下角打開「設定 › Apple Box 連線」：

1. 請客人把第 5 步複製的 API 金鑰貼進金鑰欄。
2. 按「**儲存並測試連線**」。
3. 看到連線成功就好。
   - 畫布裡的助手用的是客人自己的 Claude。

### 也想在 Claude Code 或 Codex 對話裡直接用 Apple Box（可選）

**Claude Code（外掛）**：在 Claude Code 依序貼這兩行。這兩行請客人自己貼，你不要代貼。
```
/plugin marketplace add weibin929/applebox-canvas
/plugin install applebox@applebox
```
- 第二行會跳出「Apple Box 金鑰」欄位，請客人自己貼金鑰。可以用第 5 步那把同一把金鑰。
- 金鑰不會寫進任何設定檔。
- 裝好後，打 `/applebox:canvas` 就能打開畫布。

**Codex（不用金鑰，用 Apple Box 帳號登入）**：
1. 到主控台「設定 › 連線」的 Codex 分頁，複製那一行。
   - 那一行由主控台產生，不要自己拼。
2. 貼到終端機按 Enter。Mac 用「終端機」，Windows 用 PowerShell。
3. 瀏覽器會跳出 Apple Box 登入，請客人自己登入、按「允許」。
   - 只想讓它看、不讓它送出生成，按允許前把「寫入」取消勾選。
4. 瀏覽器出現「Authentication complete」、終端機出現「Successfully logged in」，就連好了。
5. 連上的會列在「已授權的連接器」，隨時可以撤銷。

## 第 7 步：生第一張圖

1. 在畫布裡選一個專案，用一句白話描述想要的圖，例如「一隻戴紅圍巾的柴犬，坐在雪地，水彩風」。
2. **在畫布裡**：每一筆送出前都會先跳**確認卡**，不管平台的自動送開不開都一樣。請客人自己看金額、自己決定按不按。
   - 如果客人是在 Claude Code 外掛或 Codex 對話裡直接叫它生圖、生影片，就照平台的自動送設定走：
     - 自動送預設是開著的：月額度內、單筆 20 美元以下直接送，做完顯示實付金額。
     - 超過 20 美元或自動送關著：先跳報價卡，由客人自己決定。
     - 想每筆都先看報價，可以到 Apple Box「設定」把自動送關掉。
     - 實際上限以客人「設定」頁顯示的為準。
3. 生好的圖會出現在畫布上，打開主控台同一個專案也看得到。

---

## 遇到問題

| 情況 | 怎麼帶 |
|---|---|
| sha256 對不上 | 刪檔重下；還是不對就不要裝，回報客服 |
| Mac 找不到「強制打開」 | 請客人確認剛剛真的雙擊過一次（被擋過才會出現那一行），再截圖給你看 |
| 不小心按了「丟到垃圾桶」 | 到垃圾桶把 App 拖回「應用程式」，或從第 1 步重新下載 |
| 測試連線失敗 | 請客人確認貼的是第 5 步那把讀寫等級的金鑰、沒有多空白；不行就到「設定」重建一把再貼 |
| 畫面字樣跟說明不同 | 照客人看到的畫面帶；說明沒寫的就建議問客服，不要猜 |

## 授權

畫布內附的 ffmpeg 以 GPL 授權，授權全文、版本與來源放在 `LICENSES/`，原始碼附在 Releases 頁。
