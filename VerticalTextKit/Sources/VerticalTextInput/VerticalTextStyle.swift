import AppKit
import Foundation

/// 縦書き入力の文字描画に関する設定値。
public struct VerticalTextStyle: Equatable, Sendable {
    /// 既定で使用する明朝体のフォント名。
    public static let defaultFontName = "Hiragino Mincho ProN"

    /// 使用するフォント名。`nil` または解決できない名前の場合はシステムフォントにフォールバックする。
    public var fontName: String?
    public var fontSize: CGFloat

    public init(
        fontName: String? = VerticalTextStyle.defaultFontName,
        fontSize: CGFloat
    ) {
        self.fontName = fontName
        self.fontSize = fontSize
    }

    /// 設定値から `NSFont` を解決する。名前が解決できない場合はシステムフォントを返す。
    public func resolvedFont() -> NSFont {
        if let fontName, let font = NSFont(name: fontName, size: fontSize) {
            return font
        }
        return NSFont.systemFont(ofSize: fontSize)
    }
}
