# Apple Box 畫布一鍵安裝（Windows）。1202 施工4；使用者「一步到位」，監工 22:2x 派。
# 四步：1 下載＋核 sha256 → 2 執行安裝檔（每使用者 oneClick，不跳 UAC）→ 3 金鑰帶進畫布（還沒做，留位子）→ 4 打開畫布（叫既有 find-canvas）。
# 規矩：下載網址與 sha256 寫死在這一版（不從網站、不從平台讀）；sha 不對就刪檔、停，不重試、不換網址。
#       不提權、不動系統的安全設定；暫存檔放 %TEMP%，結束一律刪。
# 輸出一行一欄：STEP=…、RESULT=…、MESSAGE=…（白話）。成功結束碼 0。
# 用法：powershell.exe -NoProfile -ExecutionPolicy Bypass -File install-canvas.ps1              正式裝
#       ... -File install-canvas.ps1 -PrintPlan     只印要連的網址和 sha256，不下載
#       ... -File install-canvas.ps1 -CheckOnly     下載＋核 sha256＋看下載標記，不執行安裝檔（本機測試用）
param([switch]$PrintPlan, [switch]$CheckOnly)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$Product = 'Apple Box 畫布'
$Version = '0.1.5'
$Sha256 = '614c914d7fcf84e1fde839d901b3cdfc894b106fd4c3043054d692ddaf56c34f'
$Url = "https://github.com/weibin929/applebox-canvas/releases/download/v$Version/AppleBoxCanvas-Setup.exe"
$Proto = '=https'
$Port = 5211
$TmpParent = $env:TEMP
$Dry = $env:APPLEBOX_CANVAS_DRY -eq '1'
$Find = Join-Path $PSScriptRoot '..\..\canvas\scripts\find-canvas.ps1'

function Out-Field([string]$k, [string]$v) { [Console]::Out.WriteLine("$k=$v") }
function Stop-Install([string]$result, [string]$msg, [int]$code = 1) {
  Out-Field 'RESULT' $result
  Out-Field 'MESSAGE' $msg
  throw [System.OperationCanceledException]::new("$code")
}

# >>> 乾跑覆寫（只有 APPLEBOX_CANVAS_DRY=1 才讀；乾跑核完 sha 就停，一律不執行、不打開）
if ($Dry) {
  if ($env:APPLEBOX_INSTALL_URL) {
    # 只准 http://127.0.0.1:<數字埠>/<路徑>：真的解析主機（資安 P9 低-2：127.0.0.1:1@example.com 的主機是 example.com），
    # 另外不准 @、反斜線、空白，埠後面一定要接 /
    $u = $env:APPLEBOX_INSTALL_URL
    $x = $null
    $portPart = if ($u.StartsWith('http://127.0.0.1:')) { $u.Substring('http://127.0.0.1:'.Length) } else { '' }
    $okDry = $u.StartsWith('http://127.0.0.1:') -and ($u -notmatch '[@\\\s]') -and ($portPart -match '^[0-9]{1,5}/') -and
      [System.Uri]::TryCreate($u, [System.UriKind]::Absolute, [ref]$x) -and $x.Scheme -eq 'http' -and $x.Host -eq '127.0.0.1' -and -not $x.UserInfo
    if ($okDry) { $Url = $u; $Proto = '=http' }
    else { Out-Field 'RESULT' 'bad-dry-url'; Out-Field 'MESSAGE' '乾跑網址只准本機 127.0.0.1，不認，停止'; exit 3 }
  }
  if ($env:APPLEBOX_INSTALL_SHA256) { $Sha256 = $env:APPLEBOX_INSTALL_SHA256 }
  if ($env:APPLEBOX_INSTALL_TMP) { $TmpParent = $env:APPLEBOX_INSTALL_TMP }
  if ($env:APPLEBOX_CANVAS_PORT) { $Port = [int]$env:APPLEBOX_CANVAS_PORT }
}
# <<< 乾跑覆寫

# 使用者名稱有中文時 %TEMP% 會是 8.3 短路徑（像 C:\Users\AB0161~1\...），Remove-Item 認不得 → 先轉成長路徑
try { $TmpParent = (Get-Item -LiteralPath $TmpParent).FullName } catch { }

if ($PrintPlan) {
  Out-Field 'VERSION' $Version
  Out-Field 'URL' $Url
  Out-Field 'SHA256' $Sha256
  exit 0
}

