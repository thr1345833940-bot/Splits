<div align="center">

<img src="media/icon.png" alt="Splits 图标" width="104" height="104" />

# Splits

**一台带鱼屏，拆成 2–4 块独立 macOS 屏幕。单线实现高刷软件 PbP。**

<p>
  <a href="../README.md">English</a> ·
  <strong>简体中文</strong> ·
  <a href="README.zh-Hant.md">繁體中文</a> ·
  <a href="README.ja.md">日本語</a> ·
  <a href="README.pt.md">Português</a>
</p>

<p>
  <a href="https://thr1345833940-bot.github.io/Splits/?lang=zh-Hans"><strong>项目主页</strong></a> ·
  <a href="#核心功能">核心功能</a> ·
  <a href="#安装与构建">安装与构建</a> ·
  <a href="#工作原理">工作原理</a> ·
  <a href="#隐私说明">隐私说明</a> ·
  <a href="#致谢与许可">致谢与许可</a>
</p>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="media/hero-dark.png" />
  <source media="(prefers-color-scheme: light)" srcset="media/hero-light.png" />
  <img src="media/hero-dark.png" alt="Splits 设置界面" width="72%" />
</picture>

</div>

---

Splits 是一款轻量级 macOS 菜单栏工具，可将外接显示器（尤其是 34 寸 3440×1440 等超宽带鱼屏）拆分为 **2 至 4 块真正的独立屏幕**。每块分屏都拥有独立的菜单栏、独立全屏空间（Space）和独立 Mission Control，无需双线硬件 PbP 即可单线体验自由比例与高刷新率。

