import Foundation

/// Complete verified Flydigi B8X BLE protocol codec.
/// Base codec derived from https://github.com/shaoyou11/ha-flydigi-b8x (MIT).
/// Extended & verified against live vivo Android 14 HCI snoop captures
/// (Flydigi Game Center 7.2.11.2 -> B8X FW 0.5.5).
enum B8XProtocol {
    static let serviceUUIDString = "0000FFE0-0000-1000-8000-00805F9B34FB"
    static let writeUUIDString = "0000FFE1-0000-1000-8000-00805F9B34FB"
    static let notifyUUIDString = "0000FFE4-0000-1000-8000-00805F9B34FB"

    static let statusQuery = Data([0x13])
    static let firmwareQuery = Data([0x52, 0x00])
    static let ledConfigQuery = Data([0x51, 0x00])
    static func ledConfigQuery(forMode mode: UInt8) -> Data { Data([0x51, mode]) }
    static let timerQuery = Data([0x61])

    static let minColdLevel = 92
    static let maxColdLevel = 175
    static let minWindLevel = 4000
    /// Verified from official Flydigi "极强" preset capture: 20 01 af 39 00 00 5c 28 00 (wind = 5700).
    static let maxWindLevel = 5700
    static let windStep = 100
    static let baseColdLevel: UInt8 = 92
    static let baseWindHighByte: UInt8 = 40
    static let baseWindLowByte: UInt8 = 0

    // Verified fixed-power preset levels (official app 7.2.11.2 -> B8X 0.5.5)
    enum CoolingPreset: String, CaseIterable, Identifiable {
        case saving
        case strong
        case strongest

        var id: String { rawValue }

        var title: String {
            switch self {
            case .saving: return "节能"
            case .strong: return "强劲"
            case .strongest: return "极强"
            }
        }

        var coldLevel: Int {
            switch self {
            case .saving: return 145     // 0x91
            case .strong: return 155     // 0x9b
            case .strongest: return 175  // 0xaf
            }
        }

        var windLevel: Int {
            switch self {
            case .saving: return 4000    // 0x28 0x00
            case .strong: return 4500    // 0x2d 0x00
            case .strongest: return 5700 // 0x39 0x00
            }
        }

        static func matching(cold: Int, wind: Int) -> CoolingPreset? {
            allCases.first { $0.coldLevel == cold && $0.windLevel == wind }
        }
    }

    /// Verified smart variable-frequency presets (official app 7.2.11.2 -> B8X 0.5.5).
    enum SmartPreset: String, CaseIterable, Identifiable {
        case quiet
        case extreme

        var id: String { rawValue }

        var title: String {
            switch self {
            case .quiet: return "静音"
            case .extreme: return "极寒"
            }
        }

        var subtitle: String {
            switch self {
            case .quiet: return "噪音控制优先"
            case .extreme: return "散热效果优先"
            }
        }

        var coldLevel: Int {
            switch self {
            case .quiet: return 145   // 0x91
            case .extreme: return 155 // 0x9b
            }
        }

        var windLevel: Int {
            switch self {
            case .quiet: return 4000   // 0x28 0x00
            case .extreme: return 4500 // 0x2d 0x00
            }
        }

        var targetTemperature: Int {
            switch self {
            case .quiet: return 6   // 0x06
            case .extreme: return 2 // 0x02
            }
        }

        static func matching(cold: Int, wind: Int, targetTemp: Int) -> SmartPreset? {
            allCases.first { $0.coldLevel == cold && $0.windLevel == wind && $0.targetTemperature == targetTemp }
        }
    }

    static let expertMinTargetTemp = 0
    static let expertMaxTargetTemp = 20
    static let expertMinWindLevel = 4000
    static let expertMaxWindLevel = 5500
    static let expertColdByte: UInt8 = 0xaf // 175 (verified from HCI snoop)

    enum Mode: Int, CaseIterable, Identifiable {
        case smart = 0
        case fixed = 1
        case expert = 3

        var id: Int { rawValue }

        var title: String {
            switch self {
            case .smart: return "智能变频"
            case .expert: return "专家模式"
            case .fixed: return "固定功率"
            }
        }

