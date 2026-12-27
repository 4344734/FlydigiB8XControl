import Foundation
import CoreBluetooth
import Combine

struct DiscoveredDevice: Identifiable, Equatable {
    let id: UUID
    let name: String
    let rssi: Int
    let isLikelyB8X: Bool
    let lastSeen: Date
}

struct TelemetryPoint: Identifiable, Equatable {
    let id = UUID()
    let timestamp: Date
    let coldTemp: Double
    let hotTemp: Int
    let rpm: Int
}

enum AppVisualStyle: String, CaseIterable, Identifiable {
    case macOS
    case colorOS

    var id: String { rawValue }

    var title: String {
        switch self {
        case .macOS: return "macOS 原生"
        case .colorOS: return "ColorOS 17"
        }
    }
}

enum AppTab: String, CaseIterable, Identifiable {
    case overview
    case power
    case lighting
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .overview: return "总览"
        case .power: return "功率"
        case .lighting: return "灯光"
        case .settings: return "保护"
        }
    }

    var symbol: String {
        switch self {
        case .overview: return "snowflake"
        case .power: return "bolt.fill"
        case .lighting: return "lightbulb.fill"
        case .settings: return "shield.checkered"
        }
    }
}

@MainActor
final class B8XBluetoothManager: NSObject, ObservableObject {
    enum ConnectionState: Equatable {
        case initializing
        case bluetoothOff
        case bluetoothUnauthorized
        case bluetoothUnsupported
        case disconnected
        case scanning
        case connecting(String)
        case discoveringServices(String)
        case connected(String)

        var label: String {
            switch self {
            case .initializing: return "正在初始化蓝牙…"
            case .bluetoothOff: return "系统蓝牙未开启"
            case .bluetoothUnauthorized: return "未授予蓝牙权限"
            case .bluetoothUnsupported: return "此设备不支持 BLE 蓝牙"
            case .disconnected: return "未连接"
            case .scanning: return "正在扫描…"
            case .connecting: return "正在连接…"
            case .discoveringServices: return "正在读取服务…"
            case .connected: return "已连接"
            }
        }

        var isConnected: Bool {
            if case .connected = self { return true }
            return false
        }

        var isBusyConnecting: Bool {
            switch self {
            case .connecting, .discoveringServices: return true
            default: return false
            }
        }
    }

    enum TransactionError: LocalizedError {
        case notConnected
        case timeout(String)
        case writeFailed(String)

        var errorDescription: String? {
            switch self {
            case .notConnected: return "尚未连接 B8X"
            case .timeout(let msg): return msg
            case .writeFailed(let msg): return msg
            }
        }
    }

    @Published var connectionState: ConnectionState = .initializing
    @Published var discoveredDevices: [DiscoveredDevice] = []
    @Published var showAllDevices = false
    @Published var status: B8XProtocol.Status?
    @Published var firmwareVersion: String?
    @Published var ledConfig: B8XProtocol.LEDConfig?
    @Published var timerConfig: B8XProtocol.TimerConfig?
    @Published var history: [TelemetryPoint] = []
    @Published var lastUpdated: Date?
    @Published var connectedDeviceName: String?
    @Published var connectedRSSI: Int?
    @Published var pendingCommandLabel: String?
    @Published var feedbackMessage: String?
    @Published var feedbackIsError = false
    @Published var draftColdLevel: Double = Double(B8XProtocol.minColdLevel)
    var isDraggingCold = false
    @Published var draftWindLevel: Double = Double(B8XProtocol.minWindLevel)
    var isDraggingWind = false
    @Published var draftBrightness: Double = 100
    var isDraggingBrightness = false
    @Published var showFineTuning = false
    @Published var showFAQSheet = false
    @Published var selectedTab: AppTab = .overview
    @Published var draftTimerRepeat = false
    @Published var draftTimerHours = 0
    @Published var draftTimerMinutes = 30
    @Published var autoConnectEnabled: Bool = UserDefaults.standard.object(forKey: "autoConnectEnabled") as? Bool ?? true {
        didSet {
            UserDefaults.standard.set(autoConnectEnabled, forKey: "autoConnectEnabled")
            if autoConnectEnabled {
                userRequestedDisconnect = false
                if central.state == .poweredOn && !connectionState.isConnected && !connectionState.isBusyConnecting {
                    scheduleAutoReconnect(after: 0.2)
                }
            } else {
                cancelAutoReconnect()
            }
        }
    }
    @Published var isWaitingToAutoReconnect = false
    @Published var autoOverclockOnConnect: Bool = UserDefaults.standard.bool(forKey: "autoOverclockOnConnect") {
        didSet {
            UserDefaults.standard.set(autoOverclockOnConnect, forKey: "autoOverclockOnConnect")
            if autoOverclockOnConnect {
                userManuallyDisabledOverclockForSession = false
                Task { @MainActor [weak self] in
                    await self?.maybeRunAutoOverclock()
                }
            }
        }
    }
    @Published var syncLEDWithCoolingMode: Bool = UserDefaults.standard.object(forKey: "syncLEDWithCoolingMode") as? Bool ?? true {
        didSet {
            UserDefaults.standard.set(syncLEDWithCoolingMode, forKey: "syncLEDWithCoolingMode")
        }
    }
    @Published private(set) var perModeLEDModes: [Int: UInt8] = {
        guard let stored = UserDefaults.standard.dictionary(forKey: "perModeLEDModes") as? [String: Int] else {
            return [:]
        }
        var result: [Int: UInt8] = [:]
        for (k, v) in stored {
            if let modeRaw = Int(k), let ledRaw = UInt8(exactly: v), B8XProtocol.LEDMode(rawValue: ledRaw) != nil {
                result[modeRaw] = ledRaw
            }
        }
        return result
    }()
    @Published private(set) var perModeLEDSpeeds: [UInt8: UInt8] = {
        guard let stored = UserDefaults.standard.dictionary(forKey: "perModeLEDSpeeds") as? [String: Int] else {
            return [:]
        }
        var result: [UInt8: UInt8] = [:]
        for (k, v) in stored {
            if let modeRaw = UInt8(k), let speedRaw = UInt8(exactly: v), speedRaw != 0 {
                result[modeRaw] = speedRaw
            }
        }
        return result
    }()
    @Published var visualStyle: AppVisualStyle = AppVisualStyle(rawValue: UserDefaults.standard.string(forKey: "appVisualStyle") ?? "") ?? .macOS {
        didSet {
            UserDefaults.standard.set(visualStyle.rawValue, forKey: "appVisualStyle")
        }
    }
    @Published var launchAtLoginSilent: Bool = LaunchAgentHelper.isEnabled {
        didSet {
            if launchAtLoginSilent != LaunchAgentHelper.isEnabled {
                let ok = LaunchAgentHelper.setEnabled(launchAtLoginSilent)
                if !ok {
                    launchAtLoginSilent = LaunchAgentHelper.isEnabled
                    showFeedback("设置开机静默启动失败", isError: true)
                }
            }
        }
    }
    @Published var autoPollEnabled = true {
        didSet {
            if autoPollEnabled && connectionState.isConnected {
                startPollingLoop()
            } else {
                stopPollingLoop()
            }
        }
    }

