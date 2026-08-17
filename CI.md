# GitHub Actions 构建说明（未签名 IPA）

本仓库的 `.github/workflows/build-ipa.yml` 会在 GitHub 的 macOS runner 上
把项目编译为 **未签名 IPA**，无需任何 Apple 证书或描述文件，也不需要配置
任何 Secrets。

## 工作流做了什么
- **Runner**：`macos-15`（自带 Xcode 16，可正常打开本工程，iOS 16 部署目标没问题）。
- **无签名编译**：`xcodebuild archive` 时传入
  `CODE_SIGN_IDENTITY="-" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO`，
  跳过全部代码签名步骤。
- **手动打包 IPA**：从 `.xcarchive/Products/Applications/` 取出 `.app`，
  放进 `Payload/` 目录后 `zip` 成 `marketgrep-unsigned.ipa`。
- **产物上传**：以 `marketgrep-unsigned` 为名上传 IPA 构建产物，保留 30 天。
- 触发方式：推送 `main` 自动触发，或在 Actions 页面手动 `workflow_dispatch`。
- 加了 `concurrency` 防止 macOS 分钟数被重复构建浪费。

## 如何使用
1. 把本仓库推送到 GitHub（需包含 `.github/` 目录）。
2. 进入仓库 **Actions → Build Unsigned iOS IPA → Run workflow**。
3. 构建完成后，在 **Artifacts** 区域下载 `marketgrep-unsigned.ipa`。

## 重要说明
- **未签名 IPA 无法在普通（非越狱）iPhone/iPad 上直接安装**，Apple 要求
  上架或真机安装必须经过有效代码签名。
- 该产物适用于：
  - 验证工程在 CI 上能正常编译/打包；
  - 越狱设备安装；
  - 下载到本地后用 `codesign` 自行重新签名（例如配合自有证书/企业证书）。
- 若之后需要可安装 IPA，请单独再配置签名工作流（证书/描述文件相关 Secrets）。

## 本地重新签名（可选，需自有证书）
```bash
# 解压
mkdir -p extracted/Payload
unzip marketgrep-unsigned.ipa -d extracted
# 用你的证书重新签名（示例）
codesign --force --sign "iPhone Distribution: Your Name (TEAMID)" \
  extracted/Payload/marketgrep.app
# 重新打包
cd extracted && zip -r marketgrep-signed.ipa Payload
```
