import SwiftUI

struct InputBarView: View {
    @State private var inputText: String = ""
    @FocusState private var isFocused: Bool
    
    var onDismiss: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 20))
                .foregroundColor(.secondary)
            
            TextField("Type a command or search...", text: $inputText)
                .textFieldStyle(.plain)
                .font(.system(size: 20))
                .focused($isFocused)
                .onSubmit {
                    handleSubmit()
                }
                .onChange(of: inputText) { _, newValue in
                    // Zigコアに入力を同期
                    syncInputToCore(newValue)
                }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 10)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.2), lineWidth: 1)
        )
        .onAppear {
            isFocused = true
            inputText = ""
        }
        .onExitCommand {
            // ESCキーで閉じる
            onDismiss()
        }
        .background(KeyEventHandler(onEscape: onDismiss))
    }
    
    private func handleSubmit() {
        // TODO: コマンド実行処理
        print("Submitted: \(inputText)")
        onDismiss()
    }
    
    private func syncInputToCore(_ text: String) {
        text.withCString { cString in
            lb_set_input(cString, text.utf8.count)
        }
    }
}

// ESCキーを確実にハンドリングするためのヘルパー
struct KeyEventHandler: NSViewRepresentable {
    var onEscape: () -> Void
    
    func makeNSView(context: Context) -> KeyView {
        let view = KeyView()
        view.onEscape = onEscape
        return view
    }
    
    func updateNSView(_ nsView: KeyView, context: Context) {
        nsView.onEscape = onEscape
    }
    
    class KeyView: NSView {
        var onEscape: (() -> Void)?
        
        override var acceptsFirstResponder: Bool { true }
        
        override func keyDown(with event: NSEvent) {
            if event.keyCode == 53 { // ESC key
                onEscape?()
            } else {
                super.keyDown(with: event)
            }
        }
    }
}

#Preview {
    InputBarView(onDismiss: {})
        .frame(width: 600)
        .padding()
}
