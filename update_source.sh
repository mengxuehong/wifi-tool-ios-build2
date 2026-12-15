#!/bin/bash
# update_source.sh — 加密最新源码并推送到公开构建仓库
# 用法: ./update_source.sh [源仓库路径]   (默认 /home/mm/桌面/WiFiDirectIperf)
set -e
cd "$(dirname "$0")"
SRC="${1:-/home/mm/桌面/WiFiDirectIperf}"
KEYFILE=ios_src_key.txt

test -f "$KEYFILE" || { echo "✘ 缺密钥文件 $KEYFILE"; exit 1; }
test -d "$SRC/ios" || { echo "✘ 源仓库无 ios 目录: $SRC"; exit 1; }

echo "==> 打包 ios/ (排除 build 产物)..."
tar -czf /tmp/ios_src.tar.gz \
    --exclude 'ios/build' \
    --exclude 'ios/DerivedData' \
    --exclude 'ios/Payload' \
    --exclude 'ios/*.ipa' \
    -C "$SRC" ios

echo "==> AES-256-CBC + PBKDF2 加密..."
openssl enc -aes-256-cbc -pbkdf2 -salt \
    -in /tmp/ios_src.tar.gz -out ios_src.tar.gz.enc -pass file:"$KEYFILE"
rm -f /tmp/ios_src.tar.gz

SIZE=$(du -h ios_src.tar.gz.enc | cut -f1)
echo "==> 密文: ios_src.tar.gz.enc ($SIZE)"
git add ios_src.tar.gz.enc
git commit -m "源码更新: $(date +%m-%d_%H:%M)" || echo "(无变化)"
git push origin master
echo "==> 完成。到 GitHub Actions 手动 Run 'ios-build' 出IPA"
