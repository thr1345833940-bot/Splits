# Project Status

## Baseline

- Derivative of `YassineBenZriouil/Splits` (originally derived from `eduardoworrel/telas`), MIT licensed.
- Swift 6 strict concurrency (`-swift-version 6`), zero external dependencies, macOS 14+.

## Completed & Verified

1. **Concurrency & Stability (`Sources/Splits.swift`, `Sources/Log.swift`)**
   - Moved `MouseRouter` `CGEvent` tap onto a dedicated `.userInteractive` RunLoop thread with cached display geometry, coalesced cursor rendering, `CFRunLoopPerformBlock`-synchronized startup wakeup (eliminating lost-wakeup races with `stop()`), and timeout cleanup so no orphan event tap can leak.
   - Moved `WindowMover` Accessibility sweeps, full-screen handling, and crash-recovery snapshots onto a background serial queue (`splits.window.mover`), with lock-protected state and short-timeout emergency stop path.
   - Added monotonic generation tokens (`operationGen`, incremented on both `run()` and `stop()`) and `Task` cancellation checks across split/join/replace/remove and `windowSweeper` callbacks, closed `SCStream` teardown races in `Half.startCapture()`, wired `terminationHandler`, added `router?.stop()` in `remove(_:)`, and implemented single-slot frame coalescing.
   - Fixed `@MainActor` isolation across `Half`, `WindowMover`, and `SplitSession`; balanced `NSCursor` push/pop and switched relaunch to argument-safe positional `$1` invocation.
2. **Draft & Apply Flow, Divider Lines & Wallpapers (`Sources/Layout.swift`, `Sources/WallpaperManager.swift`, `Sources/SettingsViews.swift`, `Sources/YBZTheme.swift`)**
   - Converted Monitors pane edits into an explicit draft preview with **Apply** / **Revert** buttons and atomic `Splitter.applyConfiguration(...)`.
   - Implemented live-updating seam divider overlays (`1–12 pt`, `5%–100%` opacity, Light/Dark tone) rendered above video and below the cursor without re-splitting.
   - Implemented **System / Span / Individual** wallpaper modes with RGB color-space fallback (handles grayscale/CMYK/indexed images), EXIF-aware aspect-fill cropping, non-double-scaled HiDPI canvas sizing (`max(pixelSize, pointSize * hiScale)`), content-hash prefix reuse, off-main persistence, and automatic pruning of unused cached originals.
   - Added 120 Hz / 100 Hz / 60 Hz / 30 Hz refresh options and configurable disconnect grace (30 s / 2 min / 5 min / 10 min).
3. **5-Language i18n & Public Docs (`Sources/Localization.swift`, `Sources/Personality.swift`, `README.md`, `docs/`)**
   - Extended localization layer to support **English**, **简体中文**, **繁體中文**, **日本語**, and **Português** with live switching across MenuBarExtra, Settings, and Onboarding windows, plus `CFBundleLocalizations` in `Info.plist`.
   - Added multilingual READMEs (`README.md`, `docs/README.zh-Hans.md`, `docs/README.zh-Hant.md`, `docs/README.ja.md`, `docs/README.pt.md`) and a multilingual static homepage (`docs/index.html`).
4. **Verification**
   - Full Swift 6 strict compile check (`xcrun swiftc -O -swift-version 6`) passes with 0 errors and 0 warnings; `plutil -lint` passed.
   - Off-app unit checks passed for 5-language resolution, AW3423DWF (3440×1440) layout geometry, legacy JSON decoding, `requiresResplit`, 4-quadrant RGB span crops (horizontal & vertical), **grayscale non-RGB PNG rendering**, **HiDPI 4K Retina vs 1x canvas sizing**, and **unused `originals/` pruning**.
   - Verified on Apple Silicon (macOS 27.2.1 + Alienware AW3423DWF 3440×1440 @ 165 Hz): stable local code signing preserves Accessibility & Screen Recording permissions across rebuilds; 2-part and 3-part splits run smoothly with clean `SIGTERM` teardown.

## Pending Verification

- Manual visual spot-check on physical monitor after rebuilding `/Applications/Splits.app` with the latest review fixes, Traditional Chinese/Japanese UI, and grayscale/wide wallpapers.

## Next Command

```sh
./build.sh
```
