import SwiftUI
import UniformTypeIdentifiers

/// What the settings window needs from the engine. `Splitter` conforms (SettingsWindow.swift);
/// a mock conforms in offscreen renders, so the views never touch real displays there.
@MainActor
protocol SplitsBackend: ObservableObject {
    var externals: [ExternalDisplay] { get }
    var active: Bool { get }
    var busy: Bool { get }
    var error: String? { get }
    var status: String { get }
    var autoSplit: Bool { get set }
    var openAtLogin: Bool { get }
    var reconnectGrace: TimeInterval { get set }
    var appLanguage: AppLanguage { get set }
    var layoutVersion: Int { get }
    func layout(for key: String) -> MonitorLayout
    func setLayout(_ layout: MonitorLayout, for key: String)
    func isSelected(key: String) -> Bool
    func setSelected(key: String, _ on: Bool)
    func applyConfiguration(layout: MonitorLayout, selected: Bool, for key: String)
    func setOpenAtLogin(_ on: Bool)
    func toggle()
    func identify()
}

enum SettingsPane: String, CaseIterable, Identifiable {
    case monitors, behaviour, about, log
    var id: String { rawValue }
    var title: String {
        switch self {
        case .monitors: return Voice.monitors
        case .behaviour: return Voice.behaviour
        case .about: return Voice.about
        case .log: return Voice.log
        }
    }
    var icon: String {
        switch self {
        case .monitors: return "display.2"
        case .behaviour: return "slider.horizontal.3"
        case .about: return "info.circle"
        case .log: return "list.bullet.rectangle"
        }
    }
}

// MARK: - Root

struct SettingsRoot<B: SplitsBackend>: View {
    @ObservedObject var backend: B
    @Environment(\.colorScheme) private var scheme
    @State var pane: SettingsPane = .monitors
    /// Off in offscreen renders (ImageRenderer does not draw scroll views).
    var scrolls = true
    /// The log shown in the Log pane (a fixed one in offscreen renders).
    var logStore: LogStore = .shared

    var body: some View {
        let _ = backend.appLanguage   // refreshes all copy immediately when language changes
        let c = YBZPalette.of(scheme)
        HStack(spacing: 0) {
            Sidebar(pane: $pane)
            Rectangle().fill(c.borderDefault).frame(width: 1)
            Group {
                // The log scrolls its own list, so its buttons stay in view.
                if scrolls && pane != .log { ScrollView { content } } else { content }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(c.bgPage)
        }
        .environment(\.ybz, c)
        .background(c.bgPage)
        .onReceive(NotificationCenter.default.publisher(for: .splitsShowSettingsPane)) { n in
            if let raw = n.object as? String, let p = SettingsPane(rawValue: raw) { pane = p }
        }
    }

    @ViewBuilder private var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            switch pane {
            case .monitors: MonitorsPane(backend: backend)
            case .behaviour: BehaviourPane(backend: backend)
            case .about: AboutPane()
            case .log: LogPane(store: logStore, scrolls: scrolls)
            }
        }
        .padding(.horizontal, YBZSpace.s10)
        .padding(.top, YBZSpace.s12)
        .padding(.bottom, YBZSpace.s10)
        .frame(maxWidth: pane == .log ? 760 : 640, maxHeight: pane == .log ? .infinity : nil, alignment: .topLeading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct Sidebar: View {
    @Environment(\.ybz) private var c
    @Binding var pane: SettingsPane

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("SPLITS")
                .font(YBZType.appTitle)
                .tracking(11.2 * 0.12)
                .foregroundStyle(c.textPrimary)
                .padding(.horizontal, YBZSpace.s3)
                .padding(.bottom, YBZSpace.s4)
            ForEach(SettingsPane.allCases) { p in
                SidebarItem(pane: p, selected: p == pane) { pane = p }
            }
            Spacer()
        }
        .padding(.horizontal, YBZSpace.s3)
        .padding(.top, 52)   // clears the traffic lights (transparent title bar)
        .frame(width: YBZSpace.sidebar)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(c.surfaceChrome)
    }
}

