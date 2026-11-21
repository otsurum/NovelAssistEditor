import Foundation

/// 原稿用紙のマス目の設定。「1 行あたりの文字数」と「1 ページあたりの行数」を持つ。
///
/// 利用側のドメインモデルがどのような行・ページ構造を持っていても、この 2 つの整数に落として渡す。
public struct VerticalTextGrid: Hashable, Sendable {
    /// 縦方向に並ぶ 1 行あたりの文字数。1 以上。
    public let charactersPerLine: Int
    /// 横方向に並ぶ 1 ページあたりの行数。1 以上。
    public let linesPerPage: Int

    /// 1 未満の値は 1 に丸められる。
    public init(charactersPerLine: Int, linesPerPage: Int) {
        self.charactersPerLine = max(1, charactersPerLine)
        self.linesPerPage = max(1, linesPerPage)
    }
}