本项目基于 [`YassineBenZriouil/Splits`](https://github.com/YassineBenZriouil/Splits)（上游源自 [`eduardoworrel/telas`](https://github.com/eduardoworrel/telas)）演进，重点增强了并发稳定性、高刷与 OLED 体验、交互确认流、分屏分割线、多屏壁纸与五国语言支持。

## 核心功能

### 灵活分屏与“草稿 → 确认应用”
- **2–4 块独立屏幕**：支持左右并排或上下堆叠，自动模式会根据横/竖屏方向智能选择。
- **拖拽预览 + 确认再生效**：拖动分割线（靠近 ½、⅓、¼ 自动吸附）、调整分屏数、画质、分割线或壁纸时不会立刻反复重排屏幕；调整完毕后点击 **确认应用** 一次性生效（随时可 **撤销**）。
- **多档刷新率**：支持跟随显示器原生刷新率（已在 Alienware AW3423DWF 上实测 **165 Hz**），也可按需设为 **120 Hz / 100 Hz / 60 Hz / 30 Hz**。
- **清晰文本 (HiDPI)**：可选 2 倍分辨率渲染缩放，文字更锐利。

### 分屏分割线
- 在相邻分屏的接缝处绘制极简分割线（位于画面之上、自绘光标之下，跨屏不遮挡鼠标）。
- 支持自定义 **宽度（1–12 px）**、**透明度（5%–100%）** 与 **色调（浅色 / 深色）**，设置页预览实时联动。
- **零重排实时生效**：仅调整分割线或壁纸时无需重建虚拟屏，画面不闪烁、窗口不移动。

### 壁纸设置
- **跟随系统**：不干预 macOS 默认壁纸。
- **横跨分屏**：选择一张图片，自动按物理显示器像素尺寸居中铺满（支持 EXIF 方向校正与 HiDPI），并按当前任意分屏比例无缝裁切分配给各块虚拟屏。
- **单独设置**：为屏幕 1、屏幕 2、… 分别指定不同壁纸。
- 选中图片会自动持久化缓存到 Application Support，原图移动或删除后仍可正常恢复。

### 稳定性与并发架构
- **独立指针路由线程**：`CGEvent` 事件拦截运行在独立高优先级 RunLoop 线程并缓存显示器几何信息，主线程繁忙或第三方 App 卡死也不会导致鼠标冻结。
- **后台无阻塞窗口整理**：Accessibility 巡检、全屏退出/恢复与崩溃恢复快照均移至后台串行队列执行。
- **单槽最新帧合并**：高刷新率下杜绝主线程帧队列积压，同时保持无闪烁渲染。
- **可取消操作代次**：按 **`⌃⌥⌘J`** 紧急合并时立刻取消进行中的分屏/捕获流程，避免遗留捕获流或录屏灯常亮。
- **可调断连宽限时长**：支持 30 秒 / 2 分钟 / 5 分钟 / 10 分钟，适配待机重连或 OLED 像素刷新周期。
- **Swift 6 严格并发**：使用 `-swift-version 6` 零错误、零警告编译通过。

### 多语言界面
默认跟随 macOS 系统语言，也可在 **设置 → 行为 → 界面语言** 中实时切换：
- **简体中文** · **繁體中文** · **日本語** · **English** · **Português**

## 安装与构建

### 环境要求
- macOS 14 Sonoma 及以上（Apple Silicon + AW3423DWF 3440×1440 @ 165 Hz 实测通过）
- Xcode（推荐，提供完整 SwiftUI 宏编译插件以支持 `-swift-version 6`）

### 编译并安装

```sh
git clone https://github.com/thr1345833940-bot/Splits.git
cd Splits
./build.sh --install
```

- `./build.sh`：仅在 `build/Splits.app` 生成安装包，不安装不启动。
- `./build.sh --install`：编译、优雅退出旧实例、覆盖安装到 `/Applications`（可用 `DEST_DIR` 自定义）并启动。

### 权限说明
首次启动会弹出两项系统权限引导，授予后点击 **重新打开 Splits**：
1. **辅助功能**：用于跨分屏路由鼠标指针与搬移窗口。
2. **录屏与系统录音**：用于将虚拟屏画面实时投射到物理显示器（请在上方「录屏与系统录音」列表中开启，不要选下方的「仅系统录音」）。

### 推荐：创建本地固定签名，重建不丢权限
在登录钥匙串创建名为 **`Splits Local Signing`** 的本地自签名证书后，`build.sh` 会自动复用该身份，后续重编译覆盖安装无需重新勾选权限（私钥仅保存在本机，切勿提交到仓库）：

```sh
CERT_DIR="$HOME/.local/splits-signing"
mkdir -p "$CERT_DIR" && chmod 700 "$CERT_DIR"
cat > "$CERT_DIR/splits-sign.cnf" <<'EOF'
[req]
distinguished_name = dn
x509_extensions = ext
prompt = no
[dn]
CN = Splits Local Signing
[ext]
basicConstraints = critical,CA:false
keyUsage = critical,digitalSignature
extendedKeyUsage = critical,codeSigning
EOF
PASS="$(/usr/bin/openssl rand -hex 16)"
/usr/bin/openssl req -x509 -newkey rsa:2048 -nodes -days 3650 \
  -config "$CERT_DIR/splits-sign.cnf" -keyout "$CERT_DIR/splits.key" -out "$CERT_DIR/splits.crt"
/usr/bin/openssl pkcs12 -export -inkey "$CERT_DIR/splits.key" -in "$CERT_DIR/splits.crt" \
  -out "$CERT_DIR/splits.p12" -passout "pass:$PASS"
security import "$CERT_DIR/splits.p12" -k ~/Library/Keychains/login.keychain-db -P "$PASS" -T /usr/bin/codesign
rm -f "$CERT_DIR/splits.p12"
```

## 工作原理

1. **虚拟显示器（`CGVirtualDisplay`）**：通过 macOS 私有 CoreGraphics 接口按目标尺寸创建独立虚拟屏。
2. **实时投屏（`ScreenCaptureKit`）**：将每块虚拟屏的画面实时捕获并绘制到覆盖物理屏对应区域的无边框窗口上，同时按需叠加分割线图层。
3. **指针路由（`CGEvent` Tap）**：在独立线程监听鼠标事件，区域内保持原生移动速度，跨边界时无缝映射到对应虚拟屏。
4. **窗口整理（`Accessibility`）**：拆分/合并时自动保持窗口位置、最大化贴合与全屏状态，并持续记录崩溃恢复快照。

**紧急恢复**：任何时候按下 **`⌃⌥⌘J`** 均可一键合并全部屏幕。

## 隐私说明

Splits **不含任何网络代码**，不会保存或上传任何截屏画面。日志仅存于本机 `~/Library/Logs/Splits/splits.log`，绝不记录窗口标题或屏幕内容。

## 致谢与许可

本项目遵循 [MIT 许可证](../LICENSE)。

- 核心原型与初代实现：[Eduardo Worrel (`eduardoworrel/telas`)](https://github.com/eduardoworrel/telas)
- 上游 Splits 架构、设置界面与日志体系：[Yassine Ben Zriouil (`YassineBenZriouil/Splits`)](https://github.com/YassineBenZriouil/Splits)