private struct SidebarItem: View {
    @Environment(\.ybz) private var c
    @Environment(\.accessibilityReduceMotion) private var reduce
    let pane: SettingsPane
    let selected: Bool
    let action: () -> Void
    @State private var hover = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: YBZSpace.s2) {
                Image(systemName: pane.icon).font(.system(size: 14)).symbolRenderingMode(.monochrome)
                    .foregroundStyle(selected ? c.textPrimary : c.textGhost)
                    .frame(width: 18)
                Text(pane.title).font(YBZType.tab)
                    .foregroundStyle(selected ? c.textPrimary : c.textMuted)
                Spacer()
            }
            .padding(.horizontal, YBZSpace.s3)
            .frame(height: 36)
            .background(selected ? c.stateActive : (hover ? c.stateHover : .clear),
                        in: RoundedRectangle(cornerRadius: YBZRadius.tab))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { h in withAnimation(ybzHover(reduce)) { hover = h } }
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

struct PaneHeader: View {
    @Environment(\.ybz) private var c
    let title: String
    let subtitle: String
    var body: some View {
        VStack(alignment: .leading, spacing: YBZSpace.s2) {
            Text(title).font(YBZType.heading).tracking(-0.96).foregroundStyle(c.textPrimary)
            Text(subtitle).font(YBZType.body).foregroundStyle(c.textMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.bottom, YBZSpace.s6)
    }
}

// MARK: - Monitors

private struct MonitorsPane<B: SplitsBackend>: View {
    @ObservedObject var backend: B
    @Environment(\.ybz) private var c
    @State private var selectedKey: String?

