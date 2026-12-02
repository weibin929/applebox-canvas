#!/bin/sh
# Apple Box 畫布：找畫布、打開它（Mac；Linux 沒有 app，只會回「開著」或給下載網址）。
# 順序：127.0.0.1:5211 開著 → 再開一次 app 把它叫到前面（不用瀏覽器開）；有裝 → 開程式；都沒有 → 印下載網址（平台 /config 有就用，沒有給教學頁）。
# 輸出一行一欄：STATUS=running|installed|missing、APP=／DOWNLOAD=／GUIDE=、ACTION=focus-app|launch-app|none、（DRY=1）。結束碼一律 0。
# 「有裝」：/Applications 或 ~/Applications 的「Apple Box 畫布.app」，而且 Info.plist 的 CFBundleIdentifier 是 cc.applebox.canvas。
# 只讀：不寫檔、不送金鑰。
PRODUCT='Apple Box 畫布'
BUNDLE_ID='cc.applebox.canvas'
DRY="${APPLEBOX_CANVAS_DRY:-0}"
PORT=5211
BASE='https://applebox.cc'
DIRS="/Applications:$HOME/Applications"
# >>> DRY 測試覆寫（只有 APPLEBOX_CANVAS_DRY=1 才讀；正式跑一律用上面的固定值）
if [ "$DRY" = "1" ]; then
  [ -n "$APPLEBOX_CANVAS_PORT" ] && PORT="$APPLEBOX_CANVAS_PORT"
  [ -n "$APPLEBOX_BASE_URL" ] && BASE="${APPLEBOX_BASE_URL%/}"
  [ -n "$APPLEBOX_CANVAS_SEARCH_DIRS" ] && DIRS="$APPLEBOX_CANVAS_SEARCH_DIRS"
fi
# <<< DRY 測試覆寫
GUIDE="$BASE/lightcraft#/canvas-guide"

# 有裝嗎：固定名字的 .app，bundle id 要對
app=""
old_ifs=$IFS
IFS=':'
for d in $DIRS; do
  [ -n "$d" ] || continue
  cand="$d/$PRODUCT.app"
  plist="$cand/Contents/Info.plist"
  if [ -d "$cand" ] && [ -f "$plist" ] && tr -d '\n\r\t ' < "$plist" | grep -q "<key>CFBundleIdentifier</key><string>$BUNDLE_ID</string>"; then
    app="$cand"; break
  fi
done
IFS=$old_ifs

# 1) 畫布開著嗎：/api/status 要回畫布自己的 JSON（有 root 和 features），別的程式佔了 5211 不算
#    使用者定維持 app（12/02）：不用瀏覽器開 5211。open -a 已開的 app 會把它叫到前面
status_json=$(curl -s -m 2 "http://127.0.0.1:$PORT/api/status" 2>/dev/null)
case "$status_json" in
  *'"root"'*'"features"'*|*'"features"'*'"root"'*)
    echo "STATUS=running"
    if [ -n "$app" ]; then
      echo "APP=$app"
      echo "ACTION=focus-app"
      if [ "$DRY" = "1" ]; then echo "DRY=1"; else open -a "$app" >/dev/null 2>&1; fi
    else
      # 找不到安裝的 app（開發、示範或 Linux）：不動，給教學頁
      echo "GUIDE=$GUIDE"
      echo "ACTION=none"
      [ "$DRY" = "1" ] && echo "DRY=1"
    fi
    exit 0
    ;;
esac

# 2) 有裝沒開：開程式
if [ -n "$app" ]; then
  echo "STATUS=installed"
  echo "APP=$app"
  echo "ACTION=launch-app"
  if [ "$DRY" = "1" ]; then echo "DRY=1"; else open -a "$app" >/dev/null 2>&1; fi
  exit 0
fi

# 3) 下載網址：平台 /lightcraft/api/config 的 canvas.download_url_mac。
#    只收 https，主機只准 github.com（路徑 /<owner>/<repo>/releases/…）或跟平台同一台；其他一律給教學頁
base_host=$(printf '%s' "$BASE" | sed -n 's#^[a-zA-Z]*://\([^/:]*\).*#\1#p')
ok_url() {
  u="$1"
  h=$(printf '%s' "$u" | sed -n 's#^https://\([^/:?#]*\)[/:].*#\1#p')
  [ -n "$h" ] || return 1
  if [ "$h" = "github.com" ]; then
    printf '%s' "$u" | grep -Eq '^https://github\.com/[^/]+/[^/]+/releases/' && return 0
    return 1
  fi
  [ "$h" = "$base_host" ]
}
dl=$(curl -s -m 3 "$BASE/lightcraft/api/config" 2>/dev/null | tr -d '\n' | sed -n 's/.*"download_url_mac"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
if [ -z "$dl" ] || ! ok_url "$dl"; then dl="$GUIDE"; fi
echo "STATUS=missing"
echo "DOWNLOAD=$dl"
echo "GUIDE=$GUIDE"
echo "ACTION=none"
[ "$DRY" = "1" ] && echo "DRY=1"
exit 0
