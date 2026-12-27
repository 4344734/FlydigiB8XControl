import SwiftUI
import AppKit

// MARK: - Authentic ColorOS 17 (COUI 17) Design Tokens
// Verified against real ColorOS 17 PJZ110 Battery.apk / Clock.apk / Settings / Display

private enum ColorOSTheme {
    // Official COUI 17 Brand & Semantic Accents
    static let blue   = Color(red: 0.000, green: 0.502, blue: 1.000) // #0080FF
    static let blueDark = Color(red: 0.102, green: 0.549, blue: 1.000) // #1A8CFF
    static let green  = Color(red: 0.000, green: 0.741, blue: 0.075) // #00BD13
    static let greenDark = Color(red: 0.141, green: 0.698, blue: 0.196) // #24B232
    static let orange = Color(red: 1.000, green: 0.467, blue: 0.000) // #FF7700
    static let orangeDark = Color(red: 0.941, green: 0.510, blue: 0.133) // #F08222
    static let violet = Color(red: 0.353, green: 0.278, blue: 1.000) // #5A47FF
    static let violetDark = Color(red: 0.443, green: 0.380, blue: 1.000) // #7161FF
    static let red    = Color(red: 0.859, green: 0.220, blue: 0.173) // #DB382C
    static let redDark = Color(red: 1.000, green: 0.424, blue: 0.380) // #FF6C61

    static func accentBlue(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? blueDark : blue
    }
    static func accentGreen(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? greenDark : green
    }
    static func accentOrange(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? orangeDark : orange
    }
    static func accentViolet(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? violetDark : violet
    }
    static func accentRed(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? redDark : red
    }

    // High-contrast ink on soft tinted backgrounds
    static func blueText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.361, green: 0.667, blue: 1.000) : Color(red: 0.000, green: 0.408, blue: 0.839)
    }
    static func greenText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.290, green: 0.871, blue: 0.376) : Color(red: 0.000, green: 0.529, blue: 0.055)
    }
    static func orangeText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 1.000, green: 0.627, blue: 0.278) : Color(red: 0.780, green: 0.353, blue: 0.000)
    }
    static func violetText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.604, green: 0.557, blue: 1.000) : Color(red: 0.290, green: 0.220, blue: 0.878)
    }

    // Pure Neutral COUI 17 Canvas & Surfaces (NO blue tint)
    static func canvas(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color.black                                            // #000000 OLED
            : Color(red: 0.941, green: 0.945, blue: 0.949)           // #F0F1F2
    }

    static func card(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.102, green: 0.102, blue: 0.102)           // #1A1A1A neutral charcoal
            : Color.white                                            // #FFFFFF
    }

    static func subtleSurface(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.149, green: 0.149, blue: 0.149)           // #262626
            : Color(red: 0.957, green: 0.961, blue: 0.965)           // #F4F5F6
    }

    static func trackBackground(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.165, green: 0.165, blue: 0.173)           // #2A2A2C
            : Color(red: 0.918, green: 0.922, blue: 0.925)           // #EAEBEC
    }

    static func switchOff(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.227, green: 0.227, blue: 0.235)           // #3A3A3C
            : Color(red: 0.839, green: 0.843, blue: 0.847)           // #D6D7D8
    }

    static func segTrack(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.149, green: 0.149, blue: 0.149)           // #262626
            : Color(red: 0.941, green: 0.945, blue: 0.949)           // #F0F1F2
    }

    static func segActive(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0.235, green: 0.235, blue: 0.243)           // #3C3C3E
            : Color.white                                            // #FFFFFF
    }

    static func divider(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color.white.opacity(0.09)
            : Color.black.opacity(0.06)
    }

    static func primaryInk(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(white: 0.96)
            : Color(red: 0.078, green: 0.078, blue: 0.078)           // #141414
    }

    static func secondaryInk(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color.white.opacity(0.54)
            : Color.black.opacity(0.54)
    }

    static func tertiaryInk(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color.white.opacity(0.34)
            : Color.black.opacity(0.34)
    }

    static func tintFill(_ color: Color, _ scheme: ColorScheme) -> Color {
        color.opacity(scheme == .dark ? 0.16 : 0.085)
    }

    static func floatingBorder(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color.white.opacity(0.14)
            : Color.white.opacity(0.92)
    }

    static func floatingShadow(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color.black.opacity(0.55)
            : Color.black.opacity(0.10)
    }
}

private struct VisualStyleKey: EnvironmentKey {
    static let defaultValue: AppVisualStyle = .macOS
}

extension EnvironmentValues {
    var visualStyle: AppVisualStyle {
        get { self[VisualStyleKey.self] }
        set { self[VisualStyleKey.self] = newValue }
    }
}

// MARK: - Main ContentView

struct ContentView: View {
    @ObservedObject var manager: B8XBluetoothManager
    @Environment(\.colorScheme) private var scheme

    private var isMacStyle: Bool { manager.visualStyle == .macOS }
    private var controlAccent: Color { isMacStyle ? Color.accentColor : ColorOSTheme.accentBlue(scheme) }
    private var controlAccentText: Color { isMacStyle ? Color.accentColor : ColorOSTheme.blueText(scheme) }

    var body: some View {
        GeometryReader { geo in
            let isWide = geo.size.width >= 680 && geo.size.height >= 540
            let showBottomTabBar = !isMacStyle && !isWide && manager.connectionState.isConnected && manager.status != nil
            let macCanvas = scheme == .dark
                ? Color(nsColor: .windowBackgroundColor)
                : Color(red: 0.949, green: 0.953, blue: 0.961)

            if isMacStyle && manager.connectionState.isConnected, let status = manager.status {
                macNativeTabView(status, isWide: isWide)
            } else {
                ZStack(alignment: .bottom) {
                    (isMacStyle ? macCanvas : ColorOSTheme.canvas(scheme))
                        .ignoresSafeArea()

                    ScrollView {
                        VStack(spacing: isMacStyle ? 12 : 14) {
                            if manager.connectionState.isConnected {
                                if let status = manager.status {
                                    if isWide {
                                        wideDashboardLayout(status)
                                    } else {
                                        compactTabLayout(status)
                                    }
                                } else {
                                    headerHeroCard
                                    waitingForFirstFrameCard
                                }
                            } else {
                                headerHeroCard
                                discoveryCard
                            }
                        }
                        .padding(.horizontal, isMacStyle ? 18 : 16)
                        .padding(.top, 14)
                        .padding(.bottom, showBottomTabBar ? 86 : 18)
                        .frame(maxWidth: isWide ? 1120 : 540)
                        .frame(maxWidth: .infinity)
                    }
                    .modifier(MacScrollEdgeEffectModifier(isMacStyle: isMacStyle, hasBottomBar: showBottomTabBar))

                    if showBottomTabBar {
                        // Subtle bottom fade scrim so scrolled cards never clash harshly behind dock
                        LinearGradient(
                            colors: [ColorOSTheme.canvas(scheme).opacity(0.0), ColorOSTheme.canvas(scheme).opacity(0.85)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 84)
                        .allowsHitTesting(false)

                        ColorOSFloatingTabBar(
                            selectedTab: $manager.selectedTab,
                            isOverclock: manager.status?.isOverclock == true,
                            scheme: scheme
                        )
                        .padding(.horizontal, 20)
                        .padding(.bottom, 12)
                    }
                }
            }
        }
        .environment(\.visualStyle, manager.visualStyle)
        .modifier(MacToolbarBackgroundModifier(isMacStyle: isMacStyle))
        .frame(minWidth: 360, idealWidth: 820, minHeight: 440, idealHeight: 680)
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button {
                    manager.showFAQSheet = true
                } label: {
                    Image(systemName: "questionmark.circle")
                }
                .help("常见问题与按键说明")

                if manager.connectionState.isConnected {
                    Button {
                        manager.refreshNow()
                        manager.queryExtras()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .help("立即刷新状态 (⌘R)")
                    .disabled(manager.isBusy)

                    Button {
                        manager.disconnect(userInitiated: true)
                    } label: {
                        Image(systemName: "eject")
                    }
                    .help("断开并释放蓝牙 (⌘K)")
                } else {
                    Button {
                        if case .scanning = manager.connectionState {
                            manager.disconnect(userInitiated: true)
                        } else {
                            manager.startScan()
                        }
                    } label: {
                        Image(systemName: manager.connectionState == .scanning ? "stop.circle" : "antenna.radiowaves.left.and.right")
                    }
                    .help(manager.connectionState == .scanning ? "停止扫描" : "扫描附近 B8X (⌘K)")
                    .disabled(!canScan)
                }
            }
        }
        .sheet(isPresented: $manager.showFAQSheet) {
            FAQSheetView(manager: manager)
        }
    }

    private var canScan: Bool {
        switch manager.connectionState {
        case .bluetoothOff, .bluetoothUnauthorized, .bluetoothUnsupported, .initializing:
            return false
        case .connecting, .discoveringServices:
            return false
        default:
            return true
        }
    }

    // MARK: - Responsive Layouts (Wide Single-Page vs Compact Bottom-Tab)