        var subtitle: String {
            switch self {
            case .smart: return "自动控温，推荐日常使用"
            case .expert: return "可自定义目标温度与风扇转速上限"
            case .fixed: return "以固定功率持续降温（支持节能 / 强劲 / 极强）"
            }
        }

        var defaultLEDMode: LEDMode {
            switch self {
            case .smart: return .variableRotating
            case .fixed, .expert: return .rotating
            }
        }
    }

    enum LEDMode: UInt8, CaseIterable, Identifiable {
        case flowing = 0x03          // 流光
        case switching = 0x04        // 切换
        case breathing = 0x05        // 呼吸
        case gradient = 0x06         // 渐变
        case solid = 0x0b            // 常亮
        case variableRotating = 0x0c // 变频旋转
        case rotating = 0x10         // 多色旋转
        case pulse = 0x11            // 跳动

        var id: UInt8 { rawValue }

        var title: String {
            switch self {
            case .flowing: return "流光"
            case .breathing: return "呼吸"
            case .gradient: return "渐变"
            case .switching: return "切换"
            case .variableRotating: return "变频旋转"
            case .rotating: return "多色旋转"
            case .pulse: return "跳动"
            case .solid: return "常亮"
            }
        }

        static func displayName(forRaw raw: UInt8) -> String {
            if let known = LEDMode(rawValue: raw) {
                return known.title
            }
            if raw == 0x12 { return "定时灯效" }
            return String(format: "模式 0x%02X", raw)
        }
    }

    enum LEDSpeed: UInt8, CaseIterable, Identifiable {
        case slow = 0x08
        case medium = 0x05
        case fast = 0x03

        var id: UInt8 { rawValue }

        var title: String {
            switch self {
            case .slow: return "慢速"
            case .medium: return "中速"
            case .fast: return "快速"
            }
        }

        static func nearest(forRaw raw: UInt8) -> LEDSpeed {
            if let exact = LEDSpeed(rawValue: raw) { return exact }
            if raw <= 4 { return .fast }
            if raw <= 6 { return .medium }
            return .slow
        }
    }

    struct LEDConfig: Equatable {
        let modeRaw: UInt8
        let speedRaw: UInt8
        let brightness: Int
        let rawBytes: [UInt8] // 20-byte 0x51 frame

        var mode: LEDMode? { LEDMode(rawValue: modeRaw) }
        var speed: LEDSpeed? { LEDSpeed(rawValue: speedRaw) }
    }

    struct TimerConfig: Equatable {
        let isRepeat: Bool
        let enabled: Bool
        let hours: Int
        let minutes: Int

        var totalMinutes: Int { hours * 60 + minutes }

        var formattedDuration: String {
            String(format: "%02d:%02d", hours, minutes)
        }
    }

    struct Status: Equatable {
        let coldTemperature: Double
        let hotTemperature: Int
        let rpm: Int
        let light: Bool
        let windLevel: Int
        let coldLevel: Int
        let modeRaw: Int
        let ledModeRaw: UInt8
        let quickSwitchModeRaw: UInt8
        let flagsByte: UInt8
        let timerRemainingSeconds: Int
        let rawBytes: [UInt8]

        var mode: Mode? {
            Mode(rawValue: modeRaw)
        }

        var groupByte: UInt8 {
            rawBytes[6]
        }

        var preset: CoolingPreset? {
            guard mode == .fixed else { return nil }
            return CoolingPreset.matching(cold: coldLevel, wind: windLevel)
        }

        var smartPreset: SmartPreset? {
            guard mode == .smart else { return nil }
            return SmartPreset.matching(cold: coldLevel, wind: windLevel, targetTemp: Int(groupByte))
        }

        /// Verified via vivo HCI snoop: bit 0 (0x01) of frame[17] = over-cooling protection.
        var coldProtectionEnabled: Bool {
            (flagsByte & 0x01) != 0
        }

        /// Verified via vivo HCI snoop: bit 7 (0x80) of frame[17] = overclock ("超频体验").
        var isOverclock: Bool {
            (flagsByte & 0x80) != 0
        }