    var body: some View {
        PaneHeader(title: Voice.monitors,
                   subtitle: Voice.monitorsSubtitle)
        if backend.externals.isEmpty {
            YBZCard {
                VStack(alignment: .leading, spacing: YBZSpace.s2) {
                    Image(systemName: "display").font(.system(size: 18)).symbolRenderingMode(.monochrome).foregroundStyle(c.textGhost)
                        .padding(.bottom, YBZSpace.s1)
                    Text(Voice.emptyTitle).font(YBZType.title).foregroundStyle(c.textPrimary)
                    Text(Voice.emptyBody)
                        .font(YBZType.body).foregroundStyle(c.textMuted)
                }
            }
        } else {
            let current = backend.externals.first { $0.key == selectedKey } ?? backend.externals[0]
            if backend.externals.count > 1 {
                MonitorPicker(displays: backend.externals, selected: current.key) { selectedKey = $0 }
                    .padding(.bottom, YBZSpace.s4)
            }
            MonitorDetail(backend: backend, display: current)
                .id(current.key)
        }
    }
}

private struct MonitorPicker: View {
    @Environment(\.ybz) private var c
    let displays: [ExternalDisplay]
    let selected: String
    let pick: (String) -> Void
    var body: some View {
        HStack(spacing: YBZSpace.s2) {
            ForEach(displays) { d in
                Button { pick(d.key) } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(d.name).font(YBZType.tab).foregroundStyle(d.key == selected ? c.textPrimary : c.textMuted)
                        Text(d.isSplit ? Voice.splitBadge : Voice.joinedBadge)
                            .font(YBZType.caption).foregroundStyle(c.textMuted)
                    }
                    .padding(.horizontal, YBZSpace.s3)
                    .padding(.vertical, YBZSpace.s2)
                    .background(d.key == selected ? c.stateActive : .clear, in: RoundedRectangle(cornerRadius: YBZRadius.tab))
                    .overlay(RoundedRectangle(cornerRadius: YBZRadius.tab).strokeBorder(c.borderSubtle, lineWidth: 1))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct MonitorDetail<B: SplitsBackend>: View {
    @ObservedObject var backend: B
    let display: ExternalDisplay
    @Environment(\.ybz) private var c
    /// Pending edits for this monitor. Nothing is saved or re-split until the user clicks Apply.
    @State private var draftLayout: MonitorLayout?
    @State private var draftSelected: Bool?

    private var savedLayout: MonitorLayout {
        _ = backend.layoutVersion
        return backend.layout(for: display.key).normalized(on: display.size)
    }
    private var savedSelected: Bool { backend.isSelected(key: display.key) }
    private var shown: MonitorLayout { (draftLayout ?? savedLayout).normalized(on: display.size) }
    private var shownSelected: Bool { draftSelected ?? savedSelected }

    private var hasChanges: Bool {
        let layoutDirty = draftLayout.map { $0.normalized(on: display.size) != savedLayout } ?? false
        let selectionDirty = draftSelected.map { $0 != savedSelected } ?? false
        return layoutDirty || selectionDirty
    }

    private func editLayout(_ update: (inout MonitorLayout) -> Void) {
        var next = shown
        update(&next)
        let normalized = next.normalized(on: display.size)
        draftLayout = normalized == savedLayout ? nil : normalized
    }

    private func applyChanges() {
        let nextLayout = shown
        let nextSelected = shownSelected
        draftLayout = nil
        draftSelected = nil
        backend.applyConfiguration(layout: nextLayout, selected: nextSelected, for: display.key)
    }

    private func discardChanges() {
        draftLayout = nil
        draftSelected = nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: YBZSpace.s4) {
            // Monitor + preview
            YBZCard {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: YBZSpace.s1) {
                        Text(display.name).font(YBZType.title).tracking(-0.16).foregroundStyle(c.textPrimary)
                        Text(verbatim: "\(Int(display.pixelSize.width)) × \(Int(display.pixelSize.height)) · \(display.isPortrait ? Voice.portraitTitle : Voice.landscapeTitle) · \(Int(display.refreshRate.rounded())) Hz")
                            .font(YBZType.caption).monospacedDigit().foregroundStyle(c.textMuted)
                    }
                    Spacer()
                    HStack(spacing: YBZSpace.s2) {
                        if hasChanges {
                            YBZBadge(text: Voice.pendingBadge, strong: true)
                        }
                        YBZBadge(text: display.isSplit ? Voice.splitBadge : Voice.joinedBadge, strong: display.isSplit && !hasChanges)
                    }
                }
                .padding(.bottom, YBZSpace.s5)

                MonitorPreview(size: display.size, layout: shown,
                               onChange: { draftLayout = $0 },
                               onCommit: { l in
                                   let normalized = l.normalized(on: display.size)
                                   draftLayout = normalized == savedLayout ? nil : normalized
                               })
                    .frame(height: 300)
                    .frame(maxWidth: .infinity)

                if hasChanges {
                    HStack(spacing: YBZSpace.s3) {
                        Text(Voice.pendingHint)
                            .font(YBZType.caption)
                            .foregroundStyle(c.textPrimary)
                        Spacer()
                        Button(Voice.discardChanges) { discardChanges() }
                            .buttonStyle(YBZGhostStyle())
                            .disabled(backend.busy)
                        Button(Voice.applyChanges) { applyChanges() }
                            .buttonStyle(YBZPrimaryStyle())
                            .disabled(backend.busy)
                    }
                    .padding(.top, YBZSpace.s4)
                } else {
                    Text(Voice.dragHint)
                        .font(YBZType.caption)
                        .foregroundStyle(c.textMuted)
                        .frame(maxWidth: .infinity)
                        .padding(.top, YBZSpace.s3)
                }
            }

            // Layout
            YBZCard(padding: YBZSpace.s5) {
                CardTitle(Voice.layout).padding(.bottom, YBZSpace.s1)
                SettingsRow(label: Voice.direction) {
                    YBZSegmented(options: [(MonitorLayout.Direction.auto, Voice.auto),
                                           (.sideBySide, Voice.sideBySide),
                                           (.stacked, Voice.stacked)],
                                 selection: Binding(get: { shown.direction },
                                                    set: { dir in editLayout { $0.direction = dir } }))
                }
                SettingsRow(label: Voice.screens) {
                    YBZSegmented(options: (MonitorLayout.minParts...MonitorLayout.maxParts).map { ($0, "\($0)") },
                                 selection: Binding(get: { shown.parts },
                                                    set: { n in editLayout { $0.sizes = MonitorLayout.equalSizes(n) } }),
                                 minWidth: 44)
                }
                SettingsRow(label: Voice.sizes,
                            help: sizesText(shown)) {
                    Button(Voice.resetToEqual) {
                        editLayout { $0.sizes = MonitorLayout.equalSizes($0.parts) }
                    }
                    .buttonStyle(YBZGhostStyle())
                    .disabled(isEqual(shown))
                }
                SettingsRow(label: Voice.splitAutomatically,
                            help: Voice.autoSplitHelp,
                            last: true) {
                    YBZOnOff(isOn: Binding(get: { shownSelected },
                                           set: { val in draftSelected = (val == savedSelected) ? nil : val }))
                }
            }

            // Quality
            YBZCard(padding: YBZSpace.s5) {
                CardTitle(Voice.quality).padding(.bottom, YBZSpace.s1)
                SettingsRow(label: Voice.sharpText,
                            help: Voice.sharpTextHelp) {
                    YBZOnOff(isOn: Binding(get: { shown.hiDPI },
                                           set: { val in editLayout { $0.hiDPI = val } }))
                }
                SettingsRow(label: Voice.refreshRate, last: true) {
                    YBZSegmented(options: refreshOptions,
                                 selection: Binding(get: { shown.refreshRate.map { Int($0.rounded()) } ?? 0 },
                                                    set: { hz in editLayout { $0.refreshRate = hz == 0 ? nil : Double(hz) } }),
                                 minWidth: 52)
                }
            }

            // Divider line
            YBZCard(padding: YBZSpace.s5) {
                CardTitle(Voice.dividerCardTitle).padding(.bottom, YBZSpace.s1)
                SettingsRow(label: Voice.showDivider,
                            help: Voice.showDividerHelp,
                            last: !shown.divider.enabled) {
                    YBZOnOff(isOn: Binding(get: { shown.divider.enabled },
                                           set: { on in editLayout { $0.divider.enabled = on } }))
                }
                if shown.divider.enabled {
                    SettingsRow(label: Voice.dividerWidth) {
                        YBZSlider(value: Binding(get: { shown.divider.width },
                                                 set: { w in editLayout { $0.divider.width = w } }),
                                  range: DividerConfig.minWidth...DividerConfig.maxWidth,
                                  step: 1,
                                  readout: "\(Int(shown.divider.width.rounded())) pt")
                    }
                    SettingsRow(label: Voice.dividerOpacity) {
                        YBZSlider(value: Binding(get: { shown.divider.opacity },
                                                 set: { o in editLayout { $0.divider.opacity = o } }),
                                  range: DividerConfig.minOpacity...DividerConfig.maxOpacity,
                                  step: 0.05,
                                  readout: "\(Int((shown.divider.opacity * 100).rounded()))%")
                    }
                    SettingsRow(label: Voice.dividerTone, last: true) {
                        YBZSegmented(options: [(true, Voice.dividerLight), (false, Voice.dividerDark)],
                                     selection: Binding(get: { shown.divider.light },
                                                        set: { light in editLayout { $0.divider.light = light } }))
                    }
                }
            }

            // Wallpaper
            YBZCard(padding: YBZSpace.s5) {
                CardTitle(Voice.wallpaper).padding(.bottom, YBZSpace.s1)
                SettingsRow(label: Voice.wallpaperMode,
                            help: Voice.wallpaperModeHelp,
                            last: shown.wallpaper.mode == .system) {
                    YBZSegmented(options: [(WallpaperConfig.Mode.system, Voice.wallpaperSystem),
                                           (.span, Voice.wallpaperSpan),
                                           (.individual, Voice.wallpaperIndividual)],
                                 selection: Binding(get: { shown.wallpaper.mode },
                                                    set: { mode in editLayout { $0.wallpaper.mode = mode } }),
                                 minWidth: 64)
                }
                if shown.wallpaper.mode == .span {
                    SettingsRow(label: Voice.wallpaperImage, last: true) {
                        WallpaperPickerControl(
                            path: shown.wallpaper.spanPath,
                            onPick: { path in editLayout { $0.wallpaper.spanPath = path } },
                            onClear: { editLayout { $0.wallpaper.spanPath = nil } }
                        )
                    }
                } else if shown.wallpaper.mode == .individual {
                    ForEach(0..<shown.parts, id: \.self) { index in
                        SettingsRow(label: Voice.wallpaperPart(index + 1), last: index == shown.parts - 1) {
                            WallpaperPickerControl(
                                path: shown.wallpaper.path(forPart: index),
                                onPick: { path in
                                    editLayout { layout in
                                        var paths = layout.wallpaper.normalized(parts: layout.parts).partPaths
                                        paths[index] = path
                                        layout.wallpaper.partPaths = paths
                                    }
                                },
                                onClear: {
                                    editLayout { layout in
                                        var paths = layout.wallpaper.normalized(parts: layout.parts).partPaths
                                        paths[index] = nil
                                        layout.wallpaper.partPaths = paths
                                    }
                                }
                            )
                        }
                    }
                }
            }

            // Actions
            HStack(spacing: YBZSpace.s3) {
                if hasChanges {
                    Button(Voice.applyChanges) { applyChanges() }
                        .buttonStyle(YBZPrimaryStyle())
                        .disabled(backend.busy)
                    Button(Voice.discardChanges) { discardChanges() }
                        .buttonStyle(YBZGhostStyle())
                        .disabled(backend.busy)
                    Button(backend.active ? Voice.join : Voice.splitNow) {
                        if !backend.active { applyChanges() }
                        backend.toggle()
                    }
                    .buttonStyle(YBZGhostStyle())
                    .disabled(backend.busy || (!backend.active && !shownSelected && !backend.externals.contains { $0.key != display.key && backend.isSelected(key: $0.key) }))
                } else {
                    Button(backend.active ? Voice.join : Voice.splitNow) { backend.toggle() }
                        .buttonStyle(YBZPrimaryStyle())
                        .disabled(backend.busy || (!backend.active && !backend.externals.contains { backend.isSelected(key: $0.key) }))
                }
                Button(Voice.identify) { backend.identify() }
                    .buttonStyle(YBZGhostStyle())
                    .disabled(!backend.active || backend.busy)
                if !hasChanges {
                    Text(backend.status)
                        .font(YBZType.caption).monospacedDigit().foregroundStyle(c.textMuted)
                        .padding(.leading, YBZSpace.s1)
                }
                Spacer()
            }
            .padding(.top, YBZSpace.s2)
            if !backend.active && !shownSelected && !backend.externals.contains(where: { $0.key != display.key && backend.isSelected(key: $0.key) }) {
                Text(Voice.nothingSelected)
                    .font(YBZType.caption).foregroundStyle(c.textMuted)
            }
            if let e = backend.error { YBZErrorNote(text: e) }
        }
    }