    var displayedDevices: [DiscoveredDevice] {
        let filtered = showAllDevices ? discoveredDevices : discoveredDevices.filter(\.isLikelyB8X)
        return filtered.sorted { lhs, rhs in
            if lhs.isLikelyB8X != rhs.isLikelyB8X {
                return lhs.isLikelyB8X && !rhs.isLikelyB8X
            }
            return lhs.rssi > rhs.rssi
        }
    }

    var hasHiddenDevices: Bool {
        !showAllDevices && discoveredDevices.contains { !$0.isLikelyB8X }
    }

    var isBusy: Bool {
        pendingCommandLabel != nil
    }

    private let serviceUUID = CBUUID(string: B8XProtocol.serviceUUIDString)
    private let writeUUID = CBUUID(string: B8XProtocol.writeUUIDString)
    private let notifyUUID = CBUUID(string: B8XProtocol.notifyUUIDString)
    private let lastDeviceKey = "lastConnectedB8XIdentifier"

    private var central: CBCentralManager!
    private var peripherals: [UUID: CBPeripheral] = [:]
    private var activePeripheral: CBPeripheral?
    private var writeCharacteristic: CBCharacteristic?
    private var notifyCharacteristic: CBCharacteristic?

    private var statusWaiters: [UUID: CheckedContinuation<B8XProtocol.Status, Error>] = [:]
    private var ledConfigWaiters: [UUID: CheckedContinuation<B8XProtocol.LEDConfig, Error>] = [:]
    private var writeWaiter: (id: UUID, continuation: CheckedContinuation<Void, Error>)?
    private var scanTimer: Timer?
    private var reconnectTimer: Timer?
    private var pollTask: Task<Void, Never>?
    private var isTransactionRunning = false
    private var userRequestedDisconnect = false
    private var didAttemptAutoOverclockForSession = false
    private var userManuallyDisabledOverclockForSession = false
    private var wasVerifiedB8XSession = false
    private var rssiTimer: Timer?

    private var savedLastDeviceUUID: UUID? {
        guard let raw = UserDefaults.standard.string(forKey: lastDeviceKey) else { return nil }
        return UUID(uuidString: raw)
    }