        /// Verified via vivo HCI snoop: bit 6 (0x40) of frame[17] = auto-off timer running.
        var isTimerActive: Bool {
            (flagsByte & 0x40) != 0
        }

        /// Live Peltier target / ramped duty telemetry (bytes 10..11, raw units).
        var peltierTargetRaw: Int { Int(rawBytes[10]) }
        var peltierActualRaw: Int { Int(rawBytes[11]) }

        var deltaTemperature: Double {
            ((Double(hotTemperature) - coldTemperature) * 10).rounded() / 10
        }

        var rawHex: String {
            rawBytes.map { String(format: "%02x", $0) }.joined()
        }
    }

    enum Command: Equatable {
        case light(Bool)
        case overclock(Bool)
        case coldProtection(Bool)
        case quickSwitch(Mode)
        case ledMode(LEDMode)
        case ledStyle(mode: UInt8, speed: UInt8, brightness: Int, baseFrame: [UInt8])
        case preset(CoolingPreset)
        case smartPreset(SmartPreset)
        case expertTargetTemp(Int)
        case expertWindLimit(Int)
        case timer(TimerConfig)
        case wind(Int)
        case cold(Int)
        case mode(Mode)

        var label: String {
            switch self {
            case .light(let on): return on ? "开启灯效" : "关闭灯效"
            case .overclock(let on): return on ? "开启超频体验" : "关闭超频体验"
            case .coldProtection(let on): return on ? "开启过冷保护" : "关闭过冷保护"
            case .quickSwitch(let mode): return "设置快捷切换为\(mode.title)"
            case .ledMode(let mode): return "灯效切换为\(mode.title)"
            case .ledStyle: return "更新灯效速度/亮度"
            case .preset(let preset): return "切换至\(preset.title)档"
            case .smartPreset(let preset): return "智能变频切换至\(preset.title)"
            case .expertTargetTemp(let temp): return "目标温度 \(temp)°C"
            case .expertWindLimit(let wind): return "风扇上限 \(wind) RPM"
            case .timer(let cfg): return cfg.enabled ? "设置定时关机 \(cfg.formattedDuration)" : "关闭定时关机"
            case .wind(let value): return "风速档位 \(value)"
            case .cold(let value): return "制冷档位 \(value)"
            case .mode(let mode): return "切换至\(mode.title)"
            }
        }
    }

    enum ProtocolError: LocalizedError, Equatable {
        case incompleteFrame
        case invalidFields
        case invalidLevel(String)
        case unsupportedMode(Int)

        var errorDescription: String? {
            switch self {
            case .incompleteFrame:
                return "收到的 B8X 状态帧不完整"
            case .invalidFields:
                return "B8X 状态帧字段校验未通过"
            case .invalidLevel(let detail):
                return detail
            case .unsupportedMode(let raw):
                return "当前设备处于未验证的模式 (\(raw))，出于安全已禁止写入"
            }
        }
    }

    private static func signedByte(_ byte: UInt8) -> Int {
        let value = Int(byte)
        return value < 128 ? value : value - 256
    }

    static func checksum19(_ bytes: [UInt8]) -> UInt8 {
        var sum = 0
        for i in 0..<min(19, bytes.count) {
            sum += Int(bytes[i])
        }
        return UInt8(sum & 0xFF)
    }

    static func parseStatus(_ data: Data) throws -> Status {
        let bytes = [UInt8](data)
        guard bytes.count == 20, bytes[0] == 0x13 else {
            throw ProtocolError.incompleteFrame
        }
        guard bytes[8] <= 9, bytes[14] == 0 || bytes[14] == 255 else {
            throw ProtocolError.invalidFields
        }

        // Verified against official Flydigi UI + HCI snoop:
        // e.g. 0xf4, 0x08 => -12.8°C; 0xf3, 0x01 => -13.1°C (fractional digit shares integer sign).
        let intPart = signedByte(bytes[7])
        let frac = Double(bytes[8]) / 10.0
        let coldRaw = intPart < 0 ? Double(intPart) - frac : Double(intPart) + frac
        let coldTemp = (coldRaw * 10.0).rounded() / 10.0
        let hotTemp = signedByte(bytes[9])
        let rpm = Int(bytes[12]) * 100 + Int(bytes[13])
        let light = bytes[14] == 255
        let windLevel = Int(bytes[4]) * 100 + Int(bytes[5])
        let coldLevel = Int(bytes[3])
        let modeRaw = Int(bytes[2] >> 4)

        return Status(
            coldTemperature: coldTemp,
            hotTemperature: hotTemp,
            rpm: rpm,
            light: light,
            windLevel: windLevel,
            coldLevel: coldLevel,
            modeRaw: modeRaw,
            ledModeRaw: bytes[15],
            quickSwitchModeRaw: bytes[16],
            flagsByte: bytes[17],
            timerRemainingSeconds: Int(bytes[18]) * 256 + Int(bytes[19]),
            rawBytes: bytes
        )
    }