    private var refreshOptions: [(value: Int, label: String)] {
        let native = Int(display.refreshRate.rounded())
        var o: [(Int, String)] = [(0, Voice.monitorRate(native))]
        for hz in [120, 100, 60, 30] where hz < native { o.append((hz, "\(hz) Hz")) }
        return o
    }

    private func sizesText(_ l: MonitorLayout) -> String {
        l.sizes.map { "\(Int(($0 * 100).rounded()))%" }.joined(separator: " · ")
    }

    private func isEqual(_ l: MonitorLayout) -> Bool {
        let e = 1 / Double(l.parts)
        return l.sizes.allSatisfy { abs($0 - e) < 0.005 }
    }
}

// MARK: - Preview with draggable dividers

/// The monitor drawn to scale with its parts. Dividers can be dragged; `onChange` fires while
/// dragging, `onCommit` once at the end.
struct MonitorPreview: View {
    @Environment(\.ybz) private var c
    let size: CGSize
    let layout: MonitorLayout
    let onChange: (MonitorLayout) -> Void
    let onCommit: (MonitorLayout) -> Void

    var body: some View {
        GeometryReader { geo in
            let aspect = max(size.width, 1) / max(size.height, 1)
            let fit = fitted(aspect: aspect, in: geo.size)
            let side = layout.isSideBySide(on: size)
            let edges = boundaries(layout.sizes)
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: YBZRadius.control)
                    .fill(c.bgPage)
                // Parts
                ForEach(0..<layout.parts, id: \.self) { i in
                    let a = edges[i], b = edges[i + 1]
                    let r = side
                        ? CGRect(x: a * fit.width, y: 0, width: (b - a) * fit.width, height: fit.height)
                        : CGRect(x: 0, y: a * fit.height, width: fit.width, height: (b - a) * fit.height)
                    PartTile(number: i + 1, percent: layout.sizes[i], compact: min(r.width, r.height) < 90)
                        .frame(width: max(r.width - 6, 0), height: max(r.height - 6, 0))
                        .position(x: r.midX, y: r.midY)
                }
                // Dividers
                ForEach(1..<layout.parts, id: \.self) { i in
                    Divider(side: side, at: edges[i], fit: fit, style: layout.divider) { pos, ended in
                        let l = moved(divider: i, to: pos)
                        ended ? onCommit(l) : onChange(l)
                    }
                }
                RoundedRectangle(cornerRadius: YBZRadius.control)
                    .strokeBorder(c.borderInput, lineWidth: 1)
                    .allowsHitTesting(false)
            }
            .frame(width: fit.width, height: fit.height)
            .coordinateSpace(name: "preview")
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
    }

