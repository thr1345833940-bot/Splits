# Splits Project Guidelines

## Scope & Structure

- `Sources/*.swift` — flat Swift 6 sources compiled directly by `build.sh` (no Xcode project or SPM manifest; keep source files flat under `Sources/`).
  - `Splits.swift`: app entry, `Half` (virtual display + ScreenCaptureKit + seam divider layers), `Splitter`, `MouseRouter` (dedicated `.userInteractive` RunLoop thread), `WindowGeometry`, `SplitSession`, `WindowMover` (background serial AX queue), `Permissions`, `Onboarding`.
  - `Layout.swift`: `MonitorLayout`, `DividerConfig`, `WallpaperConfig`, `LayoutStore`, `ExternalDisplay`.
  - `WallpaperManager.swift`: EXIF-oriented aspect-fill rendering, span cropping, individual wallpaper caching, and `NSWorkspace.setDesktopImageURL` application.
  - `Localization.swift` & `Personality.swift`: 5-language i18n (`en`, `pt`, `zh-Hans`, `zh-Hant`, `ja`) via `AppLanguage` / `Localization` / `L(...)`, plus `Voice` and `MenuBarIcon`.
  - `SettingsWindow.swift`, `SettingsViews.swift`, `YBZTheme.swift`: YBZ monochrome settings UI with draft-and-apply confirmation, `YBZSlider`, divider controls, and wallpaper pickers.
  - `Log.swift`, `LogView.swift`: thread-safe ring buffer + file log (`~/Library/Logs/Splits/splits.log`) + unified `os.Logger`.
  - `VirtualDisplay.h`: private CoreGraphics virtual display bridging header.
- `build.sh`: compiles with `-swift-version 6` (preferring Xcode toolchain when present), generates `Info.plist`, signs with `"Splits Local Signing"` (or `$SIGN_ID`, falling back to ad-hoc), and optionally installs to `/Applications` with `--install`.
- `docs/`: multilingual READMEs (`README.zh-Hans.md`, `README.zh-Hant.md`, `README.ja.md`, `README.pt.md`), static multilingual landing page (`docs/index.html`), and media assets.

## Commands & Gates

- Build only (does not touch running app): `./build.sh`
- Build and install (stops running app, copies to `/Applications`, opens app): `./build.sh --install`
- Gate: 0 errors and 0 warnings under `-swift-version 6`.

## Safety & Licensing Rules

- Never run `./build.sh --install` or trigger a live split/join without explicit user confirmation (it moves real desktop windows).
- Never commit signing keys, `.p12` files, local private paths, or raw logs containing personal environment details.
- Preserve both upstream MIT copyright lines (`Eduardo Worrel` and `Yassine Ben Zriouil`) in `LICENSE`.
- Every user-facing string must flow through `Voice` and `L(en, pt, zhHans, zhHant, ja)`—never hardcode single-language UI copy.
