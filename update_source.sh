#!/bin/bash
# update_source.sh — 加密最新源码并推送到公开构建仓库
# 用法: ./update_source.sh [源仓库路径]   (默认 /home/mm/桌面/WiFiDirectIperf)
# 换电脑: 克隆两个仓库后, 本脚本会自动从主仓库secrets/恢复密钥(无需手动拷贝)
set -e
cd "$(dirname "$0")"
SRC="${1:-/home/mm/桌面/WiFiDirectIperf}"
KEYFILE=ios_src_key.txt

# 密钥自动恢复: 依次找 主仓库secrets/ 的常见位置
if [ ! -f "$KEYFILE" ]; then
    for cand in \
        "$SRC/secrets/ios_src_key.txt" \
        "$HOME/桌面/WiFiDirectIperf/secrets/ios_src_key.txt" \
        "$HOME/Desktop/WiFiDirectIperf/secrets/ios_src_key.txt" \
        "$(dirname "$SRC")/WiFiDirectIperf/secrets/ios_src_key.txt"; do
        if [ -f "$cand" ]; then
            cp "$cand" "$KEYFILE"
            echo "==> 已从 $cand 恢复密钥"
            break
        fi
    done
fi
test -f "$KEYFILE" || { echo "✘ 缺密钥 $KEYFILE — 请先克隆主仓库(gitee wifi-direct-testing-tool), 其secrets/里有"; exit 1; }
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