    private func fitted(aspect: CGFloat, in box: CGSize) -> CGSize {
        let w = min(box.width, box.height * aspect)
        return CGSize(width: w, height: w / aspect)
    }

    private func boundaries(_ sizes: [Double]) -> [CGFloat] {
        var e: [CGFloat] = [0]
        for s in sizes { e.append(e.last! + CGFloat(s)) }
        e[e.count - 1] = 1
        return e
    }

    /// Moves boundary `i` to `pos` (0...1), keeping both neighbours at least minFraction, snapping
    /// to halves, thirds and quarters when close.
    private func moved(divider i: Int, to pos: CGFloat) -> MonitorLayout {
        let e = boundaries(layout.sizes)
        let minF = CGFloat(MonitorLayout.minFraction(for: size, sideBySide: layout.isSideBySide(on: size), parts: layout.parts))
        let lo = e[i - 1] + minF, hi = e[i + 1] - minF
        var p = min(max(pos, lo), hi)
        for s in [1.0 / 2, 1.0 / 3, 2.0 / 3, 1.0 / 4, 3.0 / 4] where abs(p - s) < 0.015 && s >= lo && s <= hi {
            p = s
        }
        var l = layout
        l.sizes[i - 1] = Double(p - e[i - 1])
        l.sizes[i] = Double(e[i + 1] - p)
        return l
    }

