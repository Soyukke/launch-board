import Cocoa
import SwiftUI
import Carbon.HIToolbox

class AppDelegate: NSObject, NSApplicationDelegate {
    var floatingWindow: NSWindow?
    var hostingView: NSHostingView<InputBarView>?
    var hotKeyRef: EventHotKeyRef?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Zigコアを初期化
        lb_init()
        
        // フローティングウィンドウを作成
        setupFloatingWindow()
        
        // グローバルホットキーを登録 (Cmd + Ctrl + Space)
        registerGlobalHotKey()
        
        // Dockにアイコンを表示
        NSApp.setActivationPolicy(.regular)
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        // ホットキーを解除
        unregisterGlobalHotKey()
        
        // Zigコアを終了
        lb_deinit()
    }
    
    // MARK: - Floating Window
    
    private func setupFloatingWindow() {
        let contentView = InputBarView(onDismiss: { [weak self] in
            self?.hideWindow()
        })
        
        let hostingView = NSHostingView(rootView: contentView)
        self.hostingView = hostingView
        
        // ウィンドウサイズ
        let windowWidth: CGFloat = 600
        let windowHeight: CGFloat = 60
        
        // 画面中央に配置
        guard let screen = NSScreen.main else { return }
        let screenFrame = screen.frame
        let windowX = (screenFrame.width - windowWidth) / 2
        let windowY = (screenFrame.height - windowHeight) / 2 + 200 // 少し上に
        
        let window = NSWindow(
            contentRect: NSRect(x: windowX, y: windowY, width: windowWidth, height: windowHeight),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        
        window.contentView = hostingView
        window.isOpaque = false
        window.backgroundColor = .clear
        window.level = .floating
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        window.isMovableByWindowBackground = false
        
        self.floatingWindow = window
    }
    
    func toggleWindow() {
        lb_toggle_visibility()
        
        if lb_is_visible() {
            showWindow()
        } else {
            hideWindow()
        }
    }
    
    private func showWindow() {
        guard let window = floatingWindow else { return }
        
        // ウィンドウを再生成して最新の状態を反映
        let contentView = InputBarView(onDismiss: { [weak self] in
            self?.hideWindow()
        })
        hostingView?.rootView = contentView
        
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    
    private func hideWindow() {
        if lb_is_visible() {
            lb_toggle_visibility()
        }
        floatingWindow?.orderOut(nil)
        lb_clear_input()
    }
    
    // MARK: - Global Hot Key
    
    private func registerGlobalHotKey() {
        // Cmd + Space のホットキーを登録
        var hotKeyID = EventHotKeyID()
        hotKeyID.signature = OSType(0x4C42_484B) // "LBHK"
        hotKeyID.id = 1
        
        var eventType = EventTypeSpec()
        eventType.eventClass = OSType(kEventClassKeyboard)
        eventType.eventKind = UInt32(kEventHotKeyPressed)
        
        // イベントハンドラをインストール
        let status = InstallEventHandler(
            GetApplicationEventTarget(),
            { (_, event, userData) -> OSStatus in
                guard let userData = userData else { return noErr }
                let appDelegate = Unmanaged<AppDelegate>.fromOpaque(userData).takeUnretainedValue()
                appDelegate.toggleWindow()
                return noErr
            },
            1,
            &eventType,
            Unmanaged.passUnretained(self).toOpaque(),
            nil
        )
        
        if status != noErr {
            print("Failed to install event handler: \(status)")
            return
        }
        
        // Cmd + Ctrl + Space を登録
        let registerStatus = RegisterEventHotKey(
            UInt32(kVK_Space),
            UInt32(cmdKey | controlKey),
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )
        
        if registerStatus != noErr {
            print("Failed to register hot key: \(registerStatus)")
            print("Note: Cmd+Space may conflict with Spotlight. Consider using a different shortcut.")
        }
    }
    
    private func unregisterGlobalHotKey() {
        if let hotKeyRef = hotKeyRef {
            UnregisterEventHotKey(hotKeyRef)
        }
    }
}