    private func wideDashboardLayout(_ status: B8XProtocol.Status) -> some View {
        VStack(spacing: 14) {
            headerHeroCard

            // Full-width overview telemetry section on its own row
            VStack(alignment: .leading, spacing: 6) {
                ColorOSSectionLabel(title: "降温状态", scheme: scheme)
                telemetryCard(status)
            }

            // Balanced 2-column control grid
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    ColorOSSectionLabel(
                        title: "散热模式",
                        trailing: status.isOverclock ? "超频中" : (status.mode?.title ?? "未知"),
                        trailingColor: status.isOverclock ? ColorOSTheme.orangeText(scheme) : ColorOSTheme.secondaryInk(scheme),
                        scheme: scheme
                    )
                    coolingModeCard(status)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

                VStack(alignment: .leading, spacing: 6) {
                    ColorOSSectionLabel(
                        title: "灯光",
                        trailing: status.light ? B8XProtocol.LEDMode.displayName(forRaw: status.ledModeRaw) : "已关闭",
                        trailingColor: status.light ? ColorOSTheme.blueText(scheme) : ColorOSTheme.secondaryInk(scheme),
                        scheme: scheme
                    )
                    lightingCard(status)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            .fixedSize(horizontal: false, vertical: true)

            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    ColorOSSectionLabel(
                        title: "超频与自动化",
                        trailing: status.isOverclock ? "运行中" : nil,
                        trailingColor: ColorOSTheme.orangeText(scheme),
                        scheme: scheme
                    )
                    overclockCard(status)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

                VStack(alignment: .leading, spacing: 6) {
                    ColorOSSectionLabel(
                        title: "保护与定时关机",
                        trailing: status.isTimerActive && status.timerRemainingSeconds > 0 ? "倒计时 \(formatRemaining(status.timerRemainingSeconds))" : nil,
                        trailingColor: ColorOSTheme.orangeText(scheme),
                        scheme: scheme
                    )
                    protectionAndTimerCard(status)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 6) {
                ColorOSSectionLabel(title: "关于与帮助", scheme: scheme)
                firmwareAndHelpCard(status)
            }
        }
    }

    @ViewBuilder
    private func macNativeTabView(_ status: B8XProtocol.Status, isWide: Bool) -> some View {
        let macCanvas = scheme == .dark
            ? Color(nsColor: .windowBackgroundColor)
            : Color(red: 0.949, green: 0.953, blue: 0.961)
        let tabView = TabView(selection: $manager.selectedTab) {
            ForEach(AppTab.allCases) { tab in
                Tab(tab.title, systemImage: tab.symbol, value: tab) {
                    ZStack {
                        macCanvas.ignoresSafeArea()
                        ScrollView {
                            VStack(spacing: 12) {
                                tabSectionContent(for: tab, status: status)
                            }
                            .padding(.horizontal, 18)
                            .padding(.top, 14)
                            .padding(.bottom, 20)
                            .frame(maxWidth: isWide ? 760 : 540)
                            .frame(maxWidth: .infinity)
                        }
                        .modifier(MacScrollEdgeEffectModifier(isMacStyle: true, hasBottomBar: false))
                    }
                }
            }
        }

        if isWide {
            tabView.tabViewStyle(.sidebarAdaptable)
        } else {
            tabView.tabViewStyle(.tabBarOnly)
        }
    }

    @ViewBuilder
    private func compactTabLayout(_ status: B8XProtocol.Status) -> some View {
        tabSectionContent(for: manager.selectedTab, status: status)
    }

    @ViewBuilder
    private func tabSectionContent(for tab: AppTab, status: B8XProtocol.Status) -> some View {
        switch tab {
        case .overview:
            headerHeroCard
            VStack(alignment: .leading, spacing: 6) {
                ColorOSSectionLabel(title: "降温状态", scheme: scheme)
                telemetryCard(status)
            }
            compactQuickSummaryBar(status)
        case .power:
            VStack(alignment: .leading, spacing: 6) {
                ColorOSSectionLabel(
                    title: "散热模式",
                    trailing: status.isOverclock ? "超频中" : (status.mode?.title ?? "未知"),
                    trailingColor: status.isOverclock ? ColorOSTheme.orangeText(scheme) : ColorOSTheme.secondaryInk(scheme),
                    scheme: scheme
                )
                coolingModeCard(status)
            }
            VStack(alignment: .leading, spacing: 6) {
                ColorOSSectionLabel(
                    title: "超频与自动化",
                    trailing: status.isOverclock ? "运行中" : nil,
                    trailingColor: ColorOSTheme.orangeText(scheme),
                    scheme: scheme
                )
                overclockCard(status)
            }
        case .lighting:
            VStack(alignment: .leading, spacing: 6) {
                ColorOSSectionLabel(
                    title: "灯光",
                    trailing: status.light ? B8XProtocol.LEDMode.displayName(forRaw: status.ledModeRaw) : "已关闭",
                    trailingColor: status.light ? controlAccentText : ColorOSTheme.secondaryInk(scheme),
                    scheme: scheme
                )
                lightingCard(status)
            }
        case .settings:
            VStack(alignment: .leading, spacing: 6) {
                ColorOSSectionLabel(
                    title: "保护与定时关机",
                    trailing: status.isTimerActive && status.timerRemainingSeconds > 0 ? "倒计时 \(formatRemaining(status.timerRemainingSeconds))" : nil,
                    trailingColor: ColorOSTheme.orangeText(scheme),
                    scheme: scheme
                )
                protectionAndTimerCard(status)
            }
            VStack(alignment: .leading, spacing: 6) {
                ColorOSSectionLabel(title: "关于与帮助", scheme: scheme)
                firmwareAndHelpCard(status)
            }
        }
    }

    private func compactQuickSummaryBar(_ status: B8XProtocol.Status) -> some View {
        let cardCorner: CGFloat = isMacStyle ? 16 : 22
        return HStack(spacing: 10) {
            Button {
                manager.selectedTab = .power
            } label: {
                HStack(spacing: 10) {
                    Circle()
                        .fill(ColorOSTheme.tintFill(status.isOverclock ? ColorOSTheme.accentOrange(scheme) : controlAccent, scheme))
                        .frame(width: 34, height: 34)
                        .overlay(
                            Image(systemName: status.isOverclock ? "flame.fill" : "bolt.fill")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(status.isOverclock ? ColorOSTheme.orangeText(scheme) : controlAccentText)
                        )
                    VStack(alignment: .leading, spacing: 1) {
                        Text(status.isOverclock ? "超频运行中" : (status.mode?.title ?? "功率"))
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                        Text(strengthLabel(for: status))
                            .font(.system(size: 11))
                            .foregroundStyle(ColorOSTheme.secondaryInk(scheme))
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(ColorOSTheme.tertiaryInk(scheme))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 11)
                .background(cardSurface(accentTint: status.isOverclock ? ColorOSTheme.accentOrange(scheme) : nil))
                .contentShape(RoundedRectangle(cornerRadius: cardCorner, style: .continuous))
            }
            .buttonStyle(.plain)

            Button {
                manager.selectedTab = .lighting
            } label: {
                HStack(spacing: 10) {
                    Circle()
                        .fill(ColorOSTheme.tintFill(controlAccent, scheme))
                        .frame(width: 34, height: 34)
                        .overlay(
                            Image(systemName: status.light ? "lightbulb.fill" : "lightbulb")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(controlAccentText)
                        )
                    VStack(alignment: .leading, spacing: 1) {
                        Text("灯光")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                        Text(status.light ? B8XProtocol.LEDMode.displayName(forRaw: status.ledModeRaw) : "已关闭")
                            .font(.system(size: 11))
                            .foregroundStyle(ColorOSTheme.secondaryInk(scheme))
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(ColorOSTheme.tertiaryInk(scheme))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 11)
                .background(cardSurface())
                .contentShape(RoundedRectangle(cornerRadius: cardCorner, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Hero Header Card (Title + Action LEFT, Turbine RIGHT, NO version badge)

    private var headerHeroCard: some View {
        let isOC = manager.status?.isOverclock == true
        let isConnected = manager.connectionState.isConnected

        return HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 10) {
                    Text("飞智 B8X")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                        .lineLimit(1)

                    headerActionButton
                }

                HStack(spacing: 6) {
                    Circle()
                        .fill(statusDotColor)
                        .frame(width: 7, height: 7)
                    Text(statusSubtitle)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(isConnected ? (isOC ? ColorOSTheme.orangeText(scheme) : ColorOSTheme.greenText(scheme)) : ColorOSTheme.secondaryInk(scheme))
                        .monospacedDigit()
                }

                Text("智控骤冷 · 革新吸风")
                    .font(.system(size: 11))
                    .foregroundStyle(ColorOSTheme.tertiaryInk(scheme))
            }

            Spacer(minLength: 8)

            B8XTurbineAvatar(
                isConnected: isConnected,
                isOverclock: isOC,
                isScanning: manager.connectionState == .scanning,
                rpm: manager.status?.rpm ?? 0,
                scheme: scheme
            )
            .frame(width: 60, height: 60)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .background(cardSurface(accentTint: isOC ? ColorOSTheme.accentOrange(scheme) : nil))
    }

    @ViewBuilder
    private var headerActionButton: some View {
        if manager.connectionState.isConnected {
            actionCapsuleButton(title: "断开", prominent: false) {
                manager.disconnect(userInitiated: true)
            }
            .help("释放蓝牙连接，以便手机官方 App 连接")
        } else if manager.connectionState == .bluetoothUnauthorized {
            actionCapsuleButton(title: "系统设置", prominent: true) {
                if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Bluetooth") {
                    NSWorkspace.shared.open(url)
                }
            }
        } else if manager.connectionState == .scanning {
            HStack(spacing: 6) {
                ProgressView().controlSize(.small)
                actionCapsuleButton(title: "停止", prominent: false) {
                    manager.disconnect(userInitiated: true)
                }
            }
        } else if manager.connectionState.isBusyConnecting {
            ProgressView().controlSize(.small)
        } else {
            actionCapsuleButton(title: "扫描", prominent: true) {
                manager.startScan()
            }
            .disabled(!canScan)
        }
    }

    @ViewBuilder
    private func actionCapsuleButton(title: String, prominent: Bool, action: @escaping () -> Void) -> some View {
        if isMacStyle {
            if #available(macOS 26.0, *) {
                if prominent {
                    Button(title, action: action)
                        .buttonStyle(.glassProminent)
                        .buttonBorderShape(.capsule)
                        .controlSize(.small)
                } else {
                    Button(title, action: action)
                        .buttonStyle(.glass)
                        .buttonBorderShape(.capsule)
                        .controlSize(.small)
                }
            } else {
                Button(title, action: action)
                    .buttonBorderShape(.capsule)
                    .controlSize(.small)
            }
        } else {
            Button(action: action) {
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(prominent ? Color.white : ColorOSTheme.blueText(scheme))
                    .padding(.horizontal, prominent ? 14 : 13)
                    .padding(.vertical, 5.5)
                    .background(Capsule().fill(prominent ? ColorOSTheme.accentBlue(scheme) : ColorOSTheme.tintFill(ColorOSTheme.accentBlue(scheme), scheme)))
            }
            .buttonStyle(.plain)
        }
    }

    private var statusDotColor: Color {
        switch manager.connectionState {
        case .connected:
            return manager.status?.isOverclock == true ? ColorOSTheme.accentOrange(scheme) : ColorOSTheme.accentGreen(scheme)
        case .scanning, .connecting, .discoveringServices:
            return ColorOSTheme.accentBlue(scheme)
        case .bluetoothOff, .bluetoothUnauthorized, .bluetoothUnsupported:
            return ColorOSTheme.accentOrange(scheme)
        default:
            return ColorOSTheme.tertiaryInk(scheme)
        }
    }

    private var statusSubtitle: String {
        switch manager.connectionState {
        case .connected:
            var parts = [manager.status?.isOverclock == true ? "超频运行中" : "已连接"]
            if let rssi = manager.connectedRSSI {
                parts.append("\(rssi) dBm")
            }
            if let label = manager.pendingCommandLabel {
                parts.append("正在\(label)…")
            }
            return parts.joined(separator: " · ")
        case .scanning:
            return manager.autoConnectEnabled ? "自动搜索 B8X 中…" : "正在扫描…"
        case .disconnected:
            return manager.isWaitingToAutoReconnect ? "等待自动重连…" : "未连接"
        default:
            return manager.connectionState.label
        }
    }

    // MARK: - Telemetry Card (降温状态 — Flat COUI 17)

    private func telemetryCard(_ status: B8XProtocol.Status) -> some View {
        let deltaProgress = min(1.0, max(0.06, status.deltaTemperature / 58.0))

        return VStack(spacing: 14) {
            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 5) {
                        Circle().fill(status.isOverclock ? ColorOSTheme.accentOrange(scheme) : ColorOSTheme.accentBlue(scheme)).frame(width: 6.5, height: 6.5)
                        Text("冷面温度")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(ColorOSTheme.secondaryInk(scheme))
                    }
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text(String(format: "%.1f", status.coldTemperature))
                            .font(.system(size: 34, weight: .semibold))
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                            .fixedSize(horizontal: true, vertical: false)
                            .foregroundStyle(status.isOverclock ? ColorOSTheme.orangeText(scheme) : ColorOSTheme.primaryInk(scheme))
                        Text("°C")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(ColorOSTheme.secondaryInk(scheme))
                    }
                }
                .layoutPriority(1)
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(spacing: 4) {
                    Text("温差 ΔT")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(ColorOSTheme.tertiaryInk(scheme))
                    Text(String(format: "%.1f °C", status.deltaTemperature))
                        .font(.system(size: 12, weight: .semibold))
                        .monospacedDigit()
                        .lineLimit(1)
                        .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(ColorOSTheme.subtleSurface(scheme)))
                }
                .fixedSize()

                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 5) {
                        Circle().fill(ColorOSTheme.accentOrange(scheme)).frame(width: 6.5, height: 6.5)
                        Text("热面温度")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(ColorOSTheme.secondaryInk(scheme))
                    }
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text("\(status.hotTemperature)")
                            .font(.system(size: 34, weight: .semibold))
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                            .fixedSize(horizontal: true, vertical: false)
                            .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                        Text("°C")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(ColorOSTheme.secondaryInk(scheme))
                    }
                }
                .layoutPriority(1)
                .frame(maxWidth: .infinity, alignment: .trailing)
            }

            // COUI 17 Clean Capsule Thermal Bridge Bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(ColorOSTheme.trackBackground(scheme))
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [ColorOSTheme.accentBlue(scheme), ColorOSTheme.accentOrange(scheme)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(18, geo.size.width * deltaProgress))
                }
            }
            .frame(height: 8)

            // 3 flat COUI 17 metric tiles
            HStack(spacing: 8) {
                pillMetric(label: "风扇转速", value: "\(status.rpm.formatted())", unit: "RPM")
                pillMetric(label: "当前档位", value: strengthLabel(for: status), unit: nil)
                pillMetric(label: "制冷占空", value: "\(status.peltierActualRaw)", unit: nil)
            }

            if manager.history.count >= 2 {
                TemperatureSparkline(points: manager.history, scheme: scheme)
                    .frame(height: 68)
                    .accessibilityLabel("温度变化趋势图")
            }

            HStack {
                Text("实时轮询（每 2 秒）")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(ColorOSTheme.secondaryInk(scheme))
                Spacer()
                ColorOSSwitch(
                    isOn: $manager.autoPollEnabled,
                    tint: controlAccent,
                    scheme: scheme
                )
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(cardSurface())
    }

    private func pillMetric(label: String, value: String, unit: String?) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(ColorOSTheme.secondaryInk(scheme))
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 14.5, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                if let unit {
                    Text(unit)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(ColorOSTheme.tertiaryInk(scheme))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(ColorOSTheme.subtleSurface(scheme))
        )
    }

    private func strengthLabel(for status: B8XProtocol.Status) -> String {
        if status.isOverclock { return "超频" }
        if let sp = status.smartPreset { return sp.title }
        if let preset = status.preset { return preset.title }
        if status.mode == .expert { return "专家" }
        if status.mode == .smart { return "智能" }
        return "档位 \(status.coldLevel)"
    }

    // MARK: - Cooling Mode Card (Outlined-Tint Tiles like Battery.apk)

    private func coolingModeCard(_ status: B8XProtocol.Status) -> some View {
        let supportedMode = status.mode
        let controlsDisabled = manager.isBusy || supportedMode == nil

        return VStack(alignment: .leading, spacing: 14) {
            ColorOSSegmentedPill(
                items: B8XProtocol.Mode.allCases,
                selection: supportedMode ?? .fixed,
                title: { $0.title },
                disabled: controlsDisabled,
                scheme: scheme
            ) { newMode in
                guard newMode != supportedMode else { return }
                manager.send(.mode(newMode))
            }

            if let mode = supportedMode {
                Text(mode.subtitle)
                    .font(.system(size: 11.5))
                    .foregroundStyle(ColorOSTheme.secondaryInk(scheme))
            }

            if supportedMode == .smart {
                HStack(spacing: 9) {
                    ForEach(B8XProtocol.SmartPreset.allCases) { preset in
                        let selected = status.smartPreset == preset
                        let accent = controlAccent
                        let accentText = controlAccentText
                        presetTile(
                            icon: preset == .quiet ? "moon.fill" : "snowflake",
                            title: preset.title,
                            subtitle: preset.subtitle,
                            selected: selected,
                            disabled: controlsDisabled,
                            accent: accent,
                            accentText: accentText
                        ) {
                            manager.send(.smartPreset(preset))
                        }
                    }
                }
            } else if supportedMode == .fixed {
                HStack(spacing: 8) {
                    ForEach(B8XProtocol.CoolingPreset.allCases) { preset in
                        let selected = status.preset == preset
                        let icon: String = preset == .saving ? "leaf.fill" : (preset == .strong ? "wind" : "bolt.fill")
                        let accent: Color = controlAccent
                        let accentText: Color = controlAccentText
                        presetTile(
                            icon: icon,
                            title: preset.title,
                            subtitle: "\(preset.windLevel) RPM",
                            selected: selected,
                            disabled: controlsDisabled,
                            accent: accent,
                            accentText: accentText
                        ) {
                            manager.send(.preset(preset))
                        }
                    }
                }
            } else if supportedMode == .expert {
                expertModeControls(status, disabled: controlsDisabled)
            }

            Rectangle().fill(ColorOSTheme.divider(scheme)).frame(height: 0.5)

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("长按按键快捷切换")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                    Text("长按开关在当前模式与目标模式间切换")
                        .font(.system(size: 10.5))
                        .foregroundStyle(ColorOSTheme.tertiaryInk(scheme))
                }
                Spacer()
                Picker("快捷切换", selection: Binding(
                    get: { B8XProtocol.Mode(rawValue: Int(status.quickSwitchModeRaw)) ?? .smart },
                    set: { newMode in
                        guard UInt8(newMode.rawValue) != status.quickSwitchModeRaw else { return }
                        manager.send(.quickSwitch(newMode))
                    }
                )) {
                    ForEach(B8XProtocol.Mode.allCases) { mode in
                        Text(mode.title).tag(mode)
                    }
                }
                .labelsHidden()
                .frame(width: 108)
                .disabled(manager.isBusy)
            }

            if supportedMode == .fixed {
                DisclosureGroup("精细调节（制冷档位 / 风速档位）", isExpanded: $manager.showFineTuning) {
                    VStack(spacing: 14) {
                        coldSliderSection(status, disabled: controlsDisabled)
                        Rectangle().fill(ColorOSTheme.divider(scheme)).frame(height: 0.5)
                        windSliderSection(status, disabled: controlsDisabled)
                    }
                    .padding(.top, 10)
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(ColorOSTheme.secondaryInk(scheme))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(cardSurface())
    }

    private func presetTile(
        icon: String,
        title: String,
        subtitle: String,
        selected: Bool,
        disabled: Bool,
        accent: Color,
        accentText: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(selected ? accentText : ColorOSTheme.secondaryInk(scheme))
                Text(title)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundStyle(selected ? accentText : ColorOSTheme.primaryInk(scheme))
                Text(subtitle)
                    .font(.system(size: 10.5))
                    .foregroundStyle(selected ? accentText.opacity(0.85) : ColorOSTheme.secondaryInk(scheme))
                    .monospacedDigit()
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(selected ? ColorOSTheme.tintFill(accent, scheme) : ColorOSTheme.subtleSurface(scheme))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(selected ? accent : Color.clear, lineWidth: 1.5)
            )
            .opacity(disabled && !selected ? 0.5 : 1.0)
        }
        .buttonStyle(.plain)
        .disabled(disabled)
    }

    private func expertModeControls(_ status: B8XProtocol.Status, disabled: Bool) -> some View {
        let curTemp = Int(status.groupByte)
        let roundedWind = Int((manager.draftWindLevel / Double(B8XProtocol.windStep)).rounded()) * B8XProtocol.windStep
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("目标温度")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                Spacer()
                stepCircleButton(systemName: "minus", disabled: disabled || curTemp <= B8XProtocol.expertMinTargetTemp) {
                    manager.send(.expertTargetTemp(max(B8XProtocol.expertMinTargetTemp, curTemp - 1)))
                }
                Text("\(curTemp) °C")
                    .font(.system(size: 14, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                    .frame(minWidth: 50)
                    .multilineTextAlignment(.center)
                stepCircleButton(systemName: "plus", disabled: disabled || curTemp >= B8XProtocol.expertMaxTargetTemp) {
                    manager.send(.expertTargetTemp(min(B8XProtocol.expertMaxTargetTemp, curTemp + 1)))
                }
            }

            Rectangle().fill(ColorOSTheme.divider(scheme)).frame(height: 0.5)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("风扇转速上限")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                    Spacer()
                    Text("\(roundedWind) RPM")
                        .font(.system(size: 13, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(controlAccentText)
                }
                HStack(spacing: 8) {
                    stepCircleButton(systemName: "minus", disabled: disabled || status.windLevel <= B8XProtocol.expertMinWindLevel) {
                        let next = max(B8XProtocol.expertMinWindLevel, status.windLevel - B8XProtocol.windStep)
                        manager.draftWindLevel = Double(next)
                        manager.send(.expertWindLimit(next))
                    }
                    ColorOSPillSlider(
                        value: $manager.draftWindLevel,
                        range: Double(B8XProtocol.expertMinWindLevel)...Double(B8XProtocol.expertMaxWindLevel),
                        step: Double(B8XProtocol.windStep),
                        tint: controlAccent,
                        disabled: disabled,
                        scheme: scheme,
                        onEditingChanged: { editing in
                            manager.isDraggingWind = editing
                            if !editing {
                                let target = min(B8XProtocol.expertMaxWindLevel, max(B8XProtocol.expertMinWindLevel, Int((manager.draftWindLevel / Double(B8XProtocol.windStep)).rounded()) * B8XProtocol.windStep))
                                if target != status.windLevel {
                                    manager.send(.expertWindLimit(target))
                                }
                            }
                        }
                    )
                    stepCircleButton(systemName: "plus", disabled: disabled || status.windLevel >= B8XProtocol.expertMaxWindLevel) {
                        let next = min(B8XProtocol.expertMaxWindLevel, status.windLevel + B8XProtocol.windStep)
                        manager.draftWindLevel = Double(next)
                        manager.send(.expertWindLimit(next))
                    }
                }
                HStack(spacing: 7) {
                    ForEach([("静音", 4000), ("标准", 4700), ("性能", 5500)], id: \.1) { label, rpm in
                        let active = status.windLevel == rpm
                        Button {
                            manager.draftWindLevel = Double(rpm)
                            manager.send(.expertWindLimit(rpm))
                        } label: {
                            Text(label)
                                .font(.system(size: 11.5, weight: active ? .semibold : .medium))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 5.5)
                                .background(
                                    Capsule().fill(active ? ColorOSTheme.tintFill(controlAccent, scheme) : ColorOSTheme.card(scheme))
                                )
                                .overlay(
                                    Capsule().strokeBorder(active ? controlAccent : Color.clear, lineWidth: 1.3)
                                )
                                .foregroundStyle(active ? controlAccentText : ColorOSTheme.secondaryInk(scheme))
                        }
                        .buttonStyle(.plain)
                        .disabled(disabled)
                    }
                }
            }
        }
        .padding(13)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(ColorOSTheme.subtleSurface(scheme))
        )
    }

    private func stepCircleButton(systemName: String, disabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 10.5, weight: .bold))
                .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                .frame(width: 26, height: 26)
                .background(Circle().fill(ColorOSTheme.card(scheme)))
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .opacity(disabled ? 0.42 : 1.0)
    }

    private func coldSliderSection(_ status: B8XProtocol.Status, disabled: Bool) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text("制冷档位")
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                Text("\(B8XProtocol.minColdLevel)–\(B8XProtocol.maxColdLevel)")
                    .font(.system(size: 10.5))
                    .foregroundStyle(ColorOSTheme.tertiaryInk(scheme))
                Spacer()
                Text("\(Int(manager.draftColdLevel.rounded()))")
                    .font(.system(size: 13, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(controlAccentText)
            }
            HStack(spacing: 8) {
                stepCircleButton(systemName: "minus", disabled: disabled || status.coldLevel <= B8XProtocol.minColdLevel) {
                    let next = max(B8XProtocol.minColdLevel, status.coldLevel - 1)
                    manager.draftColdLevel = Double(next)
                    manager.send(.cold(next))
                }
                ColorOSPillSlider(
                    value: $manager.draftColdLevel,
                    range: Double(B8XProtocol.minColdLevel)...Double(B8XProtocol.maxColdLevel),
                    step: 1,
                    tint: controlAccent,
                    disabled: disabled,
                    scheme: scheme,
                    onEditingChanged: { editing in
                        manager.isDraggingCold = editing
                        if !editing {
                            let target = Int(manager.draftColdLevel.rounded())
                            if target != status.coldLevel {
                                manager.send(.cold(target))
                            }
                        }
                    }
                )
                stepCircleButton(systemName: "plus", disabled: disabled || status.coldLevel >= B8XProtocol.maxColdLevel) {
                    let next = min(B8XProtocol.maxColdLevel, status.coldLevel + 1)
                    manager.draftColdLevel = Double(next)
                    manager.send(.cold(next))
                }
            }
        }
    }

    private func windSliderSection(_ status: B8XProtocol.Status, disabled: Bool) -> some View {
        let roundedWind = Int((manager.draftWindLevel / Double(B8XProtocol.windStep)).rounded()) * B8XProtocol.windStep
        return VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text("风速档位")
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                Text("\(B8XProtocol.minWindLevel)–\(B8XProtocol.maxWindLevel)")
                    .font(.system(size: 10.5))
                    .foregroundStyle(ColorOSTheme.tertiaryInk(scheme))
                Spacer()
                Text("\(roundedWind)")
                    .font(.system(size: 13, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(controlAccentText)
            }
            HStack(spacing: 8) {
                stepCircleButton(systemName: "minus", disabled: disabled || status.windLevel <= B8XProtocol.minWindLevel) {
                    let next = max(B8XProtocol.minWindLevel, status.windLevel - B8XProtocol.windStep)
                    manager.draftWindLevel = Double(next)
                    manager.send(.wind(next))
                }
                ColorOSPillSlider(
                    value: $manager.draftWindLevel,
                    range: Double(B8XProtocol.minWindLevel)...Double(B8XProtocol.maxWindLevel),
                    step: Double(B8XProtocol.windStep),
                    tint: controlAccent,
                    disabled: disabled,
                    scheme: scheme,
                    onEditingChanged: { editing in
                        manager.isDraggingWind = editing
                        if !editing {
                            let target = Int((manager.draftWindLevel / Double(B8XProtocol.windStep)).rounded()) * B8XProtocol.windStep
                            if target != status.windLevel {
                                manager.send(.wind(target))
                            }
                        }
                    }
                )
                stepCircleButton(systemName: "plus", disabled: disabled || status.windLevel >= B8XProtocol.maxWindLevel) {
                    let next = min(B8XProtocol.maxWindLevel, status.windLevel + B8XProtocol.windStep)
                    manager.draftWindLevel = Double(next)
                    manager.send(.wind(next))
                }
            }
        }
    }

    // MARK: - Lighting Card (Clean COUI 17 Outlined-Tint Mode Chips)

    private func lightingCard(_ status: B8XProtocol.Status) -> some View {
        let blue = controlAccent
        let blueText = controlAccentText

        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("RGB 灯效")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                    Text({
                        guard status.light else { return "已关闭" }
                        let ledName = B8XProtocol.LEDMode.displayName(forRaw: status.ledModeRaw)
                        if manager.syncLEDWithCoolingMode, let mode = status.mode {
                            return "\(ledName) · \(mode.title)记忆"
                        }
                        return ledName
                    }())
                        .font(.system(size: 11))
                        .foregroundStyle(ColorOSTheme.secondaryInk(scheme))
                }
                Spacer()
                ColorOSSwitch(
                    isOn: Binding(
                        get: { status.light },
                        set: { newValue in
                            guard newValue != status.light else { return }
                            manager.send(.light(newValue))
                        }
                    ),
                    tint: blue,
                    disabled: manager.isBusy,
                    scheme: scheme
                )
            }

            if status.light {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 74), spacing: 7)], spacing: 7) {
                    ForEach(B8XProtocol.LEDMode.allCases) { mode in
                        let selected = status.ledModeRaw == mode.rawValue
                        Button {
                            manager.send(.ledMode(mode))
                        } label: {
                            Text(mode.title)
                                .font(.system(size: 11.5, weight: selected ? .semibold : .medium))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 6.5)
                                .background(
                                    Capsule().fill(selected ? ColorOSTheme.tintFill(blue, scheme) : ColorOSTheme.subtleSurface(scheme))
                                )
                                .overlay(
                                    Capsule().strokeBorder(selected ? blue : Color.clear, lineWidth: 1.4)
                                )
                                .foregroundStyle(selected ? blueText : ColorOSTheme.primaryInk(scheme))
                        }
                        .buttonStyle(.plain)
                        .disabled(manager.isBusy)
                    }
                }

                if status.ledModeRaw == 0x0c {
                    Text("「变频旋转」随当前制冷功率自动变化，暂不支持手动调节速度与亮度。")
                        .font(.system(size: 11))
                        .foregroundStyle(ColorOSTheme.secondaryInk(scheme))
                } else if status.ledModeRaw == 0x12 {
                    Text("当前为定时倒计时灯效，取消定时或切换到其他灯效后可调节速度与亮度。")
                        .font(.system(size: 11))
                        .foregroundStyle(ColorOSTheme.secondaryInk(scheme))
                } else {
                    VStack(spacing: 12) {
                        if status.ledModeRaw != B8XProtocol.LEDMode.solid.rawValue {
                            HStack {
                                Text("速度")
                                    .font(.system(size: 12.5, weight: .medium))
                                    .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                                Spacer()
                                ColorOSSegmentedPill(
                                    items: B8XProtocol.LEDSpeed.allCases,
                                    selection: manager.displayedLEDSpeed(forMode: status.ledModeRaw),
                                    title: { $0.title },
                                    disabled: manager.isBusy,
                                    scheme: scheme
                                ) { newSpeed in
                                    manager.updateLEDStyle(speed: newSpeed.rawValue, brightness: nil)
                                }
                                .frame(maxWidth: 196)
                            }
                        }

                        VStack(alignment: .leading, spacing: 7) {
                            HStack {
                                Text("亮度")
                                    .font(.system(size: 12.5, weight: .medium))
                                    .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                                Spacer()
                                Text("\(Int(manager.draftBrightness.rounded()))%")
                                    .font(.system(size: 12.5, weight: .semibold))
                                    .foregroundStyle(blueText)
                                    .monospacedDigit()
                            }
                            ColorOSPillSlider(
                                value: $manager.draftBrightness,
                                range: 20...100,
                                step: 5,
                                tint: blue,
                                disabled: manager.isBusy,
                                scheme: scheme,
                                onEditingChanged: { editing in
                                    manager.isDraggingBrightness = editing
                                    if !editing {
                                        manager.updateLEDStyle(speed: nil, brightness: Int(manager.draftBrightness.rounded()))
                                    }
                                }
                            )
                        }
                    }
                }

                Rectangle().fill(ColorOSTheme.divider(scheme)).frame(height: 0.5)

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("随散热模式切换光效")
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                        Text("智能变频与固定功率各自记忆并自动切换对应灯效")
                            .font(.system(size: 10.5))
                            .foregroundStyle(ColorOSTheme.tertiaryInk(scheme))
                    }
                    Spacer()
                    ColorOSSwitch(
                        isOn: $manager.syncLEDWithCoolingMode,
                        tint: blue,
                        disabled: manager.isBusy,
                        compact: true,
                        scheme: scheme
                    )
                }

                Text("快速连按 2 次散热器开关可按顺序切换灯光模式。")
                    .font(.system(size: 10.5))
                    .foregroundStyle(ColorOSTheme.tertiaryInk(scheme))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(cardSurface())
        .onAppear {
            manager.ensureLEDConfigLoaded(forMode: status.ledModeRaw)
        }
    }

    // MARK: - Overclock & Automation Card

    private func overclockCard(_ status: B8XProtocol.Status) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("超频体验")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                    Text(status.isOverclock ? "最高功率输出 · 已关闭过冷保护 · 断开自动退出" : "需 30W+ PD 独立供电，断开蓝牙自动退出")
                        .font(.system(size: 11))
                        .foregroundStyle(status.isOverclock ? ColorOSTheme.orangeText(scheme) : ColorOSTheme.secondaryInk(scheme))
                }
                Spacer()
                if manager.pendingCommandLabel?.contains("超频") == true {
                    ProgressView().controlSize(.mini).padding(.trailing, 4)
                }
                ColorOSSwitch(
                    isOn: Binding(
                        get: { status.isOverclock },
                        set: { newValue in
                            guard newValue != status.isOverclock else { return }
                            manager.send(.overclock(newValue))
                        }
                    ),
                    tint: controlAccent,
                    disabled: manager.isBusy,
                    scheme: scheme
                )
            }

            Rectangle().fill(ColorOSTheme.divider(scheme)).frame(height: 0.5)

            toggleRow(
                title: "自动连接",
                subtitle: "启动或意外断开后自动重连上次 B8X（手动断开除外）",
                isOn: $manager.autoConnectEnabled
            )

            Rectangle().fill(ColorOSTheme.divider(scheme)).frame(height: 0.5)

            toggleRow(
                title: "极强模式下默认开启超频",
                subtitle: "仅「固定功率 · 极强」时连接或切换后自动开启",
                isOn: $manager.autoOverclockOnConnect
            )

            Rectangle().fill(ColorOSTheme.divider(scheme)).frame(height: 0.5)

            toggleRow(
                title: "开机静默启动",
                subtitle: "登录 macOS 后仅驻留菜单栏后台自动连接",
                isOn: $manager.launchAtLoginSilent
            )
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(cardSurface(accentTint: status.isOverclock ? ColorOSTheme.accentOrange(scheme) : nil))
    }

    private func toggleRow(title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                Text(subtitle)
                    .font(.system(size: 10.5))
                    .foregroundStyle(ColorOSTheme.tertiaryInk(scheme))
            }
            Spacer()
            ColorOSSwitch(
                isOn: isOn,
                tint: controlAccent,
                scheme: scheme
            )
        }
    }

    // MARK: - Protection & Auto-Off Timer Card

    private func protectionAndTimerCard(_ status: B8XProtocol.Status) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("过冷保护")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                    Text("空载长时间低温时自动断电防凝露")
                        .font(.system(size: 10.5))
                        .foregroundStyle(ColorOSTheme.tertiaryInk(scheme))
                }
                Spacer()
                ColorOSSwitch(
                    isOn: Binding(
                        get: { status.coldProtectionEnabled },
                        set: { newValue in
                            guard newValue != status.coldProtectionEnabled else { return }
                            manager.send(.coldProtection(newValue))
                        }
                    ),
                    tint: controlAccent,
                    disabled: manager.isBusy || status.isOverclock,
                    scheme: scheme
                )
            }

            Rectangle().fill(ColorOSTheme.divider(scheme)).frame(height: 0.5)

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("过热保护")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                    Text("风道堵塞时自动停机并红灯闪烁")
                        .font(.system(size: 10.5))
                        .foregroundStyle(ColorOSTheme.tertiaryInk(scheme))
                }
                Spacer()
                Text("硬件强制开启")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(controlAccentText)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 3.5)
                    .background(Capsule().fill(ColorOSTheme.tintFill(controlAccent, scheme)))
            }

            Rectangle().fill(ColorOSTheme.divider(scheme)).frame(height: 0.5)

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("定时关机")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                    Text("打开后会自动切换为定时灯效")
                        .font(.system(size: 10.5))
                        .foregroundStyle(ColorOSTheme.tertiaryInk(scheme))
                }
                Spacer()
                if status.isTimerActive {
                    Button {
                        manager.send(.timer(.init(isRepeat: false, enabled: false, hours: 0, minutes: 0)))
                    } label: {
                        Text("关闭定时")
                            .font(.system(size: 11.5, weight: .semibold))
                            .padding(.horizontal, 11)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(ColorOSTheme.tintFill(controlAccent, scheme)))
                            .foregroundStyle(controlAccentText)
                    }
                    .buttonStyle(.plain)
                    .disabled(manager.isBusy)
                }
            }

            HStack(spacing: 8) {
                Picker("模式", selection: $manager.draftTimerRepeat) {
                    Text("仅本次").tag(false)
                    Text("重复").tag(true)
                }
                .labelsHidden()
                .frame(width: 78)

                Stepper(value: $manager.draftTimerHours, in: 0...23) {
                    Text("\(manager.draftTimerHours) 时")
                        .font(.system(size: 12, weight: .medium))
                        .monospacedDigit()
                }
                Stepper(value: $manager.draftTimerMinutes, in: 0...59) {
                    Text("\(manager.draftTimerMinutes) 分")
                        .font(.system(size: 12, weight: .medium))
                        .monospacedDigit()
                }
                Spacer()
                Button {
                    let h = manager.draftTimerHours
                    let m = manager.draftTimerMinutes
                    let cfg = B8XProtocol.TimerConfig(
                        isRepeat: manager.draftTimerRepeat,
                        enabled: (h * 60 + m) > 0,
                        hours: h,
                        minutes: m
                    )
                    manager.send(.timer(cfg))
                } label: {
                    Text("应用")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 5.5)
                        .background(Capsule().fill(controlAccent))
                }
                .buttonStyle(.plain)
                .disabled(manager.isBusy || (manager.draftTimerHours == 0 && manager.draftTimerMinutes == 0))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(cardSurface())
    }

    private func formatRemaining(_ seconds: Int) -> String {
        let h = seconds / 3600
        let m = (seconds % 3600) / 60
        let s = seconds % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%02d:%02d", m, s)
    }

    // MARK: - Firmware & FAQ Card

    private func firmwareAndHelpCard(_ status: B8XProtocol.Status) -> some View {
        VStack(spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("固件版本")
                        .font(.system(size: 13.5, weight: .medium))
                        .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                    Text("升级固件请使用手机官方 App，以防变砖")
                        .font(.system(size: 10.5))
                        .foregroundStyle(ColorOSTheme.tertiaryInk(scheme))
                }
                Spacer()
                Text(manager.firmwareVersion ?? "读取中…")
                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                    .foregroundStyle(ColorOSTheme.secondaryInk(scheme))
            }
            Rectangle().fill(ColorOSTheme.divider(scheme)).frame(height: 0.5)
            Button {
                manager.showFAQSheet = true
            } label: {
                HStack {
                    Text("常见问题与按键说明")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(controlAccentText)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(ColorOSTheme.tertiaryInk(scheme))
                }
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(cardSurface())
    }

    // MARK: - Discovery & Waiting States

    private var waitingForFirstFrameCard: some View {
        VStack(spacing: 12) {
            ProgressView().controlSize(.regular)
            Text("正在等待 B8X 返回状态帧…")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(ColorOSTheme.primaryInk(scheme))
            Text("已建立连接并订阅 FFE4 通知通道")
                .font(.system(size: 11.5))
                .foregroundStyle(ColorOSTheme.secondaryInk(scheme))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 44)
        .background(cardSurface())
    }

    private var discoveryCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            ColorOSSectionLabel(title: "附近的蓝牙设备", scheme: scheme)
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("扫描结果")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                    Spacer()
                    HStack(spacing: 6) {
                        Text("显示全部")
                            .font(.system(size: 11.5))
                            .foregroundStyle(ColorOSTheme.secondaryInk(scheme))
                        ColorOSSwitch(isOn: $manager.showAllDevices, tint: controlAccent, compact: true, scheme: scheme)
                    }
                }

                if manager.displayedDevices.isEmpty {
                    VStack(spacing: 10) {
                        Circle()
                            .fill(ColorOSTheme.subtleSurface(scheme))
                            .frame(width: 56, height: 56)
                            .overlay(
                                Image(systemName: emptyStateSymbol)
                                    .font(.system(size: 22, weight: .medium))
                                    .foregroundStyle(ColorOSTheme.accentBlue(scheme))
                            )
                        Text(emptyStateTitle)
                            .font(.system(size: 14.5, weight: .semibold))
                            .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                        Text(emptyStateDetail)
                            .font(.system(size: 11.5))
                            .foregroundStyle(ColorOSTheme.secondaryInk(scheme))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 300)

                        if manager.hasHiddenDevices {
                            Button {
                                manager.showAllDevices = true
                            } label: {
                                Text("显示全部 \(manager.discoveredDevices.count) 个蓝牙设备")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(ColorOSTheme.blueText(scheme))
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 6)
                                    .background(Capsule().fill(ColorOSTheme.tintFill(ColorOSTheme.accentBlue(scheme), scheme)))
                            }
                            .buttonStyle(.plain)
                            .padding(.top, 4)
                        } else if canScan && manager.connectionState != .scanning {
                            Button {
                                manager.startScan()
                            } label: {
                                Text("重新扫描")
                                    .font(.system(size: 12.5, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 6.5)
                                    .background(Capsule().fill(ColorOSTheme.accentBlue(scheme)))
                            }
                            .buttonStyle(.plain)
                            .padding(.top, 4)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 26)
                } else {
                    VStack(spacing: 8) {
                        ForEach(manager.displayedDevices) { device in
                            deviceRow(device)
                        }
                    }
                }

                Rectangle().fill(ColorOSTheme.divider(scheme)).frame(height: 0.5)

                VStack(alignment: .leading, spacing: 10) {
                    toggleRow(
                        title: "自动连接",
                        subtitle: "启动后自动连接上次配对的 B8X",
                        isOn: $manager.autoConnectEnabled
                    )
                    toggleRow(
                        title: "极强时默认超频",
                        subtitle: "仅在「固定功率 · 极强」档位下自动启用超频",
                        isOn: $manager.autoOverclockOnConnect
                    )
                    if UserDefaults.standard.string(forKey: "lastConnectedB8XIdentifier") != nil && canScan {
                        Button {
                            manager.tryQuickReconnectLastDevice()
                        } label: {
                            Label("立即重连上次使用的 B8X", systemImage: "arrow.triangle.2.circlepath")
                                .font(.system(size: 12.5, weight: .medium))
                                .foregroundStyle(ColorOSTheme.blueText(scheme))
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 2)
                    }
                }
            }
            .padding(16)
            .background(cardSurface())
        }
    }

    private func deviceRow(_ device: DiscoveredDevice) -> some View {
        HStack(spacing: 11) {
            Circle()
                .fill(device.isLikelyB8X ? ColorOSTheme.tintFill(ColorOSTheme.accentBlue(scheme), scheme) : ColorOSTheme.card(scheme))
                .frame(width: 34, height: 34)
                .overlay(
                    Image(systemName: device.isLikelyB8X ? "snowflake" : "dot.radiowaves.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(device.isLikelyB8X ? ColorOSTheme.accentBlue(scheme) : ColorOSTheme.secondaryInk(scheme))
                )
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(device.name)
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                        .lineLimit(1)
                    if device.isLikelyB8X {
                        Text("匹配")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(ColorOSTheme.blueText(scheme))
                            .padding(.horizontal, 6.5)
                            .padding(.vertical, 1.5)
                            .background(Capsule().fill(ColorOSTheme.tintFill(ColorOSTheme.accentBlue(scheme), scheme)))
                    }
                }
                Text("\(device.rssi) dBm · \(device.id.uuidString.prefix(8))…")
                    .font(.system(size: 10.5, design: .monospaced))
                    .foregroundStyle(ColorOSTheme.tertiaryInk(scheme))
            }
            Spacer()
            Button {
                manager.connect(to: device)
            } label: {
                Text("连接")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 5.5)
                    .background(Capsule().fill(ColorOSTheme.accentBlue(scheme)))
            }
            .buttonStyle(.plain)
        }
        .padding(11)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(ColorOSTheme.subtleSurface(scheme))
        )
    }

    // MARK: - Shadowless Flat COUI 17 Card Surface

    private func cardSurface(accentTint: Color? = nil) -> some View {
        let radius: CGFloat = isMacStyle ? 16 : 22
        let fill: Color = isMacStyle ? Color(nsColor: .controlBackgroundColor) : ColorOSTheme.card(scheme)
        let strokeColor: Color = isMacStyle
            ? Color(nsColor: .separatorColor).opacity(0.45)
            : (accentTint != nil ? accentTint!.opacity(0.65) : Color.clear)
        let strokeWidth: CGFloat = isMacStyle ? 0.5 : (accentTint != nil ? 1.5 : 0)

        return RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(fill)
            .shadow(
                color: isMacStyle ? Color.black.opacity(scheme == .dark ? 0.22 : 0.045) : Color.clear,
                radius: isMacStyle ? 6 : 0,
                x: 0,
                y: isMacStyle ? 2 : 0
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(strokeColor, lineWidth: strokeWidth)
            )
    }

    private var emptyStateSymbol: String {
        switch manager.connectionState {
        case .bluetoothOff: return "bluetooth"
        case .bluetoothUnauthorized: return "lock.shield"
        case .bluetoothUnsupported: return "nosign"
        case .scanning: return "wave.3.right"
        default: return "magnifyingglass"
        }
    }

    private var emptyStateTitle: String {
        switch manager.connectionState {
        case .bluetoothOff: return "请先开启 Mac 蓝牙"
        case .bluetoothUnauthorized: return "需要蓝牙权限"
        case .bluetoothUnsupported: return "此设备不支持蓝牙低功耗"
        case .scanning: return "正在搜寻飞智 B8X…"
        default: return "暂未发现匹配设备"
        }
    }

    private var emptyStateDetail: String {
        switch manager.connectionState {
        case .bluetoothOff:
            return "在系统设置或控制中心开启蓝牙后会自动重新扫描。"
        case .bluetoothUnauthorized:
            return "请在「系统设置 → 隐私与安全性 → 蓝牙」中允许 飞智 B8X 访问蓝牙。"
        case .scanning:
            return "请给 B8X 通电，并确保它当前没有连接手机上的飞智游戏厅 App。"
        default:
            return "确认散热器已通电且未连接手机 App，点击「重新扫描」或打开「显示全部」手动选择。"
        }
    }
}

