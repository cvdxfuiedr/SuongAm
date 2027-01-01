#!/bin/sh
# Chụp svg trong thư mục tạm $1 thành png cạnh tệp này. Chạy: sh docs/anh-map5/chup.sh D:/tmp-map5-svg
D=$(cd "$(dirname "$0")" && pwd -W)
for f in mat-bang phong-phuong phong-khu phong-canh; do wh=$(head -1 "$1/$f.svg" | sed -E 's/.*width="([0-9]+)" height="([0-9]+)".*/\1,\2/')
"/c/Program Files/Google/Chrome/Application/chrome.exe" --headless --disable-gpu --hide-scrollbars --user-data-dir=D:/tmp-chrome-map5 --window-size=$wh --screenshot="$D/$f.png" "file:///$1/$f.svg" 2>/dev/null; done