    private struct Divider: View {
        @Environment(\.ybz) private var c
        let side: Bool
        let at: CGFloat
        let fit: CGSize
        let style: DividerConfig
        let moved: (CGFloat, Bool) -> Void
        @State private var hover = false
        @State private var dragging = false

        var body: some View {
            let lit = hover || dragging
            ZStack {
                Rectangle().fill(Color.clear)   // wide hit area
                if style.enabled {
                    let previewW = max(1, min(CGFloat(style.width), 12))
                    Rectangle()
                        .fill((style.light ? Color.white : Color.black).opacity(style.opacity))
                        .frame(width: side ? previewW : max(fit.width - 2, 0),
                               height: side ? max(fit.height - 2, 0) : previewW)
                }
                Capsule().fill(lit ? c.textPrimary : c.textMuted)
                    .frame(width: side ? 4 : 28, height: side ? 28 : 4)
            }
            .frame(width: side ? 16 : fit.width, height: side ? fit.height : 16)
            .contentShape(Rectangle())
            .position(x: side ? at * fit.width : fit.width / 2, y: side ? fit.height / 2 : at * fit.height)
            .onHover { h in hover = h }
            .hoverCursor(side ? .resizeLeftRight : .resizeUpDown)
            .gesture(DragGesture(minimumDistance: 1, coordinateSpace: .named("preview"))
                .onChanged { v in
                    dragging = true
                    moved(side ? v.location.x / fit.width : v.location.y / fit.height, false)
                }
                .onEnded { v in
                    dragging = false
                    moved(side ? v.location.x / fit.width : v.location.y / fit.height, true)
                })
            .accessibilityLabel(Voice.divider)
        }
    }
}