// MARK: - COUI 17 Outside-of-Card Section Header

struct ColorOSSectionLabel: View {
    let title: String
    var trailing: String? = nil
    var trailingColor: Color = .secondary
    let scheme: ColorScheme
    @Environment(\.visualStyle) private var visualStyle

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: visualStyle == .macOS ? 12 : 12.5, weight: visualStyle == .macOS ? .semibold : .medium))
                .foregroundStyle(visualStyle == .macOS ? Color(nsColor: .secondaryLabelColor) : ColorOSTheme.secondaryInk(scheme))
            Spacer()
            if let trailing {
                Text(trailing)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(trailingColor)
            }
        }
        .padding(.horizontal, visualStyle == .macOS ? 4 : 12)
    }
}

// MARK: - Authentic COUI 17 Switch (46 x 26 pill, white knob) / Native macOS Switch

struct ColorOSSwitch: View {
    @Binding var isOn: Bool
    let tint: Color
    var disabled: Bool = false
    var compact: Bool = false
    let scheme: ColorScheme
    @Environment(\.visualStyle) private var visualStyle

    var body: some View {
        if visualStyle == .macOS {
            Toggle("", isOn: $isOn)
                .toggleStyle(.switch)
                .labelsHidden()
                .controlSize(compact ? .small : .regular)
                .disabled(disabled)
        } else {
            let w: CGFloat = compact ? 36 : 44
            let h: CGFloat = compact ? 20 : 25
            let knob: CGFloat = compact ? 16 : 19
            let pad: CGFloat = (h - knob) / 2
            let travel: CGFloat = w - knob - pad * 2

            Button {
                guard !disabled else { return }
                withAnimation(.spring(response: 0.24, dampingFraction: 0.82)) {
                    isOn.toggle()
                }
            } label: {
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(isOn ? tint : ColorOSTheme.switchOff(scheme))
                        .frame(width: w, height: h)
                    Circle()
                        .fill(Color.white)
                        .frame(width: knob, height: knob)
                        .shadow(color: Color.black.opacity(0.18), radius: 2, x: 0, y: 1)
                        .offset(x: pad + (isOn ? travel : 0))
                }
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .disabled(disabled)
            .opacity(disabled ? 0.5 : 1.0)
        }
    }
}