    /// Parse 0x51 LED configuration response frame (20 bytes).
    /// Note: some multi-segment modes emit frame 1 + frame 2 (`bytes[4] == 0x02`); only use frame 1 (`bytes[4] == 0x01`).
    static func parseLEDConfig(_ data: Data) -> LEDConfig? {
        let bytes = [UInt8](data)
        guard bytes.count == 20, bytes[0] == 0x51, bytes[4] == 0x01 else { return nil }
        return LEDConfig(
            modeRaw: bytes[1],
            speedRaw: bytes[2],
            brightness: Int(bytes[17]),
            rawBytes: bytes
        )
    }

    /// Parse 0x61 auto-off timer response frame: 61 <repeat> <enabled> <hours> <minutes> ...
    static func parseTimerConfig(_ data: Data) -> TimerConfig? {
        let bytes = [UInt8](data)
        guard bytes.count >= 5, bytes[0] == 0x61 else { return nil }
        return TimerConfig(
            isRepeat: bytes[1] != 0,
            enabled: bytes[2] != 0,
            hours: Int(bytes[3]),
            minutes: Int(bytes[4])
        )
    }

    /// Parse null-terminated ASCII firmware version packet (e.g. `30 2e 35 2e 35 00` -> `"0.5.5"`).
    static func parseFirmwareVersion(_ data: Data) -> String? {
        let bytes = [UInt8](data).prefix(while: { $0 != 0 })
        guard !bytes.isEmpty, bytes.count <= 16,
              bytes.allSatisfy({ ($0 >= 0x30 && $0 <= 0x39) || $0 == 0x2e }),
              let text = String(bytes: bytes, encoding: .ascii),
              text.contains(".") else {
            return nil
        }
        return text
    }

    static func lightCommand(enabled: Bool) -> Data {
        Data([0x10, enabled ? 0xFF : 0x00])
    }

    static func overclockCommand(enabled: Bool) -> Data {
        Data([0x26, enabled ? 0x01 : 0x00, 0x00, 0x00])
    }

    static func coldProtectionCommand(enabled: Bool) -> Data {
        Data([0x32, 0x00, enabled ? 0x01 : 0x00])
    }

    static func quickSwitchCommand(mode: Mode) -> Data {
        Data([0x21, UInt8(mode.rawValue)])
    }

    static func ledModeCommand(mode: LEDMode) -> Data {
        var packet = [UInt8](repeating: 0, count: 20)
        packet[0] = 0x50
        packet[1] = mode.rawValue
        packet[19] = checksum19(packet)
        return Data(packet)
    }

    static func ledStyleCommand(mode: UInt8, speed: UInt8, brightness: Int, baseFrame: [UInt8]) throws -> Data {
        guard baseFrame.count == 20, baseFrame[0] == 0x51, baseFrame[1] == mode else {
            throw ProtocolError.invalidFields
        }
        let clampedBri = max(20, min(100, brightness))
        var packet = baseFrame
        packet[0] = 0x50
        packet[2] = speed
        packet[17] = UInt8(clampedBri)
        packet[18] = 0x00
        packet[19] = checksum19(packet)
        return Data(packet)
    }