    override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: .main)
    }

    // MARK: - Public Actions

    func startScan(silent: Bool = false) {
        if !silent {
            clearFeedback()
            userRequestedDisconnect = false
            cancelAutoReconnect()
        }
        guard central.state == .poweredOn else {
            updateStateForCentral(central.state)
            return
        }
        guard !connectionState.isBusyConnecting else { return }

        if activePeripheral != nil {
            disconnect(userInitiated: true)
        }

        discoveredDevices.removeAll()
        peripherals.removeAll()
        connectionState = .scanning
        central.scanForPeripherals(withServices: nil, options: [
            CBCentralManagerScanOptionAllowDuplicatesKey: false
        ])

        scanTimer?.invalidate()
        scanTimer = Timer.scheduledTimer(withTimeInterval: 10, repeats: false) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, case .scanning = self.connectionState else { return }
                self.central.stopScan()
                self.connectionState = .disconnected
                if self.autoConnectEnabled && !self.userRequestedDisconnect {
                    self.scheduleAutoReconnect(after: 4.0)
                } else if !silent && self.displayedDevices.isEmpty {
                    self.showFeedback("未发现 B8X，请确认散热器已通电且未被手机 App 占用；也可展开显示全部蓝牙设备", isError: false)
                }
            }
        }
    }

    func stopScan() {
        scanTimer?.invalidate()
        scanTimer = nil
        if central.state == .poweredOn {
            central.stopScan()
        }
        if case .scanning = connectionState {
            connectionState = .disconnected
        }
    }

    private func scheduleAutoReconnect(after delay: TimeInterval) {
        reconnectTimer?.invalidate()
        guard autoConnectEnabled, !userRequestedDisconnect, central.state == .poweredOn else {
            isWaitingToAutoReconnect = false
            return
        }
        guard !connectionState.isConnected, !connectionState.isBusyConnecting else {
            isWaitingToAutoReconnect = false
            return
        }
        isWaitingToAutoReconnect = true
        reconnectTimer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.reconnectTimer = nil
                guard self.autoConnectEnabled,
                      !self.userRequestedDisconnect,
                      self.central.state == .poweredOn,
                      !self.connectionState.isConnected,
                      !self.connectionState.isBusyConnecting else {
                    self.isWaitingToAutoReconnect = false
                    return
                }
                self.startScan(silent: true)
            }
        }
    }

    private func cancelAutoReconnect() {
        reconnectTimer?.invalidate()
        reconnectTimer = nil
        isWaitingToAutoReconnect = false
    }

    func connect(to device: DiscoveredDevice) {
        guard let peripheral = peripherals[device.id] else {
            showFeedback("设备已不在扫描列表中，请重新扫描", isError: true)
            return
        }
        clearFeedback()
        userRequestedDisconnect = false
        cancelAutoReconnect()
        stopScan()

        activePeripheral = peripheral
        peripheral.delegate = self
        connectedDeviceName = device.name
        connectedRSSI = device.rssi
        connectionState = .connecting(device.name)
        central.connect(peripheral, options: nil)
    }

    func disconnect(userInitiated: Bool = true) {
        if userInitiated {
            userRequestedDisconnect = true
            cancelAutoReconnect()
        }
        stopScan()
        stopPollingLoop()
        rssiTimer?.invalidate()
        rssiTimer = nil

        failAllWaiters(with: TransactionError.notConnected)
        isTransactionRunning = false
        pendingCommandLabel = nil

        if let peripheral = activePeripheral {
            if let notifyChar = notifyCharacteristic, notifyChar.isNotifying {
                peripheral.setNotifyValue(false, for: notifyChar)
            }
            central.cancelPeripheralConnection(peripheral)
        }

        activePeripheral = nil
        writeCharacteristic = nil
        notifyCharacteristic = nil
        connectedDeviceName = nil
        connectedRSSI = nil
        status = nil
        firmwareVersion = nil
        ledConfig = nil
        timerConfig = nil
        history.removeAll()
        lastUpdated = nil
        didAttemptAutoOverclockForSession = false
        userManuallyDisabledOverclockForSession = false
        wasVerifiedB8XSession = false

        if central.state == .poweredOn {
            connectionState = .disconnected
        }
        if userInitiated {
            showFeedback("已断开并释放蓝牙，现在可以在手机官方 App 中连接 B8X", isError: false)
        }
    }

    func refreshNow() {
        guard connectionState.isConnected else { return }
        Task {
            await performRefresh(showErrors: true)
        }
    }

    func queryExtras() {
        guard connectionState.isConnected, !isTransactionRunning else { return }
        Task {
            await performExtrasQuery()
        }
    }

    func send(_ command: B8XProtocol.Command) {
        guard connectionState.isConnected else {
            showFeedback("请先连接 B8X", isError: true)
            return
        }
        guard !isTransactionRunning else {
            showFeedback("上一条指令正在等待设备确认，请稍候", isError: false)
            return
        }
        Task {
            await performCommand(command)
        }
    }

    func updateLEDStyle(speed: UInt8? = nil, brightness: Int? = nil) {
        guard connectionState.isConnected else { return }
        guard !isTransactionRunning else {
            showFeedback("上一条指令正在处理，请稍候", isError: false)
            return
        }
        Task {
            isTransactionRunning = true
            pendingCommandLabel = "更新灯效参数"
            defer {
                isTransactionRunning = false
                pendingCommandLabel = nil
            }
            let targetMode = status?.ledModeRaw ?? ledConfig?.modeRaw ?? 0x10
            do {
                let currentLED: B8XProtocol.LEDConfig
                if let cached = ledConfig, cached.modeRaw == targetMode {
                    currentLED = cached
                } else {
                    currentLED = try await fetchLEDConfig(mode: targetMode, timeout: 4.0)
                }
                let newSpeed = speed ?? currentLED.speedRaw
                let fallbackBri = currentLED.brightness == 0 ? 100 : currentLED.brightness
                let newBri = brightness ?? fallbackBri
                let packet = try B8XProtocol.ledStyleCommand(
                    mode: currentLED.modeRaw,
                    speed: newSpeed,
                    brightness: newBri,
                    baseFrame: currentLED.rawBytes
                )
                try await writePacket(packet, timeout: 5.0)

                // Hardware applies 0x50 immediately; update local cache & verify quietly via 0x51.
                var updatedBytes = currentLED.rawBytes
                updatedBytes[2] = newSpeed
                updatedBytes[17] = UInt8(max(20, min(100, newBri)))
                let localUpdated = B8XProtocol.LEDConfig(
                    modeRaw: currentLED.modeRaw,
                    speedRaw: newSpeed,
                    brightness: Int(updatedBytes[17]),
                    rawBytes: updatedBytes
                )
                applyLEDConfig(localUpdated)

                try? await Task.sleep(nanoseconds: 150_000_000)
                if let confirmed = try? await fetchLEDConfig(mode: currentLED.modeRaw, timeout: 3.0) {
                    applyLEDConfig(confirmed)
                }
                showFeedback("已确认：灯效\(speed != nil ? "速度" : "亮度")已更新", isError: false)
            } catch {
                showFeedback("更新灯效参数失败：\(error.localizedDescription)", isError: true)
            }
        }
    }

    func preferredLEDMode(for mode: B8XProtocol.Mode) -> B8XProtocol.LEDMode {
        if let raw = perModeLEDModes[mode.rawValue], let saved = B8XProtocol.LEDMode(rawValue: raw) {
            return saved
        }
        return mode.defaultLEDMode
    }

    private func savePreferredLEDMode(_ ledMode: B8XProtocol.LEDMode, for mode: B8XProtocol.Mode) {
        perModeLEDModes[mode.rawValue] = ledMode.rawValue
        var encoded: [String: Int] = [:]
        for (k, v) in perModeLEDModes {
            encoded[String(k)] = Int(v)
        }
        UserDefaults.standard.set(encoded, forKey: "perModeLEDModes")
    }

    func displayedLEDSpeed(forMode modeRaw: UInt8) -> B8XProtocol.LEDSpeed {
        if let cfg = ledConfig, cfg.modeRaw == modeRaw, cfg.speedRaw != 0 {
            return B8XProtocol.LEDSpeed.nearest(forRaw: cfg.speedRaw)
        }
        if let saved = perModeLEDSpeeds[modeRaw], saved != 0 {
            return B8XProtocol.LEDSpeed.nearest(forRaw: saved)
        }
        return .medium
    }

    private func savePreferredLEDSpeed(_ speedRaw: UInt8, forMode modeRaw: UInt8) {
        guard speedRaw != 0 else { return }
        perModeLEDSpeeds[modeRaw] = speedRaw
        var encoded: [String: Int] = [:]
        for (k, v) in perModeLEDSpeeds {
            encoded[String(k)] = Int(v)
        }
        UserDefaults.standard.set(encoded, forKey: "perModeLEDSpeeds")
    }

    func ensureLEDConfigLoaded(forMode explicitMode: UInt8? = nil) {
        guard connectionState.isConnected else { return }
        Task { @MainActor [weak self] in
            await self?.performLEDConfigLoad(forMode: explicitMode)
        }
    }

    private func performLEDConfigLoad(forMode explicitMode: UInt8? = nil) async {
        for _ in 0..<25 {
            if !isTransactionRunning || !connectionState.isConnected { break }
            try? await Task.sleep(nanoseconds: 200_000_000)
        }
        guard connectionState.isConnected, !isTransactionRunning else { return }
        let targetMode = explicitMode ?? status?.ledModeRaw ?? 0x10
        guard targetMode != 0x0c, targetMode != 0x12 else { return }
        guard ledConfig?.modeRaw != targetMode else { return }

        isTransactionRunning = true
        defer { isTransactionRunning = false }
        if let cfg = try? await fetchLEDConfig(mode: targetMode, timeout: 3.0) {
            applyLEDConfig(cfg)
        }
    }

    func clearFeedback() {
        feedbackMessage = nil
        feedbackIsError = false
    }

    func tryQuickReconnectLastDevice() {
        guard central.state == .poweredOn,
              let uuid = savedLastDeviceUUID else {
            startScan()
            return
        }
        let retrieved = central.retrievePeripherals(withIdentifiers: [uuid])
        guard let peripheral = retrieved.first else {
            startScan()
            return
        }
        let name = peripheral.name ?? "飞智 B8X"
        peripherals[uuid] = peripheral
        connect(to: DiscoveredDevice(id: uuid, name: name, rssi: -50, isLikelyB8X: true, lastSeen: Date()))
    }

    // MARK: - BLE Transactions

    private func performRefresh(showErrors: Bool) async {
        guard !isTransactionRunning, connectionState.isConnected else { return }
        isTransactionRunning = true
        defer { isTransactionRunning = false }

        do {
            let fresh = try await queryStatus(timeout: 6.0)
            applyStatus(fresh)
            if showErrors && feedbackIsError {
                clearFeedback()
            }
        } catch {
            if showErrors {
                showFeedback("读取状态失败：\(error.localizedDescription)", isError: true)
            }
        }
    }

    private func performExtrasQuery() async {
        for _ in 0..<25 {
            if !isTransactionRunning || !connectionState.isConnected { break }
            try? await Task.sleep(nanoseconds: 200_000_000)
        }
        guard !isTransactionRunning, connectionState.isConnected else { return }
        isTransactionRunning = true
        defer { isTransactionRunning = false }
        try? await writePacket(B8XProtocol.firmwareQuery, timeout: 3.0)
        try? await Task.sleep(nanoseconds: 120_000_000)
        if let activeLEDMode = status?.ledModeRaw, activeLEDMode != 0x0c, activeLEDMode != 0x12 {
            if let cfg = try? await fetchLEDConfig(mode: activeLEDMode, timeout: 3.0) {
                applyLEDConfig(cfg)
            }
        } else if status == nil {
            try? await writePacket(B8XProtocol.ledConfigQuery(forMode: 0x10), timeout: 3.0)
        }
        try? await Task.sleep(nanoseconds: 120_000_000)
        try? await writePacket(B8XProtocol.timerQuery, timeout: 3.0)
    }

    private func performCommand(_ command: B8XProtocol.Command) async {
        isTransactionRunning = true
        pendingCommandLabel = command.label
        clearFeedback()
        defer {
            isTransactionRunning = false
            pendingCommandLabel = nil
        }

        do {
            // B8X pushes unsolicited 0x13 status every 1.0s; reuse fresh snapshot (< 3s old) instead of stalling with an extra write.
            var before: B8XProtocol.Status
            if let cached = status, let updated = lastUpdated, Date().timeIntervalSince(updated) < 3.0 {
                before = cached
            } else {
                before = try await queryStatus(timeout: 5.0)
                applyStatus(before)
            }

            let exitsOverclock: Bool
            switch command {
            case .mode(.smart), .mode(.expert), .smartPreset, .preset(.saving), .preset(.strong), .cold, .wind, .expertTargetTemp, .expertWindLimit:
                exitsOverclock = before.isOverclock
            default:
                exitsOverclock = false
            }

            if exitsOverclock {
                pendingCommandLabel = "退出超频并\(command.label)"
                let ocOffPacket = B8XProtocol.overclockCommand(enabled: false)
                try await writePacket(ocOffPacket, timeout: 5.0)
                let ocOffConfirmed = try await waitForConfirmation(before: before, command: .overclock(false), timeout: 6.0)
                before = ocOffConfirmed
                applyStatus(ocOffConfirmed)
            }

            let packet = try B8XProtocol.levelCommand(from: before, command: command)
            try await writePacket(packet, timeout: 5.0)

            var latestStatus = try await waitForConfirmation(before: before, command: command, timeout: 6.0)
            applyStatus(latestStatus)

            if case .ledMode(let newMode) = command {
                if let coolingMode = latestStatus.mode {
                    savePreferredLEDMode(newMode, for: coolingMode)
                }
                ledConfig = nil
                try? await Task.sleep(nanoseconds: 120_000_000)
                if let cfg = try? await fetchLEDConfig(mode: newMode.rawValue, timeout: 2.5) {
                    applyLEDConfig(cfg)
                }
            } else if case .timer = command {
                try? await writePacket(B8XProtocol.timerQuery, timeout: 3.0)
            }

            let isCoolingModeChange: Bool
            switch command {
            case .mode, .smartPreset, .preset:
                isCoolingModeChange = true
            default:
                isCoolingModeChange = false
            }

            if isCoolingModeChange,
               syncLEDWithCoolingMode,
               latestStatus.light,
               !latestStatus.isTimerActive,
               let targetCoolingMode = latestStatus.mode,
               before.mode != targetCoolingMode {
                let targetLED = preferredLEDMode(for: targetCoolingMode)
                if latestStatus.ledModeRaw != targetLED.rawValue {
                    pendingCommandLabel = "同步\(targetCoolingMode.title)灯效"
                    let ledPacket = B8XProtocol.ledModeCommand(mode: targetLED)
                    try await writePacket(ledPacket, timeout: 5.0)
                    let ledConfirmed = try await waitForConfirmation(before: latestStatus, command: .ledMode(targetLED), timeout: 6.0)
                    latestStatus = ledConfirmed
                    applyStatus(ledConfirmed)
                    ledConfig = nil
                    try? await Task.sleep(nanoseconds: 120_000_000)
                    if let cfg = try? await fetchLEDConfig(mode: targetLED.rawValue, timeout: 2.5) {
                        applyLEDConfig(cfg)
                    }
                }
            }

            if case .overclock(let enabled) = command {
                userManuallyDisabledOverclockForSession = !enabled
            } else if case .preset(.strongest) = command {
                userManuallyDisabledOverclockForSession = false
            }

            let shouldAutoOverclock: Bool
            switch command {
            case .preset(.strongest), .mode(.fixed):
                shouldAutoOverclock = autoOverclockOnConnect
                    && latestStatus.mode == .fixed
                    && latestStatus.preset == .strongest
                    && !latestStatus.isOverclock
                    && !userManuallyDisabledOverclockForSession
            default:
                shouldAutoOverclock = false
            }

            if shouldAutoOverclock {
                pendingCommandLabel = "开启超频体验"
                let ocPacket = B8XProtocol.overclockCommand(enabled: true)
                try await writePacket(ocPacket, timeout: 5.0)
                let ocConfirmed = try await waitForConfirmation(before: latestStatus, command: .overclock(true), timeout: 6.0)
                applyStatus(ocConfirmed)
                showFeedback("已确认：\(command.label)并开启超频体验", isError: false)
                return
            }

            showFeedback("已确认：\(command.label)", isError: false)
        } catch {
            showFeedback("\(command.label)失败：\(error.localizedDescription)", isError: true)
        }
    }

    private func fetchLEDConfig(mode: UInt8, timeout: TimeInterval) async throws -> B8XProtocol.LEDConfig {
        try await writePacket(B8XProtocol.ledConfigQuery(forMode: mode), timeout: 4.0)
        return try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<B8XProtocol.LEDConfig, Error>) in
            let token = UUID()
            ledConfigWaiters[token] = continuation
            Task { @MainActor [weak self] in
                try? await Task.sleep(nanoseconds: UInt64(timeout * 1_000_000_000))
                guard let self, let pending = self.ledConfigWaiters.removeValue(forKey: token) else { return }
                pending.resume(throwing: TransactionError.timeout("读取灯效配置超时 (mode 0x\(String(format: "%02X", mode)))"))
            }
        }
    }

    private func queryStatus(timeout: TimeInterval) async throws -> B8XProtocol.Status {
        try await writePacket(B8XProtocol.statusQuery, timeout: 4.0)
        return try await waitForNextStatus(timeout: timeout)
    }

    private func writePacket(_ data: Data, timeout: TimeInterval) async throws {
        guard let peripheral = activePeripheral,
              let writeChar = writeCharacteristic,
              connectionState.isConnected else {
            throw TransactionError.notConnected
        }

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            if let existing = writeWaiter {
                existing.continuation.resume(throwing: TransactionError.writeFailed("写入被新请求中断"))
            }
            let token = UUID()
            writeWaiter = (id: token, continuation: continuation)
            let writeType: CBCharacteristicWriteType = writeChar.properties.contains(.writeWithoutResponse) ? .withoutResponse : .withResponse
            peripheral.writeValue(data, for: writeChar, type: writeType)

            if writeType == .withoutResponse {
                if let pending = writeWaiter, pending.id == token {
                    writeWaiter = nil
                    pending.continuation.resume()
                }
                return
            }

            Task { @MainActor [weak self] in
                try? await Task.sleep(nanoseconds: UInt64(timeout * 1_000_000_000))
                guard let self, let pending = self.writeWaiter, pending.id == token else { return }
                self.writeWaiter = nil
                pending.continuation.resume(throwing: TransactionError.timeout("写入蓝牙指令超时"))
            }
        }
    }

    private func waitForNextStatus(timeout: TimeInterval) async throws -> B8XProtocol.Status {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<B8XProtocol.Status, Error>) in
            let token = UUID()
            statusWaiters[token] = continuation
            Task { @MainActor [weak self] in
                try? await Task.sleep(nanoseconds: UInt64(timeout * 1_000_000_000))
                guard let self, let pending = self.statusWaiters.removeValue(forKey: token) else { return }
                pending.resume(throwing: TransactionError.timeout("等待 B8X 状态回包超时"))
            }
        }
    }

    private func waitForConfirmation(before: B8XProtocol.Status, command: B8XProtocol.Command, timeout: TimeInterval) async throws -> B8XProtocol.Status {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            let remaining = max(0.3, deadline.timeIntervalSinceNow)
            let candidate = try await waitForNextStatus(timeout: remaining)
            if B8XProtocol.matchesConfirmation(before: before, after: candidate, command: command) {
                return candidate
            }
        }
        throw TransactionError.timeout("未在 \(Int(timeout)) 秒内收到设备确认状态")
    }

    private func syncLEDForExternalModeChange(_ mode: B8XProtocol.Mode) async {
        guard connectionState.isConnected,
              !isTransactionRunning,
              syncLEDWithCoolingMode,
              let current = status,
              current.mode == mode,
              current.light,
              !current.isTimerActive else {
            return
        }
        let targetLED = preferredLEDMode(for: mode)
        guard current.ledModeRaw != targetLED.rawValue else { return }

        isTransactionRunning = true
        pendingCommandLabel = "同步\(mode.title)灯效"
        defer {
            isTransactionRunning = false
            pendingCommandLabel = nil
        }
        do {
            let ledPacket = B8XProtocol.ledModeCommand(mode: targetLED)
            try await writePacket(ledPacket, timeout: 5.0)
            let ledConfirmed = try await waitForConfirmation(before: current, command: .ledMode(targetLED), timeout: 6.0)
            applyStatus(ledConfirmed)
            ledConfig = nil
            try? await Task.sleep(nanoseconds: 120_000_000)
            if let cfg = try? await fetchLEDConfig(mode: targetLED.rawValue, timeout: 2.5) {
                applyLEDConfig(cfg)
            }
        } catch {
            showFeedback("同步\(mode.title)灯效失败：\(error.localizedDescription)", isError: true)
        }
    }

    private func applyStatus(_ newStatus: B8XProtocol.Status) {
        let previousMode = status?.mode
        let previousLedMode = status?.ledModeRaw
        status = newStatus
        if !isDraggingCold {
            draftColdLevel = Double(newStatus.coldLevel)
        }
        if !isDraggingWind {
            let maxW = newStatus.mode == .expert ? B8XProtocol.expertMaxWindLevel : B8XProtocol.maxWindLevel
            draftWindLevel = Double(min(maxW, max(B8XProtocol.minWindLevel, newStatus.windLevel)))
        }
        let now = Date()
        lastUpdated = now
        history.append(TelemetryPoint(
            timestamp: now,
            coldTemp: newStatus.coldTemperature,
            hotTemp: newStatus.hotTemperature,
            rpm: newStatus.rpm
        ))
        if history.count > 40 {
            history.removeFirst(history.count - 40)
        }
        if !isTransactionRunning,
           let prevLed = previousLedMode,
           prevLed != newStatus.ledModeRaw,
           newStatus.ledModeRaw != 0x0c,
           newStatus.ledModeRaw != 0x12 {
            let changedLed = newStatus.ledModeRaw
            Task { @MainActor [weak self] in
                await self?.performLEDConfigLoad(forMode: changedLed)
            }
        }
        if !isTransactionRunning,
           syncLEDWithCoolingMode,
           newStatus.light,
           !newStatus.isTimerActive,
           let prev = previousMode,
           let curr = newStatus.mode,
           prev != curr {
            Task { @MainActor [weak self] in
                await self?.syncLEDForExternalModeChange(curr)
            }
        }
        if !isTransactionRunning,
           autoOverclockOnConnect,
           !userManuallyDisabledOverclockForSession,
           newStatus.mode == .fixed,
           newStatus.preset == .strongest,
           !newStatus.isOverclock,
           previousMode != .fixed {
            Task { @MainActor [weak self] in
                await self?.maybeRunAutoOverclock()
            }
        }
    }

    private func applyLEDConfig(_ cfg: B8XProtocol.LEDConfig) {
        if let activeMode = status?.ledModeRaw, cfg.modeRaw != activeMode {
            return
        }
        ledConfig = cfg
        if cfg.speedRaw != 0 {
            savePreferredLEDSpeed(cfg.speedRaw, forMode: cfg.modeRaw)
        }
        if !isDraggingBrightness {
            let normalized = cfg.brightness == 0 ? 100 : max(20, min(100, cfg.brightness))
            draftBrightness = Double(normalized)
        }
    }

    private func maybeRunAutoOverclock() async {
        guard connectionState.isConnected,
              !isTransactionRunning,
              autoOverclockOnConnect,
              !userManuallyDisabledOverclockForSession,
              let current = status else {
            return
        }
        // Only auto-enable overclock in 固定功率 · 极强 (never in 智能变频 / 专家模式 / 节能 / 强劲).
        guard current.mode == .fixed, current.preset == .strongest, !current.isOverclock else {
            return
        }
        didAttemptAutoOverclockForSession = true
        await performCommand(.overclock(true))
    }

    private func startPollingLoop() {
        stopPollingLoop()
        guard autoPollEnabled, connectionState.isConnected else { return }
        pollTask = Task { @MainActor [weak self] in
            // Wait briefly for B8X's unsolicited 1.0s 0x13 push; query only if none arrived yet.
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            if let self, self.status == nil, self.connectionState.isConnected {
                await self.performRefresh(showErrors: false)
            }
            await self?.performExtrasQuery()
            await self?.maybeRunAutoOverclock()

            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                guard !Task.isCancelled, let self, self.connectionState.isConnected else { break }
                // Only actively send 0x13 if unsolicited pushes stopped for > 4 seconds.
                let isStale = self.lastUpdated.map { Date().timeIntervalSince($0) > 4.0 } ?? true
                if isStale && !self.isTransactionRunning {
                    await self.performRefresh(showErrors: false)
                }
                if !self.isTransactionRunning {
                    if self.firmwareVersion == nil {
                        try? await self.writePacket(B8XProtocol.firmwareQuery, timeout: 3.0)
                    }
                    if let activeMode = self.status?.ledModeRaw,
                       activeMode != 0x0c,
                       activeMode != 0x12,
                       self.ledConfig?.modeRaw != activeMode {
                        await self.performLEDConfigLoad(forMode: activeMode)
                    }
                }
            }
        }

        rssiTimer?.invalidate()
        rssiTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.connectionState.isConnected else { return }
                self.activePeripheral?.readRSSI()
            }
        }
    }

    private func stopPollingLoop() {
        pollTask?.cancel()
        pollTask = nil
        rssiTimer?.invalidate()
        rssiTimer = nil
    }

    private func failAllWaiters(with error: Error) {
        if let pendingWrite = writeWaiter {
            writeWaiter = nil
            pendingWrite.continuation.resume(throwing: error)
        }
        let pendingStatus = Array(statusWaiters.values)
        statusWaiters.removeAll()
        for waiter in pendingStatus {
            waiter.resume(throwing: error)
        }
        let pendingLED = Array(ledConfigWaiters.values)
        ledConfigWaiters.removeAll()
        for waiter in pendingLED {
            waiter.resume(throwing: error)
        }
    }

    private func showFeedback(_ message: String, isError: Bool) {
        feedbackMessage = message
        feedbackIsError = isError
    }

    private func updateStateForCentral(_ state: CBManagerState) {
        switch state {
        case .unknown, .resetting:
            connectionState = .initializing
        case .poweredOff:
            stopPollingLoop()
            cancelAutoReconnect()
            connectionState = .bluetoothOff
        case .unauthorized:
            connectionState = .bluetoothUnauthorized
        case .unsupported:
            connectionState = .bluetoothUnsupported
        case .poweredOn:
            switch connectionState {
            case .initializing, .bluetoothOff, .bluetoothUnauthorized:
                connectionState = .disconnected
            default:
                break
            }
        @unknown default:
            connectionState = .disconnected
        }
    }

    private func isLikelyFlydigiCooler(name: String, advertisementData: [String: Any]) -> Bool {
        let lower = name.lowercased()
        if lower.contains("b8x") || lower.contains("b7x") || lower.contains("flydigi") || lower.contains("飞智") {
            return true
        }
        if let uuids = advertisementData[CBAdvertisementDataServiceUUIDsKey] as? [CBUUID],
           uuids.contains(serviceUUID) {
            return true
        }
        return false
    }
}

