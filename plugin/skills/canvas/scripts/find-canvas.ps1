# Apple Box 畫布：找畫布、打開它（Windows）。
# 順序：127.0.0.1:5211 開著 → 再啟動一次 app 把視窗叫到前面（不用瀏覽器開）；有裝 → 開程式；都沒有 → 印下載網址（平台 /config 有就用，沒有給教學頁）。
# 輸出一行一欄：STATUS=running|installed|missing、APP=／DOWNLOAD=／GUIDE=、ACTION=focus-app|launch-app|none、（DRY=1）。結束碼一律 0。
# 只讀：不寫檔、不改登錄、不送金鑰。
#
# 「有裝」照 electron-builder 每使用者安裝的實際長相（app-builder-lib multiUser.nsh／installer.nsh）：
#   資料夾 %LOCALAPPDATA%\Programs\applebox-canvas、執行檔「Apple Box 畫布.exe」、
#   HKCU\Software\<GUID> 的 InstallLocation、HKCU\...\Uninstall\<GUID> 的 DisplayName＝「Apple Box 畫布 <版號>」。
#   GUID＝UUID v5(appId cc.applebox.canvas)。登錄說的位置也一定要在 Programs 底下才算（同一使用者寫得進 HKCU）。
$ErrorActionPreference = 'SilentlyContinue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$Product = 'Apple Box 畫布'
$DirName = 'applebox-canvas'
$Guid = '75cf923a-1634-583e-a0d1-c4df8a7ac3d6'
$Dry = $env:APPLEBOX_CANVAS_DRY -eq '1'
$Port = 5211
$Base = 'https://applebox.cc'
$Roots = @(Join-Path $env:LOCALAPPDATA 'Programs')
$RegRoot = 'HKCU:\Software'
# >>> DRY 測試覆寫（只有 APPLEBOX_CANVAS_DRY=1 才讀；正式跑一律用上面的固定值）
if ($Dry) {
  if ($env:APPLEBOX_CANVAS_PORT) { $Port = [int]$env:APPLEBOX_CANVAS_PORT }
  if ($env:APPLEBOX_BASE_URL) { $Base = $env:APPLEBOX_BASE_URL.TrimEnd('/') }
  if ($env:APPLEBOX_CANVAS_SEARCH_DIRS) { $Roots = @($env:APPLEBOX_CANVAS_SEARCH_DIRS -split ';' | Where-Object { $_ }) }
  if ($env:APPLEBOX_CANVAS_REG_ROOT) { $RegRoot = $env:APPLEBOX_CANVAS_REG_ROOT }
}
# <<< DRY 測試覆寫
$Guide = "$Base/lightcraft#/canvas-guide"

function Out-Field([string]$k, [string]$v) { [Console]::Out.WriteLine("$k=$v") }

# 1) 畫布開著嗎：/api/status 要回畫布自己的 JSON（有 root 和 features），別的程式佔了 5211 不算
function Test-Canvas {
  try {
    $j = Invoke-RestMethod -Uri "http://127.0.0.1:$Port/api/status" -TimeoutSec 2 -UseBasicParsing
    return ($j -isnot [string]) -and ($null -ne $j.root) -and ($null -ne $j.features)
  } catch { return $false }
}

# exe 要在允許的根底下、資料夾名與檔名固定
function Test-Allowed([string]$exe) {
  if (-not $exe -or -not (Test-Path -LiteralPath $exe -PathType Leaf)) { return $false }
  $full = [System.IO.Path]::GetFullPath($exe)
  foreach ($r in $Roots) {
    $want = [System.IO.Path]::GetFullPath((Join-Path (Join-Path $r $DirName) "$Product.exe"))
    if ($full -ieq $want) { return $true }
  }
  return $false
}

# 2) 有裝嗎：先看我們自己 GUID 的登錄鍵（DisplayName 完全相等＋位置在 Programs 底下），再看固定資料夾
function Find-App {
  $un = Get-ItemProperty -LiteralPath "$RegRoot\Microsoft\Windows\CurrentVersion\Uninstall\$Guid" -ErrorAction SilentlyContinue
  $ins = Get-ItemProperty -LiteralPath "$RegRoot\$Guid" -ErrorAction SilentlyContinue
  if ($un -and $ins -and ("$($un.DisplayName)" -match ('^' + [regex]::Escape($Product) + '( \d+\.\d+\.\d+([-.][0-9A-Za-z.]+)?)?$')) -and $ins.InstallLocation) {
    $exe = Join-Path $ins.InstallLocation "$Product.exe"
    if (Test-Allowed $exe) { return [System.IO.Path]::GetFullPath($exe) }
  }
  foreach ($r in $Roots) {
    $exe = Join-Path (Join-Path $r $DirName) "$Product.exe"
    if (Test-Allowed $exe) { return [System.IO.Path]::GetFullPath($exe) }
  }
  return $null
}

# 3) 下載網址：平台 /lightcraft/api/config 的 canvas.download_url_win。
#    只收 https，主機只准 github.com（路徑 /<owner>/<repo>/releases/…）或跟平台同一台；其他一律給教學頁
function Test-DownloadUrl([string]$u) {
  try { $x = [System.Uri]$u } catch { return $false }
  if (-not $x.IsAbsoluteUri -or $x.Scheme -ne 'https') { return $false }
  $baseHost = ([System.Uri]$Base).Host
  if ($x.Host -ieq 'github.com') { return $x.AbsolutePath -match '^/[^/]+/[^/]+/releases/' }
  return $x.Host -ieq $baseHost
}
function Get-Download {
  try {
    $c = Invoke-RestMethod -Uri "$Base/lightcraft/api/config" -TimeoutSec 3 -UseBasicParsing
    $u = "$($c.canvas.download_url_win)"
    if ($u -and (Test-DownloadUrl $u)) { return $u }
  } catch { }
  return $Guide
}

$app = Find-App
if (Test-Canvas) {
  # 使用者定維持 app（12/02）：不用瀏覽器開 5211。再啟動一次 app，單實例鎖會把已開的視窗叫到前面
  Out-Field 'STATUS' 'running'
  if ($app) {
    Out-Field 'APP' $app
    Out-Field 'ACTION' 'focus-app'
    if ($Dry) { Out-Field 'DRY' '1' } else { Start-Process -FilePath $app }
  } else {
    # 找不到安裝的 app（開發或示範時才會這樣）：不動，給教學頁
    Out-Field 'GUIDE' $Guide
    Out-Field 'ACTION' 'none'
    if ($Dry) { Out-Field 'DRY' '1' }
  }
  exit 0
}
if ($app) {
  Out-Field 'STATUS' 'installed'
  Out-Field 'APP' $app
  Out-Field 'ACTION' 'launch-app'
  if ($Dry) { Out-Field 'DRY' '1' } else { Start-Process -FilePath $app }
  exit 0
}
Out-Field 'STATUS' 'missing'
Out-Field 'DOWNLOAD' (Get-Download)
Out-Field 'GUIDE' $Guide
Out-Field 'ACTION' 'none'
if ($Dry) { Out-Field 'DRY' '1' }
exit 0