// MARK: - Authentic COUI 17 Thick-Pill SeekBar / Native macOS Slider

struct ColorOSPillSlider: View {
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let tint: Color
    let disabled: Bool
    let scheme: ColorScheme
    let onEditingChanged: (Bool) -> Void
    @Environment(\.visualStyle) private var visualStyle

    @GestureState private var isDragging = false

    var body: some View {
        if visualStyle == .macOS {
            MacNativeSlider(
                value: $value,
                range: range,
                step: step,
                tint: tint,
                disabled: disabled,
                onEditingChanged: onEditingChanged
            )
            .frame(height: 26)
        } else {
            GeometryReader { geo in
            let trackH: CGFloat = isDragging ? 24 : 20
            let thumbSize: CGFloat = trackH - 6
            let w = max(trackH, geo.size.width)
            let span = max(0.0001, range.upperBound - range.lowerBound)
            let norm = min(1, max(0, (value - range.lowerBound) / span))
            let fillW = trackH + (w - trackH) * CGFloat(norm)

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(ColorOSTheme.trackBackground(scheme))
                    .frame(width: w, height: trackH)

                Capsule()
                    .fill(tint)
                    .frame(width: fillW, height: trackH)
                    .overlay(alignment: .trailing) {
                        Circle()
                            .fill(Color.white)
                            .frame(width: thumbSize, height: thumbSize)
                            .shadow(color: Color.black.opacity(0.20), radius: 2.5, x: 0, y: 1)
                            .padding(.trailing, 3)
                    }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .animation(.easeOut(duration: 0.14), value: isDragging)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .updating($isDragging) { _, state, _ in
                        if !disabled { state = true }
                    }
                    .onChanged { gesture in
                        guard !disabled else { return }
                        onEditingChanged(true)
                        let usable = max(1, w - trackH)
                        let rawNorm = min(1, max(0, (gesture.location.x - trackH / 2) / usable))
                        let rawVal = range.lowerBound + Double(rawNorm) * span
                        let snapped = step > 0
                            ? (rawVal / step).rounded() * step
                            : rawVal
                        value = min(range.upperBound, max(range.lowerBound, snapped))
                    }
                    .onEnded { _ in
                        guard !disabled else { return }
                        onEditingChanged(false)
                    }
            )
        }
        .frame(height: 26)
        .opacity(disabled ? 0.5 : 1.0)
        }
    }
}