// MARK: - CBCentralManagerDelegate

extension B8XBluetoothManager: CBCentralManagerDelegate {
    nonisolated func centralManagerDidUpdateState(_ central: CBCentralManager) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.updateStateForCentral(central.state)
            if central.state == .poweredOn && !self.connectionState.isConnected && !self.userRequestedDisconnect {
                self.startScan(silent: self.autoConnectEnabled)
            }
        }
    }

    nonisolated func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String: Any],
        rssi RSSI: NSNumber
    ) {
        let advertisedName = (advertisementData[CBAdvertisementDataLocalNameKey] as? String)
        let name = advertisedName ?? peripheral.name ?? "未知设备"
        let rssiValue = RSSI.intValue
        guard rssiValue != 127 else { return }

        Task { @MainActor [weak self] in
            guard let self else { return }
            let likely = self.isLikelyFlydigiCooler(name: name, advertisementData: advertisementData)
            self.peripherals[peripheral.identifier] = peripheral
            let entry = DiscoveredDevice(
                id: peripheral.identifier,
                name: name,
                rssi: rssiValue,
                isLikelyB8X: likely,
                lastSeen: Date()
            )
            self.upsertDevice(entry)

            if self.autoConnectEnabled && !self.userRequestedDisconnect && !self.connectionState.isConnected && !self.connectionState.isBusyConnecting {
                let targetID = self.savedLastDeviceUUID
                let shouldConnect = (targetID != nil && entry.id == targetID) || (targetID == nil && likely)
                if shouldConnect {
                    self.connect(to: entry)
                }
            }
        }
    }

    @MainActor
    private func upsertDevice(_ entry: DiscoveredDevice) {
        if let idx = discoveredDevices.firstIndex(where: { $0.id == entry.id }) {
            discoveredDevices[idx] = entry
        } else {
            discoveredDevices.append(entry)
        }
    }

    nonisolated func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            let name = peripheral.name ?? self.connectedDeviceName ?? "飞智 B8X"
            self.connectionState = .discoveringServices(name)
            peripheral.discoverServices([self.serviceUUID])
        }
    }

    nonisolated func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.activePeripheral = nil
            self.connectionState = .disconnected
            if self.autoConnectEnabled && !self.userRequestedDisconnect && central.state == .poweredOn {
                self.scheduleAutoReconnect(after: 2.5)
            } else {
                self.showFeedback("连接失败：\(error?.localizedDescription ?? "未知错误")", isError: true)
            }
        }
    }

    nonisolated func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            let wasUser = self.userRequestedDisconnect
            let shouldAutoRetry = !wasUser && self.autoConnectEnabled && self.wasVerifiedB8XSession && central.state == .poweredOn
            self.stopPollingLoop()
            self.failAllWaiters(with: TransactionError.notConnected)
            self.activePeripheral = nil
            self.writeCharacteristic = nil
            self.notifyCharacteristic = nil
            self.connectedDeviceName = nil
            self.connectedRSSI = nil
            self.pendingCommandLabel = nil
            self.isTransactionRunning = false
            self.didAttemptAutoOverclockForSession = false
            self.wasVerifiedB8XSession = false
            self.status = nil
            self.firmwareVersion = nil
            self.ledConfig = nil
            self.timerConfig = nil
            self.history.removeAll()
            self.lastUpdated = nil
            self.connectionState = central.state == .poweredOn ? .disconnected : self.connectionState

            if shouldAutoRetry {
                self.showFeedback("设备已断开，正在等待自动重连…", isError: false)
                self.scheduleAutoReconnect(after: 2.0)
            } else if !wasUser {
                self.showFeedback(error != nil ? "连接已断开：\(error!.localizedDescription)" : "设备已断开连接", isError: error != nil)
            }
        }
    }
}

