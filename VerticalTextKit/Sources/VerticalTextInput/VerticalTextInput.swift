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
///
/// 編集の監視と確定判定は `VerticalTextInput+Coordinator.swift` の `Coordinator` が担う。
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
        textView.isSelectable = true
        textView.setLayoutOrientation(.vertical)
        textView.isHorizontallyResizable = false
        textView.isVerticallyResizable = false
        applyAppearance(to: textView, containerWidth: 0)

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

        applyAppearance(
            to: textView,
            containerWidth: max(textView.bounds.width, style.fontSize * 4)
        )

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

    /// 編集可否・配色・フォント・テキストコンテナを現在の設定に合わせる。
    /// 生成時と更新時で `containerWidth` だけが異なる。
    private func applyAppearance(to textView: NSTextView, containerWidth: CGFloat) {
        textView.isEditable = isEditable
        textView.textColor = .textColor
        textView.insertionPointColor = .textColor
        textView.typingAttributes[.foregroundColor] = NSColor.textColor
        textView.font = style.resolvedFont()
        textView.layoutManager?.usesFontLeading = false
        textView.textContainerInset = .zero
        textView.textContainer?.containerSize = NSSize(
            width: containerWidth,
            height: lineLength
        )
        textView.textContainer?.lineFragmentPadding = 0
        textView.textContainer?.heightTracksTextView = false
        textView.textContainer?.widthTracksTextView = true
    }
}