    static func timerCommand(_ config: TimerConfig) throws -> Data {
        guard (0...23).contains(config.hours), (0...59).contains(config.minutes) else {
            throw ProtocolError.invalidLevel("定时范围仅支持 00:01–23:59")
        }
        if config.enabled && config.totalMinutes == 0 {
            throw ProtocolError.invalidLevel("定时时长至少为 1 分钟")
        }
        return Data([
            0x60,
            config.isRepeat ? 0x01 : 0x00,
            config.enabled ? 0x01 : 0x00,
            UInt8(config.hours),
            UInt8(config.minutes)
        ])
    }

    static func levelCommand(from status: Status, command: Command) throws -> Data {
        switch command {
        case .light(let enabled):
            return lightCommand(enabled: enabled)
        case .overclock(let enabled):
            return overclockCommand(enabled: enabled)
        case .coldProtection(let enabled):
            return coldProtectionCommand(enabled: enabled)
        case .quickSwitch(let mode):
            return quickSwitchCommand(mode: mode)
        case .ledMode(let mode):
            return ledModeCommand(mode: mode)
        case .ledStyle(let mode, let speed, let brightness, let baseFrame):
            return try ledStyleCommand(mode: mode, speed: speed, brightness: brightness, baseFrame: baseFrame)
        case .timer(let cfg):
            return try timerCommand(cfg)
        case .preset(let preset):
            return Data([
                0x20,
                UInt8(Mode.fixed.rawValue),
                UInt8(preset.coldLevel),
                UInt8(preset.windLevel / 100),
                UInt8(preset.windLevel % 100),
                0x00,
                baseColdLevel,
                baseWindHighByte,
                baseWindLowByte
            ])
        case .smartPreset(let preset):
            // Verified HCI snoop: 静音 20 00 91 28 00 06 5c 28 00 | 极寒 20 00 9b 2d 00 02 5c 28 00
            return Data([
                0x20,
                UInt8(Mode.smart.rawValue),
                UInt8(preset.coldLevel),
                UInt8(preset.windLevel / 100),
                UInt8(preset.windLevel % 100),
                UInt8(preset.targetTemperature),
                baseColdLevel,
                baseWindHighByte,
                baseWindLowByte
            ])
        case .expertTargetTemp(let temp):
            guard (expertMinTargetTemp...expertMaxTargetTemp).contains(temp) else {
                throw ProtocolError.invalidLevel("目标温度仅支持 \(expertMinTargetTemp)–\(expertMaxTargetTemp)°C")
            }
            // Verified HCI snoop: 20 03 af 00 00 <targetT> 00 00 00
            return Data([0x20, 0x03, expertColdByte, 0x00, 0x00, UInt8(temp), 0x00, 0x00, 0x00])
        case .expertWindLimit(let value):
            guard (expertMinWindLevel...expertMaxWindLevel).contains(value), value % windStep == 0 else {
                throw ProtocolError.invalidLevel("专家模式风扇上限仅支持 \(expertMinWindLevel)–\(expertMaxWindLevel)（步长 \(windStep)）")
            }
            // Verified HCI snoop: 20 03 af <windH> <windL> 00 00 00 00
            return Data([0x20, 0x03, expertColdByte, UInt8(value / 100), UInt8(value % 100), 0x00, 0x00, 0x00, 0x00])
        case .mode(let newMode):
            if newMode == .expert {
                // Verified official mode switch packet: 20 03 00 00 00 00 00 00 00
                return Data([0x20, 0x03, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00])
            }
            if newMode == .smart {
                // Avoid carrying Expert Mode's cold=184 into Smart Mode; send verified official 静音 packet.
                return Data([0x20, 0x00, UInt8(SmartPreset.quiet.coldLevel), UInt8(SmartPreset.quiet.windLevel / 100), UInt8(SmartPreset.quiet.windLevel % 100), UInt8(SmartPreset.quiet.targetTemperature), baseColdLevel, baseWindHighByte, baseWindLowByte])
            }
            guard status.modeRaw == 0 || status.modeRaw == 1 || status.modeRaw == 3 else {
                throw ProtocolError.unsupportedMode(status.modeRaw)
            }
            if status.modeRaw == 3 && newMode == .fixed {
                // Verified official switch from Expert -> Fixed: 20 01 00 00 00 00 00 00 00
                return Data([0x20, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00])
            }
            return Data([
                0x20,
                UInt8(newMode.rawValue),
                UInt8(status.coldLevel),
                UInt8(status.windLevel / 100),
                UInt8(status.windLevel % 100),
                status.groupByte,
                baseColdLevel,
                baseWindHighByte,
                baseWindLowByte
            ])
        case .wind(let value):
            guard status.modeRaw == 0 || status.modeRaw == 1 else {
                throw ProtocolError.unsupportedMode(status.modeRaw)
            }
            guard (minWindLevel...maxWindLevel).contains(value), value % windStep == 0 else {
                throw ProtocolError.invalidLevel("风速档位仅支持 \(minWindLevel)–\(maxWindLevel)（步长 \(windStep)）")
            }
            return Data([
                0x20,
                UInt8(status.modeRaw),
                UInt8(status.coldLevel),
                UInt8(value / 100),
                UInt8(value % 100),
                status.groupByte,
                baseColdLevel,
                baseWindHighByte,
                baseWindLowByte
            ])
        case .cold(let value):
            guard status.modeRaw == 0 || status.modeRaw == 1 else {
                throw ProtocolError.unsupportedMode(status.modeRaw)
            }
            guard (minColdLevel...maxColdLevel).contains(value) else {
                throw ProtocolError.invalidLevel("制冷档位仅支持 \(minColdLevel)–\(maxColdLevel)")
            }
            return Data([
                0x20,
                UInt8(status.modeRaw),
                UInt8(value),
                UInt8(status.windLevel / 100),
                UInt8(status.windLevel % 100),
                status.groupByte,
                baseColdLevel,
                baseWindHighByte,
                baseWindLowByte
            ])
        }
    }