// MARK: - macOS Liquid Glass Scroll Edge & Floating Tab Bar

struct MacScrollEdgeEffectModifier: ViewModifier {
    let isMacStyle: Bool
    let hasBottomBar: Bool

    func body(content: Content) -> some View {
        if isMacStyle {
            if #available(macOS 26.0, *) {
                if hasBottomBar {
                    content.scrollEdgeEffectStyle(.soft, for: [.top, .bottom])
                } else {
                    content.scrollEdgeEffectStyle(.soft, for: .top)
                }
            } else {
                content
            }
        } else {
            content
        }
    }
}

struct MacToolbarBackgroundModifier: ViewModifier {
    let isMacStyle: Bool

    func body(content: Content) -> some View {
        if isMacStyle {
            if #available(macOS 26.0, *) {
                content.toolbarBackgroundVisibility(.hidden, for: .windowToolbar)
            } else {
                content
            }
        } else {
            content
        }
    }
}

// MARK: - Official AppKit Liquid Glass Slider & SwiftUI Liquid Glass Tab Bar (macOS 26/27 Native APIs)

struct MacNativeSlider: NSViewRepresentable {
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let tint: Color
    let disabled: Bool
    let onEditingChanged: (Bool) -> Void
    @Environment(\.visualStyle) private var visualStyle

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSSlider {
        let slider = NSSlider(
            value: value,
            minValue: range.lowerBound,
            maxValue: range.upperBound,
            target: context.coordinator,
            action: #selector(Coordinator.sliderChanged(_:))
        )
        slider.isContinuous = true
        slider.numberOfTickMarks = 0
        slider.controlSize = .large
        slider.trackFillColor = visualStyle == .macOS ? NSColor.controlAccentColor : NSColor(tint)
        if #available(macOS 26.0, *) {
            slider.tintProminence = .primary
        }
        slider.isEnabled = !disabled
        return slider
    }

    func updateNSView(_ slider: NSSlider, context: Context) {
        context.coordinator.parent = self
        slider.minValue = range.lowerBound
        slider.maxValue = range.upperBound
        slider.isEnabled = !disabled
        slider.trackFillColor = visualStyle == .macOS ? NSColor.controlAccentColor : NSColor(tint)
        if !context.coordinator.isTracking && abs(slider.doubleValue - value) > 0.0001 {
            slider.doubleValue = value
        }
    }

    @MainActor
    final class Coordinator: NSObject {
        var parent: MacNativeSlider
        var isTracking = false

        init(_ parent: MacNativeSlider) {
            self.parent = parent
        }

        @objc func sliderChanged(_ sender: NSSlider) {
            let raw = sender.doubleValue
            let snapped = parent.step > 0 ? (raw / parent.step).rounded() * parent.step : raw
            let clamped = min(parent.range.upperBound, max(parent.range.lowerBound, snapped))
            parent.value = clamped

            let eventType = NSApp.currentEvent?.type
            let draggingNow = (eventType == .leftMouseDown || eventType == .leftMouseDragged)
            if draggingNow {
                if !isTracking {
                    isTracking = true
                    parent.onEditingChanged(true)
                }
            } else {
                isTracking = false
                parent.onEditingChanged(false)
            }
        }
    }
}

