Apple Box 畫布：附帶的 FFmpeg 說明（macOS）/ About the bundled FFmpeg (macOS)
==========================================================================

這個資料夾有兩份 FFmpeg 的 macOS 執行檔，Apple Box 畫布用它做圖片、影片縮圖與預覽：
  darwin-x64/ffmpeg    Intel Mac（x86_64）
  darwin-arm64/ffmpeg  Apple 晶片 Mac（arm64）
App 會依目前這台 Mac 的架構選一份。Apple Box 畫布以獨立程式的方式呼叫它（另開程序執行），沒有修改 FFmpeg 本身。

This folder contains two unmodified macOS builds of FFmpeg (x86_64 and arm64). Apple Box Canvas
picks the one matching this Mac and runs it as a separate program (child process) to make
image/video thumbnails and previews.

版本 / Version    : FFmpeg 9.1（9.1-https://www.martin-riedl.de）
建置 / Build      : martin-riedl.de macOS release builds（https://ffmpeg.martin-riedl.de/）
取得 / Obtained   : https://ffmpeg.martin-riedl.de/download/macos/amd64/1795212433_9.1/ffmpeg.zip
                    https://ffmpeg.martin-riedl.de/download/macos/arm64/1795207104_9.1/ffmpeg.zip
授權 / License    : GNU General Public License v3（GPL，建置參數含 --enable-gpl --enable-version3，
                    不含 --enable-nonfree）
                    全文見同資料夾 LICENSE.txt / Full text: LICENSE.txt in this folder

建置參數摘要 / Build configuration (summary)
  --enable-gpl --enable-version3 --pkg-config-flags=--static
  外部函式庫含 / External libraries include: libx264, libx265, libvpx, libaom, libdav1d, libsvtav1,
  librav1e, libvvenc, libopenh264, libopenjpeg, libwebp, libmp3lame, libopus, libvorbis, libtheora,
  libass, libfreetype, fontconfig, libharfbuzz, libbluray, libsrt, libzimg, libvmaf, openssl 等
  完整參數請執行 / Full configuration: ./ffmpeg -version

原始碼 / Source code
  FFmpeg 9.1 官方原始碼 / Official FFmpeg 9.1 source:
    https://ffmpeg.org/releases/ffmpeg-9.1.tar.xz
    sha256 1a4d394ae63d190a526cd052eb4415c156b5c5e2df37efab41a7de0b8fde2433
  建置腳本與所含函式庫版本 / Build scripts and library versions:
    https://ffmpeg.martin-riedl.de/

FFmpeg 是 FFmpeg 開發者的商標與作品，跟 Apple Box 沒有隸屬關係。
FFmpeg is a trademark of Fabrice Bellard, originator of the FFmpeg project. Not affiliated with Apple Box.
