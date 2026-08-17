# 在 GitHub Actions 上编译 iOS IPA

本仓库自带 `.github/workflows/build-ipa.yml`，可在 GitHub 的 macOS  runner 上编译并导出 `marketgrep.ipa`。

## 工作流行为
- **配置了签名密钥（见下方 Secrets）** → 执行 `xcodebuild archive` + `xcodebuild -exportArchive`，导出 IPA 并作为构建产物（Artifact）上传，30 天后自动清理。
- **未配置签名密钥** → 仅执行 `xcodebuild build` 编译校验，验证工程可正常构建（不会产出可安装的 IPA）。

> 真机可安装的 IPA **必须**经过 Apple 代码签名。要在 GitHub 上产出可安装包，请按下面步骤配置 Secrets。

## 需要准备的 Secrets（仓库 Settings → Secrets and variables → Actions）
| Secret 名称 | 说明 |
| --- | --- |
| `BUILD_CERTIFICATE_BASE64` | 发布证书导出的 `.p12` 的 Base64（见下方生成命令） |
| `P12_PASSWORD` | 导出 `.p12` 时设置的密码 |
| `PROVISIONING_PROFILE_BASE64` | `.mobileprovision` 描述文件的 Base64 |
| `PROVISIONING_PROFILE_NAME` | 描述文件在 Apple Developer 中的**名称**（用于 `PROVISIONING_PROFILE_SPECIFIER`，可在描述文件内 `<key>Name</key>` 找到） |
| `APPLE_TEAM_ID` | 你的 10 位 Apple Developer Team ID |

### 在 macOS 上生成 Base64
```bash
# 1) 证书：钥匙串访问 → 右键证书 → 导出为 p12
base64 -i Certificates.p12 -o cert.base64.txt   # 复制文件内容到 BUILD_CERTIFICATE_BASE64

# 2) 描述文件：从 Apple Developer / Xcode 下载 .mobileprovision
base64 -i marketgrep.mobileprovision -o pp.base64.txt  # 复制到 PROVISIONING_PROFILE_BASE64
```

## 触发方式
- **手动**：仓库 Actions → “Build iOS IPA” → Run workflow，可下拉选择导出方式（默认 `ad-hoc`）。
- **自动**：推送到 `main` 分支时自动触发。

## 导出方式（export_method）
- `ad-hoc`：生成可在描述文件所含设备上安装的包（测试分发常用）。
- `app-store`：用于上传 App Store / TestFlight（需对应的 App Store 描述文件）。
- `development` / `enterprise`：分别对应开发签名与企业分发。

## 说明
- Runner：`macos-15`（含 Xcode 16，可正常打开本工程）。
- 该 workflow 使用 `-target marketgrep` 直接归档，无需仓库内共享 Scheme。
- 若只想验证工程能否编译而不配置苹果签名，直接推送代码即可：未配置 Secrets 时自动走“Compile only”分支。
- 真机调试/分发需要有效的 Apple Developer 付费账号与对应证书、描述文件。