/// Thumbnail + filename + Choose/Clear controls for picking a wallpaper image.
private struct WallpaperPickerControl: View {
    @Environment(\.ybz) private var c
    let path: String?
    let onPick: (String) -> Void
    let onClear: () -> Void
    @State private var thumbnail: NSImage?

    private var fileName: String {
        guard let path, !path.isEmpty else { return Voice.noImageSelected }
        return WallpaperManager.displayName(for: path)
    }

    var body: some View {
        HStack(spacing: YBZSpace.s2) {
            Group {
                if let thumbnail {
                    Image(nsImage: thumbnail)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    ZStack {
                        c.surfaceChrome
                        Image(systemName: "photo")
                            .font(.system(size: 11))
                            .foregroundStyle(c.textGhost)
                    }
                }
            }
            .frame(width: 40, height: 24)
            .clipShape(RoundedRectangle(cornerRadius: 4))
            .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(c.borderSubtle, lineWidth: 1))

            Text(fileName)
                .font(YBZType.caption)
                .foregroundStyle(path == nil ? c.textGhost : c.textSecondary)
                .lineLimit(1)
                .truncationMode(.middle)
                .frame(maxWidth: 130, alignment: .leading)

            Button(Voice.chooseImage) { pickImage() }
                .buttonStyle(YBZGhostStyle())
            if path != nil {
                Button(Voice.clearImage) { onClear() }
                    .buttonStyle(YBZGhostStyle())
            }
        }
        .task(id: path) {
            guard let path, !path.isEmpty else {
                thumbnail = nil
                return
            }
            let url = URL(fileURLWithPath: path)
            let cg = await Task.detached(priority: .utility) {
                WallpaperManager.decodeOrientedImage(at: url).flatMap {
                    WallpaperManager.renderAspectFill($0, width: 80, height: 48)
                }
            }.value
            thumbnail = cg.map { NSImage(cgImage: $0, size: NSSize(width: 40, height: 24)) }
        }
    }

    private func pickImage() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.image]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        if panel.runModal() == .OK, let url = panel.url {
            onPick(url.path)
        }
    }
}

private struct PartTile: View {
    @Environment(\.ybz) private var c
    let number: Int
    let percent: Double
    let compact: Bool
    var body: some View {
        VStack(spacing: compact ? 0 : YBZSpace.s1) {
            Text("\(number)").font(compact ? YBZType.title : YBZType.display).tracking(compact ? 0 : -0.77)
                .foregroundStyle(c.textPrimary)
            Text("\(Int((percent * 100).rounded()))%").font(YBZType.caption).monospacedDigit()
                .foregroundStyle(c.textMuted)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(c.surfaceCard, in: RoundedRectangle(cornerRadius: YBZRadius.tab))
        .overlay(RoundedRectangle(cornerRadius: YBZRadius.tab).strokeBorder(c.borderSubtle, lineWidth: 1))
    }
}

// MARK: - Behaviour

private struct BehaviourPane<B: SplitsBackend>: View {
    @ObservedObject var backend: B
    @Environment(\.ybz) private var c