// MARK: - CBPeripheralDelegate

extension B8XBluetoothManager: CBPeripheralDelegate {
    nonisolated func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            if let error {
                self.showFeedback("读取蓝牙服务失败：\(error.localizedDescription)", isError: true)
                self.disconnect(userInitiated: false)
                return
            }
            guard let service = peripheral.services?.first(where: { $0.uuid == self.serviceUUID }) else {
                self.showFeedback("此设备不包含 B8X 散热器服务 (FFE0)，可能不是飞智 B8X", isError: true)
                self.disconnect(userInitiated: false)
                return
            }
            peripheral.discoverCharacteristics([self.writeUUID, self.notifyUUID], for: service)
        }
    }

    nonisolated func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            if let error {
                self.showFeedback("读取特征值失败：\(error.localizedDescription)", isError: true)
                self.disconnect(userInitiated: false)
                return
            }
            guard let chars = service.characteristics else {
                self.showFeedback("未找到 B8X 控制特征值", isError: true)
                self.disconnect(userInitiated: false)
                return
            }

            self.writeCharacteristic = chars.first(where: { $0.uuid == self.writeUUID })
            self.notifyCharacteristic = chars.first(where: { $0.uuid == self.notifyUUID })

            guard self.writeCharacteristic != nil, let notifyChar = self.notifyCharacteristic else {
                self.showFeedback("设备缺少 FFE1/FFE4 控制通道", isError: true)
                self.disconnect(userInitiated: false)
                return
            }

            peripheral.setNotifyValue(true, for: notifyChar)
        }
    }

    nonisolated func peripheral(_ peripheral: CBPeripheral, didUpdateNotificationStateFor characteristic: CBCharacteristic, error: Error?) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            if let error {
                self.showFeedback("订阅状态通知失败：\(error.localizedDescription)", isError: true)
                self.disconnect(userInitiated: false)
                return
            }
            guard characteristic.uuid == self.notifyUUID, characteristic.isNotifying else { return }

            let name = peripheral.name ?? self.connectedDeviceName ?? "飞智 B8X"
            UserDefaults.standard.set(peripheral.identifier.uuidString, forKey: self.lastDeviceKey)
            self.didAttemptAutoOverclockForSession = false
            self.userManuallyDisabledOverclockForSession = false
            self.wasVerifiedB8XSession = true
            self.cancelAutoReconnect()
            self.connectionState = .connected(name)
            self.clearFeedback()
            if self.autoPollEnabled {
                self.startPollingLoop()
            } else {
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    await self.performRefresh(showErrors: true)
                    await self.performExtrasQuery()
                    await self.maybeRunAutoOverclock()
                }
            }
        }
    }

    nonisolated func peripheral(_ peripheral: CBPeripheral, didWriteValueFor characteristic: CBCharacteristic, error: Error?) {
        Task { @MainActor [weak self] in
            guard let self, let waiter = self.writeWaiter else { return }
            self.writeWaiter = nil
            if let error {
                waiter.continuation.resume(throwing: TransactionError.writeFailed(error.localizedDescription))
            } else {
                waiter.continuation.resume()
            }
        }
    }

    nonisolated func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        guard characteristic.uuid == CBUUID(string: B8XProtocol.notifyUUIDString), error == nil, let data = characteristic.value else { return }

        if let parsed = try? B8XProtocol.parseStatus(data) {
            Task { @MainActor [weak self] in
                guard let self else { return }
                if !self.statusWaiters.isEmpty {
                    let waiters = Array(self.statusWaiters.values)
                    self.statusWaiters.removeAll()
                    for waiter in waiters {
                        waiter.resume(returning: parsed)
                    }
                } else if !self.isTransactionRunning {
                    self.applyStatus(parsed)
                }
            }
            return
        }

        if let fw = B8XProtocol.parseFirmwareVersion(data) {
            Task { @MainActor [weak self] in
                self?.firmwareVersion = fw
            }
            return
        }

        if let led = B8XProtocol.parseLEDConfig(data) {
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.applyLEDConfig(led)
                if !self.ledConfigWaiters.isEmpty {
                    let waiters = Array(self.ledConfigWaiters.values)
                    self.ledConfigWaiters.removeAll()
                    for waiter in waiters {
                        waiter.resume(returning: led)
                    }
                }
            }
            return
        }

        if let timer = B8XProtocol.parseTimerConfig(data) {
            Task { @MainActor [weak self] in
                self?.timerConfig = timer
            }
        }
    }

    nonisolated func peripheral(_ peripheral: CBPeripheral, didReadRSSI RSSI: NSNumber, error: Error?) {
        guard error == nil else { return }
        let value = RSSI.intValue
        guard value != 127 else { return }
        Task { @MainActor [weak self] in
            self?.connectedRSSI = value
        }
    }
}

