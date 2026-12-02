Apple Box 畫布：附帶的 FFmpeg 說明 / About the bundled FFmpeg
================================================================

這個資料夾的 ffmpeg.exe 是 FFmpeg 的 Windows 執行檔，Apple Box 畫布用它做圖片、影片縮圖與預覽。
Apple Box 畫布以獨立程式的方式呼叫它（另開程序執行），沒有修改 FFmpeg 本身。

This folder contains an unmodified Windows build of FFmpeg. Apple Box Canvas runs it as a
separate program (child process) to make image/video thumbnails and previews.

版本 / Version    : FFmpeg 6.1.1（6.1.1-essentials_build-www.gyan.dev）
建置 / Build      : gyan.dev essentials build（https://www.gyan.dev/ffmpeg/builds/）
取得 / Obtained   : ffmpeg-static b6.1.1 release
                    https://github.com/eugeneware/ffmpeg-static/releases/tag/b6.1.1
授權 / License    : GNU General Public License v3（GPL，建置參數含 --enable-gpl --enable-version3）
                    全文見同資料夾 LICENSE.txt / Full text: LICENSE.txt in this folder

原始碼 / Source code
  FFmpeg 6.1.1 官方原始碼 / Official FFmpeg 6.1.1 source:
    https://ffmpeg.org/releases/ffmpeg-6.1.1.tar.xz
  建置設定與所含函式庫 / Build configuration and bundled libraries:
    https://www.gyan.dev/ffmpeg/builds/
    （也可執行 ffmpeg.exe -version 看完整建置參數 / run "ffmpeg.exe -version" for the full configuration）

FFmpeg 是 FFmpeg 開發者的商標與作品，跟 Apple Box 沒有隸屬關係。
FFmpeg is a trademark of Fabrice Bellard, originator of the FFmpeg project. Not affiliated with Apple Box.
