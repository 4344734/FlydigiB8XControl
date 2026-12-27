import SwiftUI
import AppKit

@main
struct FlydigiB8XApp: App {
    private static let sharedManager = B8XBluetoothManager()
    @ObservedObject private var manager = sharedManager
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    init() {
        appDelegate.manager = Self.sharedManager
    }

    var body: some Scene {
        Window("飞智 B8X", id: "main") {
            ContentView(manager: manager)
                .onAppear {
                    appDelegate.manager = manager
                }
        }
        .windowResizability(.contentMinSize)
        .defaultSize(width: 820, height: 680)
        .commands {
            CommandMenu("设备") {
                Button("刷新状态") {
                    manager.refreshNow()
                }
                .keyboardShortcut("r", modifiers: .command)
                .disabled(!manager.connectionState.isConnected || manager.isBusy)

                Button(manager.connectionState.isConnected ? "断开连接" : "扫描设备") {
                    if manager.connectionState.isConnected {
                        manager.disconnect(userInitiated: true)
                    } else {
                        manager.startScan()
                    }
                }
                .keyboardShortcut("k", modifiers: .command)

                Divider()

                Button("切换灯效") {
                    if let current = manager.status?.light {
                        manager.send(.light(!current))
                    }
                }
                .keyboardShortcut("l", modifiers: .command)
                .disabled(!manager.connectionState.isConnected || manager.status == nil || manager.isBusy)

                Divider()

                ForEach(Array(AppTab.allCases.enumerated()), id: \.element.id) { idx, tab in
                    Button("切换至\(tab.title)") {
                        manager.selectedTab = tab
                    }
                    .keyboardShortcut(KeyEquivalent(Character("\(idx + 1)")), modifiers: .command)
                }
            }

            CommandMenu("视图") {
                Picker("界面风格", selection: $manager.visualStyle) {
                    ForEach(AppVisualStyle.allCases) { style in
                        Text(style.title).tag(style)
                    }
                }
            }
        }

        MenuBarExtra {
            MenuBarPopoverView(manager: manager)
        } label: {
            if manager.connectionState.isConnected, let cold = manager.status?.coldTemperature {
                Text(String(format: "%.1f°", cold))
                    .monospacedDigit()
            } else {
                Image(systemName: "snowflake")
            }
        }
        .menuBarExtraStyle(.window)
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    weak var manager: B8XBluetoothManager?
    private let launchedSilently = CommandLine.arguments.contains("--silent")
    private var suppressUntil: Date = .distantPast
    private var suppressTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard launchedSilently else { return }
        NSApp.setActivationPolicy(.accessory)
        suppressUntil = Date().addingTimeInterval(2.5)
        hideMainWindows()

        // Catch SwiftUI's async window restoration right after launch.
        suppressTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] timer in
            Task { @MainActor [weak self] in
                guard let self else {
                    timer.invalidate()
                    return
                }
                self.hideMainWindows()
                if Date() >= self.suppressUntil {
                    timer.invalidate()
                    self.suppressTimer = nil
                }
            }
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showMainWindow()
        return true
    }

    func applicationWillTerminate(_ notification: Notification) {
        manager?.disconnect(userInitiated: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func hideMainWindows() {
        for window in NSApp.windows {
            if window.identifier?.rawValue == "main" || window.title == "飞智 B8X" {
                window.orderOut(nil)
            }
        }
    }

    func showMainWindow() {
        suppressTimer?.invalidate()
        suppressTimer = nil
        suppressUntil = .distantPast
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        if let win = NSApp.windows.first(where: { $0.identifier?.rawValue == "main" || $0.title == "飞智 B8X" }) {
            win.makeKeyAndOrderFront(nil)
        }
    }
}