    static func matchesConfirmation(before: Status, after: Status, command: Command) -> Bool {
        switch command {
        case .light(let expected):
            return after.light == expected
        case .overclock(let expected):
            return after.isOverclock == expected
        case .coldProtection(let expected):
            return after.coldProtectionEnabled == expected
        case .quickSwitch(let expected):
            return after.quickSwitchModeRaw == UInt8(expected.rawValue)
        case .ledMode(let expected):
            return after.ledModeRaw == expected.rawValue
        case .ledStyle:
            return true // confirmed via follow-up 0x51 read
        case .timer(let cfg):
            return after.isTimerActive == cfg.enabled
        case .preset(let expected):
            return after.mode == .fixed
                && after.coldLevel == expected.coldLevel
                && after.windLevel == expected.windLevel
        case .smartPreset(let expected):
            return after.mode == .smart
                && after.coldLevel == expected.coldLevel
                && after.windLevel == expected.windLevel
                && Int(after.groupByte) == expected.targetTemperature
        case .expertTargetTemp(let expectedTemp):
            return after.mode == .expert
                && Int(after.groupByte) == expectedTemp
        case .expertWindLimit(let expectedWind):
            return after.mode == .expert
                && after.windLevel == expectedWind
        case .mode(let expectedMode):
            return after.modeRaw == expectedMode.rawValue
        case .wind(let expectedWind):
            return after.windLevel == expectedWind
                && after.modeRaw == before.modeRaw
                && after.coldLevel == before.coldLevel
        case .cold(let expectedCold):
            return after.coldLevel == expectedCold
                && after.modeRaw == before.modeRaw
                && after.windLevel == before.windLevel
        }
    }
}

extension Data {
    init?(hexString: String) {
        let cleaned = hexString.replacingOccurrences(of: " ", with: "")
        guard cleaned.count % 2 == 0 else { return nil }
        var bytes = [UInt8]()
        bytes.reserveCapacity(cleaned.count / 2)
        var index = cleaned.startIndex
        while index < cleaned.endIndex {
            let nextIndex = cleaned.index(index, offsetBy: 2)
            guard let byte = UInt8(cleaned[index..<nextIndex], radix: 16) else {
                return nil
            }
            bytes.append(byte)
            index = nextIndex
        }
        self.init(bytes)
    }

    var hexString: String {
        map { String(format: "%02x", $0) }.joined()
    }
}
