import AppKit
import SwiftUI

/// `NSTextView` を縦書きレイアウトで表示する SwiftUI ラッパー。
///
/// 2 種類の更新経路を持つ。
/// - `text` の Binding: 1 文字入力するごとに即時更新される（IME 未確定文字列は含まない）。
/// - `commitText`: 編集の「確定」時に呼ばれる。フォーカス喪失、ウィンドウの非キー化、
///   アプリの非アクティブ化、`VerticalTextCommitController.commitEditing()` の呼び出し、
///   およびビューの破棄時に、IME の未確定文字列を確定したうえで 1 回だけ通知する。
///   前回確定時と同じ内容なら呼ばれない。
///
/// 保存などの副作用は `commitText` 側に、プレビューや文字数表示などの即時反映は `text` 側に結びつけることを想定している。
public struct VerticalTextInput: NSViewRepresentable {
    @Binding var text: String
    let isEditable: Bool
    let focusRequestID: Int
    let lineLength: CGFloat
    let style: VerticalTextStyle
    let commitController: VerticalTextCommitController
    let commitText: (String) -> Void

    /// - Parameters:
    ///   - text: 表示・編集する文字列。
    ///   - isEditable: `false` の場合は選択のみ可能な読み取り専用になる。
    ///   - focusRequestID: 値が変化するたびにこの入力ビューへフォーカスを移す。
    ///   - lineLength: 1 行（縦方向）の最大長。ポイント単位。
    ///   - style: フォント設定。
    ///   - commitController: 外部から編集確定を要求するためのハンドル。
    ///   - commitText: 編集確定時に確定後の全文で呼ばれる。
    public init(
        text: Binding<String>,
        isEditable: Bool = true,
        focusRequestID: Int = 0,
        lineLength: CGFloat,
        style: VerticalTextStyle,
        commitController: VerticalTextCommitController,
        commitText: @escaping (String) -> Void
    ) {
        _text = text
        self.isEditable = isEditable
        self.focusRequestID = focusRequestID
        self.lineLength = lineLength
        self.style = style
        self.commitController = commitController
        self.commitText = commitText
    }

    public func makeCoordinator() -> Coordinator {
        Coordinator(text: $text, commitText: commitText)
    }

    public func makeNSView(context: Context) -> NSTextView {
        let textView = NSTextView(frame: .zero)
        textView.delegate = context.coordinator
        textView.string = text
        textView.drawsBackground = false
        textView.isRichText = false
        textView.importsGraphics = false
        textView.allowsUndo = true
        textView.isEditable = isEditable
        textView.isSelectable = true
        configureTextColors(textView)
        textView.font = style.resolvedFont()
        textView.layoutManager?.usesFontLeading = false
        textView.textContainerInset = .zero
        textView.setLayoutOrientation(.vertical)
        textView.isHorizontallyResizable = false
        textView.isVerticallyResizable = false
        textView.textContainer?.containerSize = NSSize(
            width: 0,
            height: lineLength
        )
        textView.textContainer?.heightTracksTextView = false
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.lineFragmentPadding = 0

        context.coordinator.textView = textView
        context.coordinator.lastFocusRequestID = focusRequestID
        context.coordinator.registerCommitController(commitController, for: textView)

        DispatchQueue.main.async {
            context.coordinator.updateObservedWindow(for: textView)
            textView.window?.makeFirstResponder(textView)
        }

        return textView
    }