// MARK: - Authentic COUI 17 Floating Bottom Tab Bar (No Gray Blob, Dual-State Icons)

struct ColorOSFloatingTabBar: View {
    @Binding var selectedTab: AppTab
    let isOverclock: Bool
    let scheme: ColorScheme

    var body: some View {
        HStack(spacing: 2) {
            ForEach(AppTab.allCases) { tab in
                let active = selectedTab == tab
                let activeColor = (tab == .power && isOverclock)
                    ? ColorOSTheme.orangeText(scheme)
                    : ColorOSTheme.primaryInk(scheme)
                let inactiveColor = ColorOSTheme.tertiaryInk(scheme)
                Button {
                    if selectedTab != tab {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 2.5) {
                        Image(systemName: active ? filledSymbol(for: tab) : outlineSymbol(for: tab))
                            .font(.system(size: 16, weight: active ? .semibold : .regular))
                        Text(tab.title)
                            .font(.system(size: 10, weight: active ? .semibold : .medium))
                    }
                    .frame(maxWidth: .infinity, minHeight: 46)
                    .foregroundStyle(active ? activeColor : inactiveColor)
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .frame(maxWidth: 380, minHeight: 54)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(
                    Capsule().fill(
                        scheme == .dark
                            ? Color(red: 0.133, green: 0.133, blue: 0.133).opacity(0.76)
                            : Color.white.opacity(0.78)
                    )
                )
        )
        .overlay(
            Capsule()
                .strokeBorder(ColorOSTheme.floatingBorder(scheme), lineWidth: 1)
        )
        .shadow(color: ColorOSTheme.floatingShadow(scheme), radius: 16, x: 0, y: 6)
    }

    private func outlineSymbol(for tab: AppTab) -> String {
        switch tab {
        case .overview: return "house"
        case .power: return "bolt"
        case .lighting: return "lightbulb"
        case .settings: return "square.grid.2x2"
        }
    }

    private func filledSymbol(for tab: AppTab) -> String {
        switch tab {
        case .overview: return "house.fill"
        case .power: return "bolt.fill"
        case .lighting: return "lightbulb.fill"
        case .settings: return "square.grid.2x2.fill"
        }
    }
}

// MARK: - ColorOS 17 Light-Field Turbine Emblem (Matches New App Icon)

struct B8XTurbineAvatar: View {
    let isConnected: Bool
    let isOverclock: Bool
    let isScanning: Bool
    let rpm: Int
    let scheme: ColorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        // Strictly preserve: spin ONLY when connected AND device is actually spinning (rpm > 0)
        let isRunning = isConnected && rpm > 0
        let activeOC = isRunning && isOverclock
        let corePrimary: Color = activeOC
            ? ColorOSTheme.accentOrange(scheme)
            : (isConnected ? ColorOSTheme.accentBlue(scheme) : Color.gray.opacity(0.55))
        let coreLight: Color = activeOC
            ? Color(red: 1.0, green: 0.64, blue: 0.24)
            : (isConnected ? Color(red: 0.25, green: 0.68, blue: 1.0) : Color.gray.opacity(0.4))
        let shouldSpin = !reduceMotion && isRunning
        let revPerSec: Double = isRunning
            ? max(0.65, min(2.4, Double(rpm) / 3200.0))
            : 0.0

        ZStack {
            // Anodized pearl-silver outer cooler housing ring (matching Camera/Light-Field hardware style)
            Circle()
                .fill(
                    LinearGradient(
                        colors: scheme == .dark
                            ? [Color(white: 0.28), Color(white: 0.16)]
                            : [Color.white, Color(red: 0.88, green: 0.90, blue: 0.92)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: Color.black.opacity(scheme == .dark ? 0.35 : 0.12), radius: 6, x: 0, y: 3)

            // Inner ColorOS translucent azure / overclock chamber
            Circle()
                .fill(
                    LinearGradient(
                        colors: [corePrimary, coreLight],
                        startPoint: .bottomLeading,
                        endPoint: .topTrailing
                    )
                )
                .padding(5.5)

            // 7 frosted-white layered blades spinning with live RPM
            TimelineView(.animation(paused: !shouldSpin)) { timeline in
                let t = shouldSpin ? timeline.date.timeIntervalSinceReferenceDate : 0
                let spinAngle = (t * revPerSec * 2.0 * .pi).truncatingRemainder(dividingBy: 2.0 * .pi)
                Canvas { ctx, size in
                    let c = CGPoint(x: size.width / 2, y: size.height / 2)
                    let hubR = size.width * 0.115
                    let tipR = size.width * 0.33
                    for i in 0..<7 {
                        let angle = CGFloat(i) * (2.0 * .pi / 7.0) + 0.25 + CGFloat(spinAngle)
                        let transform = CGAffineTransform.identity
                            .translatedBy(x: c.x, y: c.y)
                            .rotated(by: angle)
                        var blade = Path()
                        blade.move(to: CGPoint(x: hubR * 0.72, y: -hubR * 0.22))
                        blade.addCurve(
                            to: CGPoint(x: tipR * 0.86, y: tipR * 0.42),
                            control1: CGPoint(x: tipR * 0.42, y: -tipR * 0.28),
                            control2: CGPoint(x: tipR * 0.92, y: -tipR * 0.02)
                        )
                        blade.addCurve(
                            to: CGPoint(x: hubR * 0.48, y: hubR * 0.58),
                            control1: CGPoint(x: tipR * 0.70, y: tipR * 0.62),
                            control2: CGPoint(x: tipR * 0.34, y: tipR * 0.30)
                        )
                        blade.closeSubpath()
                        blade = blade.applying(transform)
                        ctx.fill(blade, with: .color(.white.opacity(i % 2 == 0 ? 0.94 : 0.72)))
                    }
                }
            }

            // Crisp pearl center hub (stationary)
            Circle()
                .fill(Color.white)
                .frame(width: 14.5, height: 14.5)
                .shadow(color: Color.black.opacity(0.16), radius: 2, x: 0, y: 1)

            // Precision downward triangle mark
            Circle()
                .fill(corePrimary)
                .frame(width: 6, height: 6)
        }
    }
}

// MARK: - Authentic COUI 17 Full-Capsule Segmented Control (Primary Ink Active)

struct ColorOSSegmentedPill<Item: Identifiable & Equatable & Hashable>: View {
    let items: [Item]
    let selection: Item
    let title: (Item) -> String
    let disabled: Bool
    let scheme: ColorScheme
    let onSelect: (Item) -> Void
    @Environment(\.visualStyle) private var visualStyle

    var body: some View {
        if visualStyle == .macOS {
            Picker("", selection: Binding(
                get: { selection },
                set: { newValue in
                    if newValue != selection {
                        onSelect(newValue)
                    }
                }
            )) {
                ForEach(items) { item in
                    Text(title(item)).tag(item)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .disabled(disabled)
        } else {
            HStack(spacing: 2) {
                ForEach(items) { item in
                    let isSelected = item == selection
                    Button {
                        if !isSelected {
                            onSelect(item)
                        }
                    } label: {
                        Text(title(item))
                            .font(.system(size: 12.5, weight: isSelected ? .semibold : .medium))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                            .background(
                                Group {
                                    if isSelected {
                                        Capsule()
                                            .fill(ColorOSTheme.segActive(scheme))
                                            .shadow(color: Color.black.opacity(scheme == .dark ? 0.25 : 0.08), radius: 3, x: 0, y: 1)
                                    } else {
                                        Capsule().fill(Color.clear)
                                    }
                                }
                            )
                            .foregroundStyle(isSelected ? ColorOSTheme.primaryInk(scheme) : ColorOSTheme.secondaryInk(scheme))
                    }
                    .buttonStyle(.plain)
                    .disabled(disabled)
                }
            }
            .padding(3)
            .background(Capsule().fill(ColorOSTheme.segTrack(scheme)))
            .opacity(disabled ? 0.55 : 1.0)
        }
    }
}

// MARK: - Temperature Sparkline (Flat COUI 17 Area Fill)

struct TemperatureSparkline: View {
    let points: [TelemetryPoint]
    let scheme: ColorScheme

    var body: some View {
        let coldColor = ColorOSTheme.accentBlue(scheme)
        let hotColor = ColorOSTheme.accentOrange(scheme)

        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let coldVals = points.map(\.coldTemp)
            let hotVals = points.map { Double($0.hotTemp) }
            let allVals = coldVals + hotVals
            let minV = (allVals.min() ?? 0) - 2
            let maxV = max(minV + 4, (allVals.max() ?? 40) + 2)
            let range = maxV - minV

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(ColorOSTheme.subtleSurface(scheme))

                areaPath(values: coldVals, width: w, height: h, minV: minV, range: range)
                    .fill(
                        LinearGradient(
                            colors: [coldColor.opacity(0.20), coldColor.opacity(0.0)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                sparkPath(values: hotVals, width: w, height: h, minV: minV, range: range)
                    .stroke(hotColor.opacity(0.90), style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round))

                sparkPath(values: coldVals, width: w, height: h, minV: minV, range: range)
                    .stroke(coldColor, style: StrokeStyle(lineWidth: 2.1, lineCap: .round, lineJoin: .round))

                HStack(spacing: 10) {
                    legendDot(color: coldColor, label: "冷面")
                    legendDot(color: hotColor, label: "热面")
                    Spacer()
                    Text("\(points.count) 点")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(ColorOSTheme.tertiaryInk(scheme))
                }
                .padding(.horizontal, 11)
                .padding(.top, 6)
            }
        }
    }

    private func sparkPath(values: [Double], width: CGFloat, height: CGFloat, minV: Double, range: Double) -> Path {
        var path = Path()
        guard values.count >= 2 else { return path }
        let topPad: CGFloat = 22
        let bottomPad: CGFloat = 8
        let usableH = max(1, height - topPad - bottomPad)
        let usableW = max(1, width - 22)
        let stepX = usableW / CGFloat(values.count - 1)
        for (i, val) in values.enumerated() {
            let x = 11 + CGFloat(i) * stepX
            let ratio = CGFloat((val - minV) / range)
            let y = topPad + (1 - ratio) * usableH
            if i == 0 { path.move(to: CGPoint(x: x, y: y)) }
            else { path.addLine(to: CGPoint(x: x, y: y)) }
        }
        return path
    }

    private func areaPath(values: [Double], width: CGFloat, height: CGFloat, minV: Double, range: Double) -> Path {
        var path = sparkPath(values: values, width: width, height: height, minV: minV, range: range)
        guard values.count >= 2 else { return path }
        let bottomY = height - 4
        path.addLine(to: CGPoint(x: width - 11, y: bottomY))
        path.addLine(to: CGPoint(x: 11, y: bottomY))
        path.closeSubpath()
        return path
    }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 6, height: 6)
            Text(label).font(.system(size: 10, weight: .medium)).foregroundStyle(ColorOSTheme.secondaryInk(scheme))
        }
    }
}

// MARK: - FAQ Sheet

struct FAQSheetView: View {
    @ObservedObject var manager: B8XBluetoothManager
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("B8X 常见问题与按键说明")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                Spacer()
                Button {
                    manager.showFAQSheet = false
                } label: {
                    Text("完成")
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 15)
                        .padding(.vertical, 5.5)
                        .background(Capsule().fill(ColorOSTheme.accentBlue(scheme)))
                }
                .buttonStyle(.plain)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    faqRow(title: "供电要求", body: "达到 30W 满载或开启「超频体验」请使用支持 PD 30W+ 的独立充电头与原装线，普通 USB 口供电不足会限制功率。")
                    faqRow(title: "实体按键快捷操作", body: "• 短按：开关机\n• 长按：在当前散热模式与「快捷切换」目标模式间切换\n• 快速连按 2 次：按顺序切换灯光模式")
                    faqRow(title: "智能变频 vs 专家模式", body: "• 智能变频：一键选择「静音 / 极寒」，固件自动控温\n• 专家模式：精细调节「目标温度」与「风扇转速上限」（静音 / 标准 / 性能）")
                    faqRow(title: "过冷保护说明", body: "固定功率空载长时间处于低温时可能产生冷凝水，开启过冷保护后会自动断电。断电后轻按电源键即可重新开机。")
                    faqRow(title: "过热保护说明", body: "进/出风口（正面金属网孔）堵塞时，散热器会自动停止工作并红灯闪烁示警（硬件强制开启，不支持关闭）。确认风道通畅后轻按电源键开机。")
                    faqRow(title: "关于固件升级", body: "本工具仅安全读取固件版本（当前：\(manager.firmwareVersion ?? "未连接")），不提供非官方自写固件或刷写功能，以防变砖及破坏硬件温控保护。")

                    VStack(alignment: .leading, spacing: 8) {
                        Text("界面风格")
                            .font(.system(size: 13.5, weight: .semibold))
                            .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                        Text("选定后平时可在顶部菜单栏「视图 → 界面风格」随时切换")
                            .font(.system(size: 11))
                            .foregroundStyle(ColorOSTheme.secondaryInk(scheme))
                        Picker("界面风格", selection: $manager.visualStyle) {
                            ForEach(AppVisualStyle.allCases) { style in
                                Text(style.title).tag(style)
                            }
                        }
                        .pickerStyle(.segmented)
                        .labelsHidden()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(13)
                    .background(
                        RoundedRectangle(cornerRadius: manager.visualStyle == .macOS ? 12 : 16, style: .continuous)
                            .fill(manager.visualStyle == .macOS ? Color(nsColor: .controlBackgroundColor) : ColorOSTheme.card(scheme))
                    )
                }
                .padding(.vertical, 2)
            }
        }
        .padding(18)
        .frame(width: 410, height: 470)
        .background(manager.visualStyle == .macOS ? Color(nsColor: .windowBackgroundColor) : ColorOSTheme.canvas(scheme))
        .environment(\.visualStyle, manager.visualStyle)
    }

    private func faqRow(title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 13.5, weight: .semibold))
                .foregroundStyle(ColorOSTheme.primaryInk(scheme))
            Text(body)
                .font(.system(size: 11.5))
                .foregroundStyle(ColorOSTheme.secondaryInk(scheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(13)
        .background(
            RoundedRectangle(cornerRadius: manager.visualStyle == .macOS ? 12 : 16, style: .continuous)
                .fill(manager.visualStyle == .macOS ? Color(nsColor: .controlBackgroundColor) : ColorOSTheme.card(scheme))
        )
    }
}

