import AppKit
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Crops, caches and applies desktop wallpapers onto Splits' virtual displays.
/// Supports a single spanning wallpaper cropped seamlessly across all parts, or individual images per part.
enum WallpaperManager {
    private static let workQueue = DispatchQueue(label: "splits.wallpaper.work", qos: .userInitiated)

    static var baseDirectory: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/Splits/Wallpapers", isDirectory: true)
    }

    static func sanitizeKey(_ key: String) -> String {
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_"))
        let cleaned = key.unicodeScalars.map { allowed.contains($0) ? Character($0) : "_" }
        return cleaned.isEmpty ? "display" : String(cleaned)
    }

    /// Returns a clean user-facing filename (stripping the internal `<16-hex>-` cache prefix if present).
    static func displayName(for path: String) -> String {
        let raw = URL(fileURLWithPath: path).lastPathComponent
        if let prefixEnd = hexPrefixEnd(in: raw) {
            return String(raw[prefixEnd...])
        }
        return raw
    }

    private static func hexPrefixEnd(in fileName: String) -> String.Index? {
        guard fileName.count > 17 else { return nil }
        let dashIdx = fileName.index(fileName.startIndex, offsetBy: 16)
        guard fileName[dashIdx] == "-", fileName[..<dashIdx].allSatisfy(\.isHexDigit) else { return nil }
        return fileName.index(after: dashIdx)
    }

    /// Reuses the 16-hex content hash embedded in persisted filenames; falls back to hashing file data.
    private static func contentHash(for url: URL) -> String {
        let name = url.lastPathComponent
        if hexPrefixEnd(in: name) != nil {
            return String(name.prefix(16))
        }
        if let data = try? Data(contentsOf: url) {
            return fnv64(data)
        }
        return fnv64(Data(url.path.utf8))
    }

    /// Off-main async wrapper that copies newly picked images into Application Support and removes
    /// unreferenced files from `originals/` (and stale tiles when switched back to `.system`).
    static func persistAndPruneAsync(_ config: WallpaperConfig, displayKey: String, baseDir: URL? = nil) async -> WallpaperConfig {
        await withCheckedContinuation { cont in
            workQueue.async {
                cont.resume(returning: persistSelections(config, displayKey: displayKey, baseDir: baseDir))
            }
        }
    }

    /// Copies user-selected images into Application Support so wallpapers keep working even if the
    /// original files are moved or deleted, and prunes unused cached originals for this display.
    static func persistSelections(_ config: WallpaperConfig, displayKey: String, baseDir: URL? = nil) -> WallpaperConfig {
        var copy = config
        let root = (baseDir ?? baseDirectory).appendingPathComponent(sanitizeKey(displayKey), isDirectory: true)
        if let p = copy.spanPath {
            copy.spanPath = persistFile(at: p, under: root) ?? p
        }
        copy.partPaths = copy.partPaths.map { path in
            guard let path else { return nil }
            return persistFile(at: path, under: root) ?? path
        }
        pruneUnusedOriginals(keeping: copy, under: root)
        if copy.mode == .system {
            pruneDirectory(root.appendingPathComponent("tiles", isDirectory: true))
            pruneDirectory(root.appendingPathComponent("individual", isDirectory: true))
        }
        return copy
    }

    private static func persistFile(at path: String, under displayDir: URL) -> String? {
        let originalsDir = displayDir.appendingPathComponent("originals", isDirectory: true)
        let srcURL = URL(fileURLWithPath: path)
        if srcURL.standardizedFileURL.path.hasPrefix(originalsDir.standardizedFileURL.path + "/") {
            return path
        }
        guard let data = try? Data(contentsOf: srcURL), !data.isEmpty else { return nil }
        let fm = FileManager.default
        try? fm.createDirectory(at: originalsDir, withIntermediateDirectories: true)
        let origName = srcURL.lastPathComponent.replacingOccurrences(of: "/", with: "_")
        let safeName = origName.isEmpty ? "wallpaper.img" : origName
        let hash = fnv64(data)
        let dest = originalsDir.appendingPathComponent("\(hash)-\(safeName)")
        if !fm.fileExists(atPath: dest.path) {
            try? data.write(to: dest, options: .atomic)
        }
        return dest.path
    }

    private static func pruneUnusedOriginals(keeping config: WallpaperConfig, under displayDir: URL) {
        let originalsDir = displayDir.appendingPathComponent("originals", isDirectory: true)
        let fm = FileManager.default
        guard let files = try? fm.contentsOfDirectory(at: originalsDir, includingPropertiesForKeys: nil) else { return }
        var referenced = Set<String>()
        if let p = config.spanPath { referenced.insert(URL(fileURLWithPath: p).standardizedFileURL.path) }
        for p in config.partPaths.compactMap({ $0 }) {
            referenced.insert(URL(fileURLWithPath: p).standardizedFileURL.path)
        }
        for file in files where !referenced.contains(file.standardizedFileURL.path) {
            try? fm.removeItem(at: file)
        }
    }

    private static func pruneDirectory(_ dir: URL) {
        let fm = FileManager.default
        guard let files = try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil) else { return }
        for file in files { try? fm.removeItem(at: file) }
    }

    /// Computes the full-monitor span canvas size in pixels: matches the larger of the physical
    /// pixel dimensions and the virtual HiDPI backing store (`pointSize * 2` when HiDPI is on),
    /// capped at 7680 px on the long edge. Prevents double-multiplying already-2x Retina displays.
    static func spanCanvasSize(pointSize: CGSize, pixelSize: CGSize, hiDPI: Bool) -> CGSize {
        let hiScale: CGFloat = hiDPI ? 2 : 1
        let baseW = pointSize.width > 0 ? pointSize.width * hiScale : pixelSize.width
        let baseH = pointSize.height > 0 ? pointSize.height * hiScale : pixelSize.height
        var targetW = max(pixelSize.width, baseW)
        var targetH = max(pixelSize.height, baseH)
        let maxEdge: CGFloat = 7680
        if max(targetW, targetH) > maxEdge {
            let down = maxEdge / max(targetW, targetH)
            targetW = (targetW * down).rounded()
            targetH = (targetH * down).rounded()
        }
        return CGSize(width: max(2, targetW.rounded()), height: max(2, targetH.rounded()))
    }

    /// Renders a single source image to fill the monitor canvas (respecting EXIF orientation and
    /// aspect-fill cropping), then slices it into per-part PNG tiles with content-hashed filenames
    /// so macOS `NSWorkspace.setDesktopImageURL` always reloads updated crops.
    static func generateSpanTiles(sourceURL: URL, displayKey: String,
                                  monitorPointSize: CGSize, monitorPixelSize: CGSize,
                                  hiDPI: Bool, parts: [(index: Int, fraction: CGRect)],
                                  baseDir: URL? = nil) -> [Int: URL] {
        guard !parts.isEmpty,
              max(monitorPointSize.width, monitorPixelSize.width) > 0,
              max(monitorPointSize.height, monitorPixelSize.height) > 0 else { return [:] }
        guard let oriented = decodeOrientedImage(at: sourceURL) else { return [:] }

        let canvas = spanCanvasSize(pointSize: monitorPointSize, pixelSize: monitorPixelSize, hiDPI: hiDPI)
        let canvasW = Int(canvas.width)
        let canvasH = Int(canvas.height)

        guard let fullImage = renderAspectFill(oriented, width: canvasW, height: canvasH) else { return [:] }

        let tilesDir = (baseDir ?? baseDirectory)
            .appendingPathComponent(sanitizeKey(displayKey), isDirectory: true)
            .appendingPathComponent("tiles", isDirectory: true)
        let fm = FileManager.default
        try? fm.createDirectory(at: tilesDir, withIntermediateDirectories: true)

        let sourceHash = contentHash(for: sourceURL)
        let fracDesc = parts.map { "\($0.index):\(Int(($0.fraction.minX * 10000).rounded())),\(Int(($0.fraction.minY * 10000).rounded())),\(Int(($0.fraction.width * 10000).rounded())),\(Int(($0.fraction.height * 10000).rounded()))" }.joined(separator: ";")
        let batchHash = fnv64(Data("\(sourceHash)-\(canvasW)x\(canvasH)-\(fracDesc)".utf8))

        var out: [Int: URL] = [:]
        var keepNames = Set<String>()
        for part in parts {
            let x = Int((part.fraction.minX * CGFloat(canvasW)).rounded())
            let y = Int((part.fraction.minY * CGFloat(canvasH)).rounded())
            let maxW = max(1, canvasW - x)
            let maxH = max(1, canvasH - y)
            let w = min(maxW, max(1, Int((part.fraction.width * CGFloat(canvasW)).rounded())))
            let h = min(maxH, max(1, Int((part.fraction.height * CGFloat(canvasH)).rounded())))
            let cropRect = CGRect(x: x, y: y, width: w, height: h)
            guard let tile = fullImage.cropping(to: cropRect) else { continue }
            let fileName = "\(batchHash)-part-\(part.index).png"
            let url = tilesDir.appendingPathComponent(fileName)
            keepNames.insert(fileName)
            if !fm.fileExists(atPath: url.path) {
                guard writePNG(tile, to: url) else { continue }
            }
            out[part.index] = url
        }

        // Remove stale tile files from earlier layouts/wallpapers.
        if let existing = try? fm.contentsOfDirectory(at: tilesDir, includingPropertiesForKeys: nil) {
            for file in existing where !keepNames.contains(file.lastPathComponent) {
                try? fm.removeItem(at: file)
            }
        }
        return out
    }

    /// Prepares content-hashed per-part file URLs so macOS refreshes when a part's image changes.
    static func prepareIndividualTiles(partPaths: [String?], displayKey: String, baseDir: URL? = nil) -> [Int: URL] {
        let dir = (baseDir ?? baseDirectory)
            .appendingPathComponent(sanitizeKey(displayKey), isDirectory: true)
            .appendingPathComponent("individual", isDirectory: true)
        let fm = FileManager.default
        try? fm.createDirectory(at: dir, withIntermediateDirectories: true)

        var out: [Int: URL] = [:]
        var keepNames = Set<String>()
        for (i, path) in partPaths.enumerated() {
            guard let path, !path.isEmpty else { continue }
            let src = URL(fileURLWithPath: path)
            guard fm.fileExists(atPath: src.path) else { continue }
            let ext = src.pathExtension.isEmpty ? "img" : src.pathExtension.lowercased()
            let hash = contentHash(for: src)
            let fileName = "\(hash)-part-\(i).\(ext)"
            let dest = dir.appendingPathComponent(fileName)
            keepNames.insert(fileName)
            if !fm.fileExists(atPath: dest.path) {
                guard let data = try? Data(contentsOf: src), !data.isEmpty else { continue }
                try? data.write(to: dest, options: .atomic)
            }
            out[i] = dest
        }

        if let existing = try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil) {
            for file in existing where !keepNames.contains(file.lastPathComponent) {
                try? fm.removeItem(at: file)
            }
        }
        return out
    }

    /// Applies the monitor's configured wallpaper onto its active virtual screens (off-main image
    /// preparation, then MainActor `NSWorkspace.setDesktopImageURL`).
    @MainActor
    static func apply(layout: MonitorLayout, displayKey: String,
                      monitorPointSize: CGSize, monitorPixelSize: CGSize,
                      parts: [(virtualID: CGDirectDisplayID, fraction: CGRect)]) async {
        let cfg = layout.wallpaper
        guard cfg.mode != .system, !parts.isEmpty else { return }
        let hasConfiguredSource: Bool = switch cfg.mode {
        case .system: false
        case .span: cfg.spanPath != nil
        case .individual: cfg.partPaths.contains { $0 != nil }
        }
        guard hasConfiguredSource else {
            SplitsLog.debug(.layout, "Wallpaper skipped for \(displayKey): no image configured for \(cfg.mode.rawValue) mode")
            return
        }

        let t0 = Date()
        let indexedParts = parts.enumerated().map { (index: $0.offset, fraction: $0.element.fraction) }

        let tileURLs: [Int: URL] = await withCheckedContinuation { cont in
            workQueue.async {
                let urls: [Int: URL]
                switch cfg.mode {
                case .system:
                    urls = [:]
                case .span:
                    if let path = cfg.spanPath {
                        urls = generateSpanTiles(sourceURL: URL(fileURLWithPath: path),
                                                 displayKey: displayKey,
                                                 monitorPointSize: monitorPointSize,
                                                 monitorPixelSize: monitorPixelSize,
                                                 hiDPI: layout.hiDPI,
                                                 parts: indexedParts)
                    } else {
                        urls = [:]
                    }
                case .individual:
                    urls = prepareIndividualTiles(partPaths: cfg.partPaths, displayKey: displayKey)
                }
                cont.resume(returning: urls)
            }
        }

        guard !tileURLs.isEmpty else {
            SplitsLog.warning(.layout, "Wallpaper preparation failed for \(displayKey)",
                              "mode \(cfg.mode.rawValue): source image could not be decoded or rendered")
            return
        }

        // Wait briefly for macOS to publish NSScreen entries for freshly created virtual displays.
        var screensByID: [CGDirectDisplayID: NSScreen] = [:]
        for _ in 0..<10 {
            if Task.isCancelled { return }
            screensByID = Dictionary(uniqueKeysWithValues: NSScreen.screens.compactMap { screen in
                guard let id = (screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value else { return nil }
                return (id, screen)
            })
            if parts.allSatisfy({ screensByID[$0.virtualID] != nil }) { break }
            try? await Task.sleep(for: .milliseconds(200))
        }
        if Task.isCancelled { return }

        let opts: [NSWorkspace.DesktopImageOptionKey: Any] = [
            .imageScaling: NSImageScaling.scaleProportionallyUpOrDown.rawValue,
            .allowClipping: true
        ]
        var applied = 0
        var failed = 0
        for (index, part) in parts.enumerated() {
            guard let url = tileURLs[index] else { continue }
            guard let screen = screensByID[part.virtualID] else {
                failed += 1
                SplitsLog.warning(.layout, "Wallpaper: virtual screen #\(part.virtualID) not found in NSScreen list")
                continue
            }
            do {
                try NSWorkspace.shared.setDesktopImageURL(url, for: screen, options: opts)
                applied += 1
            } catch {
                failed += 1
                SplitsLog.warning(.layout, "Wallpaper: could not set desktop image for part \(index + 1)", error.localizedDescription)
            }
        }
        SplitsLog.info(.layout, "Wallpaper applied (\(cfg.mode.rawValue)): \(applied) of \(tileURLs.count) parts",
                       "\(failed) failed, \(SplitsLog.ms(since: t0)) ms")
    }

    // MARK: Image decoding & rendering (thread-safe CoreGraphics / ImageIO)

    /// Returns an RGB color space valid for RGBA bitmap contexts (gray/CMYK/indexed fall back to sRGB).
    private static func rgbColorSpace(from image: CGImage) -> CGColorSpace {
        if let cs = image.colorSpace, cs.model == .rgb { return cs }
        return CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
    }

    /// Decodes an image file and normalizes its EXIF orientation into upright pixels.
    static func decodeOrientedImage(at url: URL) -> CGImage? {
        guard let src = CGImageSourceCreateWithURL(url as CFURL, nil),
              let raw = CGImageSourceCreateImageAtIndex(src, 0, nil) else { return nil }
        let props = CGImageSourceCopyPropertiesAtIndex(src, 0, nil) as? [CFString: Any]
        let rawOrientation = props?[kCGImagePropertyOrientation] as? UInt32 ?? 1
        let orientation = CGImagePropertyOrientation(rawValue: rawOrientation) ?? .up
        guard orientation != .up else { return raw }

        let w = CGFloat(raw.width), h = CGFloat(raw.height)
        let swapped = orientation == .left || orientation == .leftMirrored
            || orientation == .right || orientation == .rightMirrored
        let outW = Int(swapped ? h : w)
        let outH = Int(swapped ? w : h)
        let cs = rgbColorSpace(from: raw)
        guard let ctx = CGContext(data: nil, width: outW, height: outH, bitsPerComponent: 8, bytesPerRow: 0,
                                  space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return raw }

        var t = CGAffineTransform.identity
        switch orientation {
        case .up: break
        case .upMirrored:
            t = t.translatedBy(x: w, y: 0).scaledBy(x: -1, y: 1)
        case .down:
            t = t.translatedBy(x: w, y: h).rotated(by: .pi)
        case .downMirrored:
            t = t.translatedBy(x: 0, y: h).scaledBy(x: 1, y: -1)
        case .left:
            t = t.translatedBy(x: h, y: 0).rotated(by: .pi / 2)
        case .leftMirrored:
            t = t.translatedBy(x: h, y: w).rotated(by: .pi / 2).scaledBy(x: -1, y: 1)
        case .right:
            t = t.translatedBy(x: 0, y: w).rotated(by: -.pi / 2)
        case .rightMirrored:
            t = t.translatedBy(x: 0, y: 0).rotated(by: -.pi / 2).scaledBy(x: -1, y: 1)
        }
        ctx.concatenate(t)
        ctx.interpolationQuality = .high
        ctx.draw(raw, in: CGRect(x: 0, y: 0, width: w, height: h))
        return ctx.makeImage() ?? raw
    }

    /// Scales and center-crops `image` to cover `width × height` completely (aspect-fill).
    static func renderAspectFill(_ image: CGImage, width: Int, height: Int) -> CGImage? {
        let iw = CGFloat(image.width), ih = CGFloat(image.height)
        guard iw > 0, ih > 0, width > 0, height > 0 else { return nil }
        let tw = CGFloat(width), th = CGFloat(height)
        let scale = max(tw / iw, th / ih)
        let drawW = iw * scale
        let drawH = ih * scale
        let drawX = (tw - drawW) / 2
        let drawY = (th - drawH) / 2

        let cs = rgbColorSpace(from: image)
        guard let ctx = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                  space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        ctx.interpolationQuality = .high
        ctx.draw(image, in: CGRect(x: drawX, y: drawY, width: drawW, height: drawH))
        return ctx.makeImage()
    }

    private static func writePNG(_ image: CGImage, to url: URL) -> Bool {
        guard let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
            return false
        }
        CGImageDestinationAddImage(dest, image, nil)
        return CGImageDestinationFinalize(dest)
    }

    /// Stable 64-bit FNV-1a hex hash for cache filenames.
    private static func fnv64(_ data: Data) -> String {
        var h: UInt64 = 14695981039346656037
        for b in data { h = (h ^ UInt64(b)) &* 1099511628211 }
        return String(format: "%016llx", h)
    }
}