// MARK: - LaunchAgent Helper (Silent Launch at Login)

enum LaunchAgentHelper {
    static let label = "local.utility.flydigi-b8x-control"
    static let appExecutable = "/Applications/飞智 B8X.app/Contents/MacOS/FlydigiB8XControl"

    static var plistURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/LaunchAgents")
            .appendingPathComponent("\(label).plist")
    }

    static var isEnabled: Bool {
        FileManager.default.fileExists(atPath: plistURL.path)
    }

    @discardableResult
    static func setEnabled(_ enabled: Bool) -> Bool {
        let fm = FileManager.default
        if enabled {
            let dir = plistURL.deletingLastPathComponent()
            do {
                try fm.createDirectory(at: dir, withIntermediateDirectories: true)
                let dict: [String: Any] = [
                    "Label": label,
                    "ProgramArguments": [appExecutable, "--silent"],
                    "RunAtLoad": true,
                    "LimitLoadToSessionType": "Aqua",
                    "ProcessType": "Interactive",
                ]
                let data = try PropertyListSerialization.data(fromPropertyList: dict, format: .xml, options: 0)
                try data.write(to: plistURL, options: .atomic)
                return true
            } catch {
                return false
            }
        } else {
            guard fm.fileExists(atPath: plistURL.path) else { return true }
            do {
                try fm.removeItem(at: plistURL)
                return true
            } catch {
                return false
            }
        }
    }
}