// MARK: - Menu Bar Popover

struct MenuBarPopoverView: View {
    @ObservedObject var manager: B8XBluetoothManager
    @Environment(\.openWindow) private var openWindow
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                B8XTurbineAvatar(
                    isConnected: manager.connectionState.isConnected,
                    isOverclock: manager.status?.isOverclock == true,
                    isScanning: manager.connectionState == .scanning,
                    rpm: manager.status?.rpm ?? 0,
                    scheme: scheme
                )
                .frame(width: 30, height: 30)
                Text("飞智 B8X")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                Spacer()
                Text(manager.connectionState.isConnected ? (manager.status?.isOverclock == true ? "超频" : "已连接") : manager.connectionState.label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(manager.connectionState.isConnected ? (manager.status?.isOverclock == true ? ColorOSTheme.orangeText(scheme) : ColorOSTheme.greenText(scheme)) : ColorOSTheme.secondaryInk(scheme))
            }

            if let status = manager.status, manager.connectionState.isConnected {
                HStack(spacing: 7) {
                    miniReadout("冷面", String(format: "%.1f°C", status.coldTemperature), status.isOverclock ? ColorOSTheme.orangeText(scheme) : ColorOSTheme.blueText(scheme))
                    miniReadout("热面", "\(status.hotTemperature)°C", ColorOSTheme.orangeText(scheme))
                    miniReadout("转速", "\(status.rpm)", ColorOSTheme.primaryInk(scheme))
                }

                if status.mode == .smart {
                    HStack(spacing: 6) {
                        ForEach(B8XProtocol.SmartPreset.allCases) { preset in
                            menuPresetButton(preset.title, active: status.smartPreset == preset, disabled: manager.isBusy) {
                                manager.send(.smartPreset(preset))
                            }
                        }
                    }
                } else {
                    HStack(spacing: 6) {
                        ForEach(B8XProtocol.CoolingPreset.allCases) { preset in
                            menuPresetButton(preset.title, active: status.preset == preset, disabled: manager.isBusy) {
                                manager.send(.preset(preset))
                            }
                        }
                    }
                }

                Rectangle().fill(ColorOSTheme.divider(scheme)).frame(height: 0.5)

                Button {
                    manager.send(.light(!status.light))
                } label: {
                    Label(status.light ? "关闭灯效" : "开启灯效", systemImage: status.light ? "lightbulb.fill" : "lightbulb")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .disabled(manager.isBusy)

                Button {
                    manager.send(.overclock(!status.isOverclock))
                } label: {
                    Label(status.isOverclock ? "关闭超频体验" : "开启超频体验", systemImage: status.isOverclock ? "flame.fill" : "flame")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .disabled(manager.isBusy)

                Button {
                    manager.disconnect(userInitiated: true)
                } label: {
                    Label("断开释放蓝牙", systemImage: "eject")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                Rectangle().fill(ColorOSTheme.divider(scheme)).frame(height: 0.5)
                HStack {
                    Text("自动连接 B8X")
                        .font(.system(size: 12))
                        .foregroundStyle(ColorOSTheme.primaryInk(scheme))
                    Spacer()
                    ColorOSSwitch(isOn: $manager.autoConnectEnabled, tint: ColorOSTheme.accentBlue(scheme), compact: true, scheme: scheme)
                }
                Button {
                    manager.startScan()
                    NSApp.setActivationPolicy(.regular)
                    NSApp.activate(ignoringOtherApps: true)
                    openWindow(id: "main")
                } label: {
                    Label("扫描并连接 B8X", systemImage: "antenna.radiowaves.left.and.right")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }

            Rectangle().fill(ColorOSTheme.divider(scheme)).frame(height: 0.5)

            Button("打开主窗口") {
                NSApp.setActivationPolicy(.regular)
                NSApp.activate(ignoringOtherApps: true)
                openWindow(id: "main")
            }
            Button("退出") {
                manager.disconnect(userInitiated: true)
                NSApp.terminate(nil)
            }
        }
        .padding(14)
        .frame(width: 262)
        .background(manager.visualStyle == .macOS ? Color(nsColor: .windowBackgroundColor) : ColorOSTheme.canvas(scheme))
        .environment(\.visualStyle, manager.visualStyle)
    }

    private func miniReadout(_ title: String, _ value: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.system(size: 10)).foregroundStyle(ColorOSTheme.secondaryInk(scheme))
            Text(value)
                .font(.system(size: 14.5, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 9)
        .padding(.vertical, 7)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(ColorOSTheme.card(scheme)))
    }

    private func menuPresetButton(_ title: String, active: Bool, disabled: Bool, action: @escaping () -> Void) -> some View {
        let blue = ColorOSTheme.accentBlue(scheme)
        return Button(action: action) {
            Text(title)
                .font(.system(size: 11.5, weight: active ? .semibold : .medium))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 5.5)
                .background(
                    Capsule().fill(active ? ColorOSTheme.tintFill(blue, scheme) : ColorOSTheme.card(scheme))
                )
                .overlay(
                    Capsule().strokeBorder(active ? blue : Color.clear, lineWidth: 1.3)
                )
                .foregroundStyle(active ? ColorOSTheme.blueText(scheme) : ColorOSTheme.primaryInk(scheme))
        }
        .buttonStyle(.plain)
        .disabled(disabled)
    }
}