    var body: some View {
        PaneHeader(title: Voice.behaviour,
                   subtitle: Voice.behaviourSubtitle)
        VStack(alignment: .leading, spacing: YBZSpace.s4) {
            YBZCard(padding: YBZSpace.s5) {
                SettingsRow(label: Voice.splitOnConnect,
                            help: Voice.splitOnConnectHelp) {
                    YBZOnOff(isOn: Binding(get: { backend.autoSplit }, set: { backend.autoSplit = $0 }))
                }
                SettingsRow(label: Voice.openAtLogin,
                            help: Voice.openAtLoginHelp) {
                    YBZOnOff(isOn: Binding(get: { backend.openAtLogin }, set: { backend.setOpenAtLogin($0) }))
                }
                SettingsRow(label: Voice.reconnectGrace,
                            help: Voice.reconnectGraceHelp) {
                    YBZSegmented(options: [(30, Voice.seconds(30)),
                                           (120, Voice.minutes(2)),
                                           (300, Voice.minutes(5)),
                                           (600, Voice.minutes(10))],
                                 selection: Binding(get: { Int(backend.reconnectGrace.rounded()) },
                                                    set: { backend.reconnectGrace = TimeInterval($0) }),
                                 minWidth: 52)
                }
                VStack(alignment: .leading, spacing: YBZSpace.s3) {
                    VStack(alignment: .leading, spacing: YBZSpace.s1) {
                        MicroLabel(Voice.language)
                        Text(Voice.languageHelp)
                            .font(YBZType.caption).foregroundStyle(c.textMuted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    YBZSegmented(options: AppLanguage.allCases.map { ($0, $0.pickerLabel) },
                                 selection: Binding(get: { backend.appLanguage },
                                                    set: { backend.appLanguage = $0 }),
                                 minWidth: 48)
                }
                .padding(.top, YBZSpace.s3)
            }
            if let e = backend.error { YBZErrorNote(text: e) }
            YBZCard(padding: YBZSpace.s5) {
                CardTitle(Voice.emergencyJoin).padding(.bottom, YBZSpace.s2)
                HStack(spacing: YBZSpace.s3) {
                    Text("⌃⌥⌘J").font(YBZType.title).monospacedDigit().foregroundStyle(c.textPrimary)
                    Text(Voice.emergencyJoinHelp)
                        .font(YBZType.body).foregroundStyle(c.textMuted)
                }
            }
            YBZCard(padding: YBZSpace.s5) {
                CardTitle(Voice.recordingTitle).padding(.bottom, YBZSpace.s2)
                Text(Voice.recordingWhy)
                    .font(YBZType.body).foregroundStyle(c.textMuted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, YBZSpace.s3)
                SettingsRow(label: Voice.recordingWhatLabel, help: Voice.recordingWhat) { EmptyView() }
                SettingsRow(label: Voice.recordingNotLabel, help: Voice.recordingNot) { EmptyView() }
                SettingsRow(label: Voice.recordingWhenLabel, help: Voice.recordingWhen) { EmptyView() }
                SettingsRow(label: Voice.recordingPromptLabel, help: Voice.recordingPrompt, last: true) { EmptyView() }
            }
            YBZCard(padding: YBZSpace.s5) {
                CardTitle(Voice.displaySettings).padding(.bottom, YBZSpace.s2)
                Text(Voice.displaySettingsNote)
                    .font(YBZType.body).foregroundStyle(c.textMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

// MARK: - About

private struct AboutPane: View {
    @Environment(\.ybz) private var c
    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.1.0"
    }

    var body: some View {
        PaneHeader(title: "Splits",
                   subtitle: Voice.aboutSubtitle)
        YBZCard(padding: YBZSpace.s5) {
            SettingsRow(label: Voice.version) {
                Text(version).font(YBZType.value).monospacedDigit().foregroundStyle(c.textPrimary)
            }
            SettingsRow(label: Voice.madeBy, last: true) {
                Button { NSWorkspace.shared.open(URL(string: "https://yassine.benzriouil.com")!) } label: {
                    Text(verbatim: "yassine.benzriouil.com").font(YBZType.value).underline().foregroundStyle(c.textPrimary)
                }
                .buttonStyle(.plain)
                .hoverCursor(.pointingHand)
            }
        }
    }
}

/// Pushes an NSCursor on hover and always balances it on exit or view disappearance.
private struct HoverCursorModifier: ViewModifier {
    let cursor: NSCursor
    @State private var pushed = false

    func body(content: Content) -> some View {
        content
            .onHover { hovering in
                if hovering, !pushed {
                    cursor.push()
                    pushed = true
                } else if !hovering, pushed {
                    NSCursor.pop()
                    pushed = false
                }
            }
            .onDisappear {
                if pushed {
                    NSCursor.pop()
                    pushed = false
                }
            }
    }
}

private extension View {
    func hoverCursor(_ cursor: NSCursor) -> some View {
        modifier(HoverCursorModifier(cursor: cursor))
    }
}

/// Card heading: title role, sentence case (row labels below carry the uppercase micro style).
struct CardTitle: View {
    @Environment(\.ybz) private var c
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text).font(YBZType.title).tracking(-0.16).foregroundStyle(c.textPrimary)
    }
}
