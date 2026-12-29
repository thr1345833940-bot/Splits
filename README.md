<div align="center">

<img src="docs/media/icon.png" alt="Splits icon" width="104" height="104" />

# Splits

**One ultrawide monitor, 2–4 independent macOS screens. Software PbP without extra cables.**

<p>
  <strong>English</strong> ·
  <a href="docs/README.zh-Hans.md">简体中文</a> ·
  <a href="docs/README.zh-Hant.md">繁體中文</a> ·
  <a href="docs/README.ja.md">日本語</a> ·
  <a href="docs/README.pt.md">Português</a>
</p>

<p>
  <a href="https://thr1345833940-bot.github.io/Splits/"><strong>Project Homepage</strong></a> ·
  <a href="#features">Features</a> ·
  <a href="#install">Install</a> ·
  <a href="#how-it-works">How it works</a> ·
  <a href="#privacy">Privacy</a> ·
  <a href="#credits">Credits</a>
</p>

<p>
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6_Strict-111111?style=flat-square" />
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-111111?style=flat-square" />
  <img alt="Languages" src="https://img.shields.io/badge/i18n-EN_%C2%B7_%E7%AE%80%E4%B8%AD_%C2%B7_%E7%B9%81%E4%B8%AD_%C2%B7_%E6%97%A5%E6%9C%AC%E8%AA%9E_%C2%B7_PT-111111?style=flat-square" />
  <img alt="MIT License" src="https://img.shields.io/badge/license-MIT-1d1d1f?style=flat-square" />
</p>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/media/hero-dark.png" />
  <source media="(prefers-color-scheme: light)" srcset="docs/media/hero-light.png" />
  <img src="docs/media/hero-dark.png" alt="Splits settings window" width="72%" />
</picture>

</div>

---

Splits is a lightweight macOS menu bar app that turns an external monitor into **2 to 4 real, independent screens**. Each part gets its own menu bar, full-screen Space, and Mission Control—ideal for ultrawide monitors (such as 34" 3440×1440 displays) when you want Picture-by-Picture over a single cable with high refresh rates and flexible ratios.

This repository builds upon [`YassineBenZriouil/Splits`](https://github.com/YassineBenZriouil/Splits) (originally derived from [`eduardoworrel/telas`](https://github.com/eduardoworrel/telas)) with major stability, concurrency, UX, visual, and localization upgrades.

## Features

### Splitting & Layout
- **2 to 4 independent screens**, side by side or stacked (Auto picks side by side for landscape and stacked for portrait).
- **Draft & Apply workflow**: drag dividers (snapping to ½, ⅓, ¼), adjust screen count, quality, divider style, or wallpaper without triggering repeated re-splits—everything takes effect in one pass when you click **Apply** (or revert with **Revert**).
- **High refresh rate options**: match native monitor refresh rate (tested up to **165 Hz** on AW3423DWF), or cap to **120 Hz / 100 Hz / 60 Hz / 30 Hz**.
- **Sharp text (HiDPI)**: optional 2x rendering for crisper typography.

### Split Divider Line
- Draw a crisp **seam divider** between adjacent split parts (rendered above video and below the pointer).
- Customize **width (1–12 px)**, **opacity (5%–100%)**, and **tone (Light / Dark)** with live preview in Settings.
- Updates **instantly without re-splitting** or moving windows.

### Wallpapers
- **System**: leave macOS desktop wallpapers untouched.
- **Span**: pick one image and Splits automatically aspect-fills and crops seamless per-screen tiles matching your exact split ratios (2–4 parts, horizontal or vertical, HiDPI-aware, EXIF-oriented).
- **Individual**: assign a separate wallpaper to each split screen.
- Selected images are cached locally in Application Support and apply live without re-splitting.

### Stability & Performance
- **Dedicated pointer thread**: `CGEvent` tap runs on its own `.userInteractive` RunLoop thread with cached display geometry, so main-thread work or hung apps never freeze your cursor.
- **Background Accessibility queue**: window sweeps, full-screen handling, and crash-recovery snapshots run off the main thread.
- **Single-slot frame coalescing**: prevents frame queue backlog at high refresh rates while keeping flicker-free main-thread presentation.
- **Cancellable operations**: monotonic generation tokens ensure `⌃⌥⌘J` emergency join immediately cancels in-flight split/capture operations with no leaked streams.
- **Configurable disconnect grace**: set 30 s / 2 min / 5 min / 10 min grace periods for monitor standby or OLED pixel refresh cycles.
- **Swift 6 strict concurrency**: compiled with `-swift-version 6` with zero errors and zero warnings.

### Multilingual UI
Follows your macOS system language automatically, or switch live in **Settings → Behaviour**:
- **English** · **简体中文** · **繁體中文** · **日本語** · **Português**

## Install

### Prerequisites
- macOS 14 Sonoma or later (Apple Silicon tested on macOS 27.2.1 with Alienware AW3423DWF 3440×1440 @ 165 Hz)
- Xcode (recommended; full SwiftUI macro toolchain for `-swift-version 6`)

### Build & Install

```sh
git clone https://github.com/thr1345833940-bot/Splits.git
cd Splits
./build.sh --install
```

- `./build.sh` builds `build/Splits.app` without installing.
- `./build.sh --install` builds, stops any running instance cleanly, copies `Splits.app` to `/Applications` (or `$DEST_DIR`), and opens it.

### Permissions
On first launch, grant two macOS permissions and click **Reopen Splits**:
1. **Accessibility** — routes the pointer between parts and moves windows on split/join.
2. **Screen Recording** — streams Splits' own virtual displays onto your physical monitor (enable in the top *Screen & System Audio Recording* list).

### Keep Permissions Across Rebuilds (Recommended)
Create a local self-signed code-signing identity named **`Splits Local Signing`** in your login keychain (private key stays strictly on your Mac, never committed). `build.sh` detects and reuses it automatically so macOS preserves permissions across rebuilds:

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

## How It Works

1. **Virtual displays (`CGVirtualDisplay`)**: creates one virtual display per split part using Apple's private CoreGraphics virtual display API.
2. **Live video (`ScreenCaptureKit`)**: streams each virtual display into a borderless overlay window covering its region of the physical monitor, with optional seam divider layers.
3. **Pointer routing (`CGEvent` tap)**: keeps native pointer speed inside each part on a dedicated thread and warps seamlessly across boundaries.
4. **Window management (`Accessibility`)**: moves windows between the physical monitor and parts while preserving positions, filled windows, and full-screen apps.

**Emergency exit**: press **`⌃⌥⌘J`** at any time to immediately join all screens.

### Known Limitations
- Uses private `CGVirtualDisplay` APIs, which future macOS updates may alter.
- macOS displays its screen-recording indicator while split (capturing only Splits' own virtual screens, no audio, no network).
- Only windows on the current Space can be moved via Accessibility.
- Built-in laptop displays are never split.

## Privacy

Splits contains **zero networking code** and sends nothing off your Mac. Logs are stored locally in `~/Library/Logs/Splits/splits.log` and never include window titles or screen imagery.

## Credits & License

Licensed under the [MIT License](LICENSE).

- Original core concept & prototype: [Eduardo Worrel (`eduardoworrel/telas`)](https://github.com/eduardoworrel/telas)
- Upstream Splits UI, layouts & logging foundation: [Yassine Ben Zriouil (`YassineBenZriouil/Splits`)](https://github.com/YassineBenZriouil/Splits)
