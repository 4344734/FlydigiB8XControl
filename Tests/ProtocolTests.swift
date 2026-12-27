import Foundation

@main
struct ProtocolTests {
    static var passed = 0
    static var failed = 0

    static func expect(_ condition: @autoclosure () -> Bool, _ message: String) {
        if condition() {
            passed += 1
            print("  PASS: \(message)")
        } else {
            failed += 1
            fputs("  FAIL: \(message)\n", stderr)
        }
    }

    static func expectThrows(_ message: String, _ block: () throws -> Void) {
        do {
            try block()
            failed += 1
            fputs("  FAIL (expected throw): \(message)\n", stderr)
        } catch {
            passed += 1
            print("  PASS: \(message)")
        }
    }

    static func main() {
        print("Running B8XProtocol full verification tests...")

        // 1. Upstream capture
        let captureHex = "13000291280006050922378a2300ff0c030f006f"
        let frame = Data(hexString: captureHex)!
        let status = try! B8XProtocol.parseStatus(frame)
        expect(status.coldTemperature == 5.9, "cold temperature == 5.9")
        expect(status.hotTemperature == 34, "hot temperature == 34")
        expect(status.rpm == 3500, "rpm == 3500")
        expect(status.windLevel == 4000, "windLevel == 4000")
        expect(status.coldLevel == 145, "coldLevel == 145")
        expect(status.light == true, "light == true")
        expect(status.mode == .smart, "mode == smart (0)")
        expect(status.rawHex == captureHex, "rawHex round-trip")

        // 2. Real vivo HCI snoop captures (2026-12-20 & 2026-12-26)
        let preOC = try! B8XProtocol.parseStatus(Data(hexString: "130012af370006f40820afe83700ff1000020000")!)
        expect(preOC.coldTemperature == -12.8, "HCI pre-OC == -12.8")
        expect(!preOC.isOverclock && !preOC.coldProtectionEnabled && !preOC.isTimerActive, "pre-OC flags == 0x02")

        let deepOC = try! B8XProtocol.parseStatus(Data(hexString: "130012af390006e80420b8f93c00ff1003020000")!)
        expect(deepOC.coldTemperature == -24.4, "HCI deep-OC UI matched == -24.4")
        expect(deepOC.windLevel == 5700 && deepOC.rpm == 6000, "deep-OC wind 5700 rpm 6000")
        expect(deepOC.quickSwitchModeRaw == 3, "quick switch mode == 3 (expert)")

        let activeOC = try! B8XProtocol.parseStatus(Data(hexString: "130012af370006f30120b8f93c00ff1000820000")!)
        expect(activeOC.coldTemperature == -13.1 && activeOC.isOverclock, "HCI active-OC == -13.1 & flag 0x80")

        // 3. Firmware version parsing (52 00 -> "0.5.5\0")
        expect(B8XProtocol.parseFirmwareVersion(Data(hexString: "302e352e3500")!) == "0.5.5", "firmware ASCII == 0.5.5")
        expect(B8XProtocol.parseFirmwareVersion(Data(hexString: "130012af")!) == nil, "non-firmware frame rejected")

        // 4. Verified fixed-power preset packets
        expect(try! B8XProtocol.levelCommand(from: preOC, command: .preset(.saving)).hexString == "2001912800005c2800", "preset 节能 == 2001912800005c2800")
        expect(try! B8XProtocol.levelCommand(from: preOC, command: .preset(.strong)).hexString == "20019b2d00005c2800", "preset 强劲 == 20019b2d00005c2800")
        expect(try! B8XProtocol.levelCommand(from: preOC, command: .preset(.strongest)).hexString == "2001af3900005c2800", "preset 极强 == 2001af3900005c2800")

        // 5. Verified smart presets & expert mode fine-tuning packets (2026-12-26 17:39 HCI snoop)
        expect(try! B8XProtocol.levelCommand(from: preOC, command: .smartPreset(.quiet)).hexString == "2000912800065c2800", "smart 静音 == 2000912800065c2800")
        expect(try! B8XProtocol.levelCommand(from: preOC, command: .smartPreset(.extreme)).hexString == "20009b2d00025c2800", "smart 极寒 == 20009b2d00025c2800")
        expect(try! B8XProtocol.levelCommand(from: preOC, command: .mode(.expert)).hexString == "200300000000000000", "mode expert == 200300000000000000")
        expect(try! B8XProtocol.levelCommand(from: preOC, command: .expertTargetTemp(1)).hexString == "2003af000001000000", "expert targetTemp 1 == 2003af000001000000")
        expect(try! B8XProtocol.levelCommand(from: preOC, command: .expertTargetTemp(3)).hexString == "2003af000003000000", "expert targetTemp 3 == 2003af000003000000")
        expect(try! B8XProtocol.levelCommand(from: preOC, command: .expertWindLimit(5400)).hexString == "2003af360000000000", "expert wind 5400 == 2003af360000000000")
        expect(try! B8XProtocol.levelCommand(from: preOC, command: .expertWindLimit(4000)).hexString == "2003af280000000000", "expert wind 4000 == 2003af280000000000")
        expect(B8XProtocol.quickSwitchCommand(mode: .expert).hexString == "2103", "quickSwitch expert == 2103")
        expect(B8XProtocol.quickSwitchCommand(mode: .smart).hexString == "2100", "quickSwitch smart == 2100")

        let smartQuietFrame = try! B8XProtocol.parseStatus(Data(hexString: "1300029128000604031101942300ff0c00020000")!)
        expect(smartQuietFrame.smartPreset == .quiet, "smartQuietFrame matches .quiet")
        let smartExtremeFrame = try! B8XProtocol.parseStatus(Data(hexString: "1300029b2d000204031101942300ff0c00020000")!)
        expect(smartExtremeFrame.smartPreset == .extreme, "smartExtremeFrame matches .extreme")

        // 6. Verified overclock & cold protection packets + flags
        expect(B8XProtocol.overclockCommand(enabled: true).hexString == "26010000", "overclock ON == 26010000")
        expect(B8XProtocol.overclockCommand(enabled: false).hexString == "26000000", "overclock OFF == 26000000")
        expect(B8XProtocol.coldProtectionCommand(enabled: true).hexString == "320001", "coldProtection ON == 320001")
        expect(B8XProtocol.coldProtectionCommand(enabled: false).hexString == "320000", "coldProtection OFF == 320000")
        let protOn = try! B8XProtocol.parseStatus(Data(hexString: "130012af390006f50521aff03a14ff1003030000")!)
        expect(protOn.coldProtectionEnabled == true && !protOn.isOverclock, "flag 0x03 => coldProt ON, OC OFF")
        expect(B8XProtocol.matchesConfirmation(before: deepOC, after: protOn, command: .coldProtection(true)), "confirms coldProtection ON")

        // 7. Verified LED mode packets + checksum19 + style edits
        expect(B8XProtocol.ledModeCommand(mode: .flowing).hexString == "5003000000000000000000000000000000000053", "LED flowing checksum 0x53")
        expect(B8XProtocol.ledModeCommand(mode: .breathing).hexString == "5005000000000000000000000000000000000055", "LED breathing checksum 0x55")
        expect(B8XProtocol.ledModeCommand(mode: .gradient).hexString == "5006000000000000000000000000000000000056", "LED gradient checksum 0x56")
        expect(B8XProtocol.ledModeCommand(mode: .switching).hexString == "5004000000000000000000000000000000000054", "LED switching checksum 0x54")
        expect(B8XProtocol.ledModeCommand(mode: .pulse).hexString == "5011000000000000000000000000000000000061", "LED pulse checksum 0x61")
        expect(B8XProtocol.ledModeCommand(mode: .solid).hexString == "500b00000000000000000000000000000000005b", "LED solid checksum 0x5b")
        expect(B8XProtocol.ledModeCommand(mode: .variableRotating).hexString == "500c00000000000000000000000000000000005c", "LED variableRotating checksum 0x5c")
        expect(B8XProtocol.ledModeCommand(mode: .rotating).hexString == "5010000000000000000000000000000000000060", "LED rotating checksum 0x60")

        let led51 = B8XProtocol.parseLEDConfig(Data(hexString: "5110080301ff0000ff1e00ff4a00000000640000")!)!
        expect(led51.mode == .rotating && led51.speed == .slow && led51.brightness == 100, "parse 0x51 rotating slow 100%")
        let ledFast = try! B8XProtocol.ledStyleCommand(mode: 0x10, speed: 0x03, brightness: 100, baseFrame: led51.rawBytes)
        expect(ledFast.hexString == "5010030301ff0000ff1e00ff4a00000000640030", "LED fast exact HCI match (0x30)")
        let ledMid = try! B8XProtocol.ledStyleCommand(mode: 0x10, speed: 0x05, brightness: 100, baseFrame: led51.rawBytes)
        expect(ledMid.hexString == "5010050301ff0000ff1e00ff4a00000000640032", "LED mid exact HCI match (0x32)")
        let ledLowBri = try! B8XProtocol.ledStyleCommand(mode: 0x10, speed: 0x05, brightness: 20, baseFrame: led51.rawBytes)
        expect(ledLowBri.hexString == "5010050301ff0000ff1e00ff4a000000001400e2", "LED low bri exact HCI match (0xe2)")

        // 8. Verified auto-off timer packets & remaining seconds
        let timerOnce1m = try! B8XProtocol.timerCommand(.init(isRepeat: false, enabled: true, hours: 0, minutes: 1))
        expect(timerOnce1m.hexString == "6000010001", "timer once 00:01 == 6000010001")
        let timerStatus = B8XProtocol.parseTimerConfig(Data(hexString: "6100010001000000000000000000000000000000")!)!
        expect(!timerStatus.isRepeat && timerStatus.enabled && timerStatus.hours == 0 && timerStatus.minutes == 1, "parse 0x61 timer")
        let timerActiveFrame = try! B8XProtocol.parseStatus(Data(hexString: "130012af390006f40421afef3900ff10034a003c")!)
        expect(timerActiveFrame.isTimerActive && timerActiveFrame.timerRemainingSeconds == 60, "timer active 60s remaining")
        expectThrows("reject enabled 00:00 timer") {
            _ = try B8XProtocol.timerCommand(.init(isRepeat: false, enabled: true, hours: 0, minutes: 0))
        }

        // 9. Safety bounds
        for invalidWind in [3900, 4050, 5800] {
            expectThrows("reject invalid wind \(invalidWind)") {
                _ = try B8XProtocol.levelCommand(from: status, command: .wind(invalidWind))
            }
        }
        for invalidCold in [0, 91, 176, 230] {
            expectThrows("reject invalid cold \(invalidCold)") {
                _ = try B8XProtocol.levelCommand(from: status, command: .cold(invalidCold))
            }
        }
        expectThrows("reject unverified mode 4") {
            var bad = [UInt8](frame)
            bad[2] = 0x42
            let s = try B8XProtocol.parseStatus(Data(bad))
            _ = try B8XProtocol.levelCommand(from: s, command: .cold(144))
        }

        // 10. Per-mode default LED mapping
        expect(B8XProtocol.Mode.smart.defaultLEDMode == .variableRotating, "smart default LED == variableRotating (0x0c)")
        expect(B8XProtocol.Mode.fixed.defaultLEDMode == .rotating, "fixed default LED == rotating (0x10)")
        expect(B8XProtocol.Mode.expert.defaultLEDMode == .rotating, "expert default LED == rotating (0x10)")

        print("\nResults: \(passed) passed, \(failed) failed")
        exit(failed == 0 ? 0 : 1)
    }
}
