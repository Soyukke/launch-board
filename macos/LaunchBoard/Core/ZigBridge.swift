import Foundation

// Zig Core Bridge
// launch_board.hで定義された関数をSwiftから呼び出す

@_silgen_name("lb_init")
func lb_init() -> Bool

@_silgen_name("lb_deinit")
func lb_deinit()

@_silgen_name("lb_toggle_visibility")
func lb_toggle_visibility()

@_silgen_name("lb_is_visible")
func lb_is_visible() -> Bool

@_silgen_name("lb_get_input")
func lb_get_input(_ outLen: UnsafeMutablePointer<Int>) -> UnsafePointer<CChar>?

@_silgen_name("lb_set_input")
func lb_set_input(_ input: UnsafePointer<CChar>, _ len: Int)

@_silgen_name("lb_clear_input")
func lb_clear_input()

// Swift-friendly wrapper
struct LaunchBoardCore {
    static func initialize() -> Bool {
        return lb_init()
    }
    
    static func deinitialize() {
        lb_deinit()
    }
    
    static func toggleVisibility() {
        lb_toggle_visibility()
    }
    
    static var isVisible: Bool {
        return lb_is_visible()
    }
    
    static func getInput() -> String {
        var len: Int = 0
        guard let ptr = lb_get_input(&len), len > 0 else {
            return ""
        }
        return String(cString: ptr)
    }
    
    static func setInput(_ text: String) {
        text.withCString { cString in
            lb_set_input(cString, text.utf8.count)
        }
    }
    
    static func clearInput() {
        lb_clear_input()
    }
}