$work = $null
$exitCode = 0
try {
  # 0) 畫布開著就先停：開著的畫布換不了檔案
  $running = $false
  try {
    $j = Invoke-RestMethod -Uri "http://127.0.0.1:$Port/api/status" -TimeoutSec 2 -UseBasicParsing
    $running = ($j -isnot [string]) -and ($null -ne $j.root) -and ($null -ne $j.features)
  } catch { $running = $false }
  if ($running) { Stop-Install 'canvas-running' '畫布現在開著，請先關掉畫布（右上角 ×，再到右下角圖示按結束），再叫我裝一次' 2 }

  # 1) 下載＋核 sha256（用 Windows 內建的 curl.exe，只准 https、不重試）
  Out-Field 'STEP' "download VERSION=$Version URL=$Url"
  $curl = Join-Path $env:SystemRoot 'System32\curl.exe'
  if (-not (Test-Path -LiteralPath $curl)) { Stop-Install 'no-curl' '這台 Windows 沒有內建 curl（Windows 10 1803 以前），請改到教學頁下載安裝：https://github.com/weibin929/applebox-canvas/releases' }
  $work = Join-Path $TmpParent ('applebox-canvas-install-' + [guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $work | Out-Null
  $exe = Join-Path $work 'AppleBoxCanvas-Setup.exe'
  & $curl -fsSL --proto $Proto --max-redirs 5 -m 900 -o $exe $Url
  if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $exe)) {
    Stop-Install 'download-failed' '下載失敗（網路或 GitHub 連不上），停止安裝；不會自動重試'
  }
  $got = (Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash.ToLowerInvariant()
  if ($got -ne $Sha256) {
    Remove-Item -LiteralPath $exe -Force
    Out-Field 'STEP' 'verify MISMATCH'
    Stop-Install 'sha-mismatch' '檔案跟公布的不一樣，停止安裝。下載的檔案已經刪掉，不會重試、不會換網址。請到 https://github.com/weibin929/applebox-canvas 回報。'
  }
  Out-Field 'STEP' "verify SHA256=$got OK"
  # 只看、不改：有沒有「從網路下載」的標記（給測試記錄用）
  $motw = $null -ne (Get-Item -LiteralPath $exe -Stream * -ErrorAction SilentlyContinue | Where-Object { $_.Stream -eq 'Zone.Identifier' })
  Out-Field 'MOTW' $(if ($motw) { 'yes' } else { 'no' })
  if ($Dry) { Out-Field 'RESULT' 'dry-ok'; Out-Field 'MESSAGE' '乾跑：核對過了，不執行、不打開'; return }
  if ($CheckOnly) { Out-Field 'RESULT' 'check-ok'; Out-Field 'MESSAGE' '只核對：下載和 sha256 都對，沒有執行安裝檔'; return }

  # 2) 安裝：執行安裝檔（每使用者安裝、不跳 UAC；裝完它自己會打開畫布）
  Out-Field 'STEP' 'install'
  # 不用 -Wait（資安 P9 觀-1）：Windows PowerShell 5.1 的 -Wait 會等整棵子程序樹，安裝檔裝完會自己開畫布，
  # 會卡到客人關掉畫布才往下。改成只等安裝程序本身；先讀一次 Handle，之後 ExitCode 才讀得到
  $p = Start-Process -FilePath $exe -PassThru
  $null = $p.Handle
  $p.WaitForExit()
  if ($p.ExitCode -ne 0) { Stop-Install 'install-failed' "安裝檔沒有裝完（結束碼 $($p.ExitCode)），停止；暫存檔已刪" }
  Out-Field 'STEP' 'install OK'

  # 3) 金鑰帶進畫布：還沒做（做法清單等資安挑），只留位子
  Out-Field 'STEP' 'key SKIP'
  Out-Field 'MESSAGE_KEY' '打開畫布後，在左下「設定 › Apple Box 連線」打開連線視窗 → 展開「進階：改用金鑰」→ 貼上金鑰 → 按「儲存並測試連線」'
  # （Codex 連線：使用者還在想要不要包，先不做；之後接在這裡）

  # 4) 打開畫布：叫既有 find-canvas（裝好已開就叫到前面，沒開就啟動）
  Out-Field 'STEP' 'open'
  Start-Sleep -Seconds 3
  $res = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Find 2>&1 | Out-String
  foreach ($l in ($res -split "`r?`n")) { if ($l) { [Console]::Out.WriteLine("FIND_$l") } }
  if ($res -match 'STATUS=(installed|running)') {
    # v0.1.3：畫布起來後送固定網址，直達「新畫布第一步」選專案（舊版畫布不認得這個網址，只會叫到前面，不影響安裝結果）
    for ($i = 0; $i -lt 20; $i++) {
      try { $j = Invoke-RestMethod -Uri "http://127.0.0.1:$Port/api/status" -TimeoutSec 2 -UseBasicParsing; if ($null -ne $j.features) { break } } catch { }
      Start-Sleep -Seconds 1
    }
    try { Start-Process -FilePath 'applebox-canvas://new-canvas'; Out-Field 'STEP' 'open NEW_CANVAS=sent' } catch { Out-Field 'STEP' 'open NEW_CANVAS=skip' }
    Out-Field 'RESULT' 'installed'
    Out-Field 'MESSAGE' "裝好了（$Version），畫布正在打開"
  } else {
    Stop-Install 'installed-not-found' "裝完了，但找不到剛裝的畫布；請從開始功能表打開「$Product」"
  }
} catch [System.OperationCanceledException] {
  $exitCode = [int]$_.Exception.Message
} catch {
  Out-Field 'RESULT' 'error'
  Out-Field 'MESSAGE' "安裝中斷：$($_.Exception.Message)"
  $exitCode = 1
} finally {
  if ($work -and (Test-Path -LiteralPath $work)) { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
}
exit $exitCode
