# wifi-tool-ios-build — iOS 构建流水线 (源码加密)

公开仓库借用 GitHub 免费 macOS runner 构建 iOS App；源码以 AES-256 密文存储，不暴露。

## 流程
1. `./update_source.sh` — 从私有仓库 `~/桌面/WiFiDirectIperf/ios` 打包+加密+推送本仓库
2. GitHub → Actions → `ios-build` → Run workflow
3. 下载 artifact `WiFiDirectIperf-unsigned-ipa`
4. Windows Sideloadly 签名安装（Apple ID）

## 密钥
- `ios_src_key.txt`（本地, 已gitignore）= GitHub Secrets 里的 `IOS_SRC_KEY`
- 密钥丢失 = 密文永久解不开（重新生成+重推密文+重设secret即可）

## 安全边界
- 公开可见: 加密包/工作流/脚本
- 不公开: 源码(密文), 解密密钥(Secrets), 私有主仓库(Android代码/文档/会话记录)