    public func updateNSView(_ textView: NSTextView, context: Context) {
        context.coordinator.commitText = commitText
        context.coordinator.registerCommitController(commitController, for: textView)
        context.coordinator.updateObservedWindow(for: textView)

        if textView.string != text {
            let selectedRanges = textView.selectedRanges
            textView.string = text
            textView.selectedRanges = selectedRanges
        }

        textView.isEditable = isEditable
        configureTextColors(textView)
        textView.font = style.resolvedFont()
        textView.layoutManager?.usesFontLeading = false
        textView.textContainerInset = .zero
        textView.textContainer?.containerSize = NSSize(
            width: max(textView.bounds.width, style.fontSize * 4),
            height: lineLength
        )
        textView.textContainer?.lineFragmentPadding = 0
        textView.textContainer?.heightTracksTextView = false
        textView.textContainer?.widthTracksTextView = true

        if context.coordinator.lastFocusRequestID != focusRequestID {
            context.coordinator.lastFocusRequestID = focusRequestID
            DispatchQueue.main.async {
                textView.window?.makeFirstResponder(textView)
            }
        }
    }

    public static func dismantleNSView(_ textView: NSTextView, coordinator: Coordinator) {
        coordinator.commitEditing(from: textView)
        coordinator.unregisterCommitController()
        coordinator.stopObservingWindow()
    }

    private func configureTextColors(_ textView: NSTextView) {
        textView.textColor = .textColor
        textView.insertionPointColor = .textColor
        textView.typingAttributes[.foregroundColor] = NSColor.textColor
    }

    @MainActor
    public final class Coordinator: NSObject, NSTextViewDelegate {
        @Binding var text: String
        var commitText: (String) -> Void
        weak var textView: NSTextView?
        var lastFocusRequestID = 0
        private var lastCommittedText: String
        private weak var commitController: VerticalTextCommitController?
        private weak var observedWindow: NSWindow?

        init(text: Binding<String>, commitText: @escaping (String) -> Void) {
            _text = text
            self.commitText = commitText
            lastCommittedText = text.wrappedValue
            super.init()
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(applicationWillResignActive(_:)),
                name: NSApplication.willResignActiveNotification,
                object: nil
            )
        }

        deinit {
            NotificationCenter.default.removeObserver(self)
        }

        func registerCommitController(
            _ commitController: VerticalTextCommitController,
            for textView: NSTextView
        ) {
            self.commitController = commitController
            commitController.commitHandler = { [weak self, weak textView] in
                guard let self, let textView else { return }
                self.commitEditing(from: textView)
            }
        }

        func unregisterCommitController() {
            commitController?.commitHandler = nil
            commitController = nil
        }

        func updateObservedWindow(for textView: NSTextView) {
            guard observedWindow !== textView.window else { return }

            if let observedWindow {
                NotificationCenter.default.removeObserver(
                    self,
                    name: NSWindow.didResignKeyNotification,
                    object: observedWindow
                )
            }

            observedWindow = textView.window

            if let observedWindow {
                NotificationCenter.default.addObserver(
                    self,
                    selector: #selector(windowDidResignKey(_:)),
                    name: NSWindow.didResignKeyNotification,
                    object: observedWindow
                )
            }
        }

        func stopObservingWindow() {
            if let observedWindow {
                NotificationCenter.default.removeObserver(
                    self,
                    name: NSWindow.didResignKeyNotification,
                    object: observedWindow
                )
            }
            observedWindow = nil
        }

        public func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            text = textView.string
        }

        public func textShouldEndEditing(_ textObject: NSText) -> Bool {
            guard let textView = textObject as? NSTextView else { return true }
            commitEditing(from: textView)
            return true
        }

        public func textDidEndEditing(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            commitEditing(from: textView)
        }

        func commitEditing(from textView: NSTextView) {
            // IME composition can still be marked text when focus leaves the editor.
            if textView.hasMarkedText() {
                textView.unmarkText()
            }

            let committedText = textView.string
            if text != committedText {
                text = committedText
            }
            guard lastCommittedText != committedText else { return }

            lastCommittedText = committedText
            commitText(committedText)
        }

        @objc private func windowDidResignKey(_: Notification) {
            guard let textView else { return }
            commitEditing(from: textView)
        }

        @objc private func applicationWillResignActive(_: Notification) {
            guard let textView else { return }
            commitEditing(from: textView)
        }
    }
}
