import Foundation

/// `VerticalTextInput` に対して「いま編集中の内容を確定せよ」と外部から指示するためのハンドル。
///
/// 保存ボタンや画面遷移の直前に `commitEditing()` を呼ぶと、IME の未確定文字列を確定したうえで
/// `VerticalTextInput` の `commitText` が呼ばれる。フォーカス喪失やウィンドウの非アクティブ化による
/// 自動確定と同じ経路を通るため、確定内容は常に一致する。
@MainActor
public final class VerticalTextCommitController {
    var commitHandler: (() -> Void)?

    public init() {}

    /// 現在紐づいている入力ビューの編集内容を確定する。入力ビューが未登録なら何もしない。
    public func commitEditing() {
        commitHandler?()
    }
}
