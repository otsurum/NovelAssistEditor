import AppKit
import SwiftUI

public extension VerticalTextInput {
    /// `NSTextView` の編集を監視し、即時反映（`text`）と確定通知（`commitText`）を振り分ける。
    ///
    /// 確定の契機はフォーカス喪失、ウィンドウの非キー化、アプリの非アクティブ化、
    /// `VerticalTextCommitController.commitEditing()` の呼び出し、ビューの破棄。
    @MainActor
    final class Coordinator: NSObject, NSTextViewDelegate {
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

        // MARK: - 外部からの確定要求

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

        // MARK: - ウィンドウの監視

        func updateObservedWindow(for textView: NSTextView) {
            guard observedWindow !== textView.window else { return }

            stopObservingWindow()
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

        // MARK: - NSTextViewDelegate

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

        // MARK: - 確定処理

        /// IME の未確定文字列を確定したうえで、前回と内容が変わっていれば `commitText` を 1 回だけ呼ぶ。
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
