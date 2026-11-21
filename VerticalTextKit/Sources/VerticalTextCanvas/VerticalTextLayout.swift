import Foundation

/// 執筆エリアの寸法計算。ビューから独立した純粋な値型で、単体テスト可能。
///
/// 執筆エリアは左側にテキスト、右側に固定幅のルーラーを置く。テキストは右端の 1 行目から左へ向かって進む。
public struct VerticalTextLayout: Equatable, Sendable {
    /// ルーラーの固定幅。
    public static let rulerWidth: CGFloat = 60
    /// 行（列）と行の間隔。
    public static let columnPitch: CGFloat = 24
    /// 1 行目と右端との余白。
    public static let firstLineTrailingGutter: CGFloat = 2
    /// 1 文字目の上端オフセット。
    public static let firstCharacterTopOffset: CGFloat = 8

    static let minimumFontSize: CGFloat = 8
    static let minimumWritingWidth: CGFloat = 320
    static let minimumWritingHeight: CGFloat = 240
    static let writingWidthPadding: CGFloat = 48
    static let extraVisibleLineCount = 2

    /// ルーラーを除いたテキスト表示領域の幅。
    public let viewportWidth: CGFloat
    /// 1 文字分の高さ。
    public let lineHeight: CGFloat
    /// `lineHeight` から算出したフォントサイズ。
    public let fontSize: CGFloat
    /// 1 行（縦方向）の長さ。`VerticalTextInput.lineLength` に渡す。
    public let lineLength: CGFloat
    /// テキスト入力ビューの幅。
    public let writingWidth: CGFloat
    /// テキスト入力ビューの高さ。
    public let writingHeight: CGFloat
    /// 右寄せするための左側スペーサー幅。
    public let leadingSpacer: CGFloat

    /// - Parameters:
    ///   - size: ステータスバーを除いた執筆エリア全体のサイズ。
    ///   - grid: マス目の設定。
    ///   - lineCount: 現在のテキストの行数。表示する行数の下限を決めるために使う。
    public init(size: CGSize, grid: VerticalTextGrid, lineCount: Int) {
        let viewportWidth = Self.viewportWidth(for: size)
        let lineHeight = size.height / CGFloat(grid.charactersPerLine + 1)
        let visibleLineCount = max(grid.linesPerPage, lineCount + Self.extraVisibleLineCount)
        let writingWidth = max(
            Self.minimumWritingWidth,
            CGFloat(visibleLineCount) * Self.columnPitch + Self.writingWidthPadding
        )

        self.viewportWidth = viewportWidth
        self.lineHeight = lineHeight
        fontSize = max(Self.minimumFontSize, lineHeight * 0.999)
        lineLength = CGFloat(grid.charactersPerLine) * lineHeight
        self.writingWidth = writingWidth
        writingHeight = max(Self.minimumWritingHeight, lineLength)
        leadingSpacer = max(0, viewportWidth - writingWidth - Self.firstLineTrailingGutter)
    }

    /// ルーラーを除いたテキスト表示領域の幅。
    public static func viewportWidth(for size: CGSize) -> CGFloat {
        max(0, size.width - rulerWidth)
    }
}
