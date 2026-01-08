//! Launch Board Core - Zig側のコアロジック
//! SwiftUI側からC ABI経由で呼び出される

const std = @import("std");

/// アプリケーション状態
pub const AppState = struct {
    visible: bool = false,
    input_buffer: [256]u8 = [_]u8{0} ** 256,
    input_len: usize = 0,

    pub fn init() AppState {
        return .{};
    }

    pub fn toggleVisibility(self: *AppState) void {
        self.visible = !self.visible;
        if (!self.visible) {
            self.clearInput();
        }
    }

    pub fn setVisible(self: *AppState, visible: bool) void {
        self.visible = visible;
        if (!visible) {
            self.clearInput();
        }
    }

    pub fn isVisible(self: *const AppState) bool {
        return self.visible;
    }

    pub fn setInput(self: *AppState, input: []const u8) void {
        const len = @min(input.len, self.input_buffer.len - 1);
        @memcpy(self.input_buffer[0..len], input[0..len]);
        self.input_buffer[len] = 0;
        self.input_len = len;
    }

    pub fn getInput(self: *const AppState) []const u8 {
        return self.input_buffer[0..self.input_len];
    }

    pub fn clearInput(self: *AppState) void {
        @memset(&self.input_buffer, 0);
        self.input_len = 0;
    }
};

// グローバル状態（C ABI用）
var global_state: ?AppState = null;

// ============================================
// C ABI エクスポート関数
// ============================================

/// 初期化
export fn lb_init() bool {
    if (global_state != null) {
        return false; // 既に初期化済み
    }
    global_state = AppState.init();
    return true;
}

/// 終了処理
export fn lb_deinit() void {
    global_state = null;
}

/// 表示/非表示をトグル
export fn lb_toggle_visibility() void {
    if (global_state) |*state| {
        state.toggleVisibility();
    }
}

/// 表示状態を取得
export fn lb_is_visible() bool {
    if (global_state) |state| {
        return state.isVisible();
    }
    return false;
}

/// 入力内容を取得（ポインタと長さを返す）
export fn lb_get_input(out_len: *usize) ?[*]const u8 {
    if (global_state) |state| {
        const input = state.getInput();
        out_len.* = input.len;
        return input.ptr;
    }
    out_len.* = 0;
    return null;
}

/// 入力内容を設定
export fn lb_set_input(input: [*]const u8, len: usize) void {
    if (global_state) |*state| {
        state.setInput(input[0..len]);
    }
}

/// 入力をクリア
export fn lb_clear_input() void {
    if (global_state) |*state| {
        state.clearInput();
    }
}

// ============================================
// テスト
// ============================================

test "AppState initialization" {
    var state = AppState.init();
    try std.testing.expect(!state.isVisible());
    try std.testing.expectEqual(@as(usize, 0), state.getInput().len);
}

test "AppState toggle visibility" {
    var state = AppState.init();
    try std.testing.expect(!state.isVisible());

    state.toggleVisibility();
    try std.testing.expect(state.isVisible());

    state.toggleVisibility();
    try std.testing.expect(!state.isVisible());
}

test "AppState input handling" {
    var state = AppState.init();

    state.setInput("hello");
    try std.testing.expectEqualStrings("hello", state.getInput());

    state.setInput("world");
    try std.testing.expectEqualStrings("world", state.getInput());

    state.clearInput();
    try std.testing.expectEqual(@as(usize, 0), state.getInput().len);
}

test "visibility toggle clears input" {
    var state = AppState.init();
    state.setInput("test");
    state.toggleVisibility(); // visible = true
    try std.testing.expectEqualStrings("test", state.getInput());

    state.toggleVisibility(); // visible = false → input cleared
    try std.testing.expectEqual(@as(usize, 0), state.getInput().len);
}
