import SwiftUI
import VerticalTextInput

/// 縦書きの執筆エリア。右端から左へ進むスクロール可能なテキスト入力と、右側のルーラーで構成される。
///
/// 配色は環境の `verticalTextTheme` から取得する。マス目は `VerticalTextGrid` で指定し、
/// 利用側のドメインモデルには依存しない。
public struct VerticalWritingAreaView: View {
    @Environment(\.verticalTextTheme) private var theme

    let size: CGSize
    let grid: VerticalTextGrid
    let lineCount: Int
    @Binding var text: String
    let isEditable: Bool
    let focusRequestID: Int
    let fontName: String?
    let commitController: VerticalTextCommitController
    let commitText: (String) -> Void

    /// - Parameters:
    ///   - size: この執筆エリアに割り当てる全体サイズ（ルーラー込み）。
    ///   - grid: マス目の設定。
    ///   - lineCount: 現在のテキストの行数。表示幅の下限を決めるために使う。
    ///   - text: 表示・編集する文字列。
    ///   - isEditable: `false` の場合は読み取り専用バッジを表示し、入力を受け付けない。
    ///   - focusRequestID: 値が変化するたびに入力ビューへフォーカスを移す。
    ///   - fontName: 本文フォント名。`nil` の場合はシステムフォント。
    ///   - commitController: 外部から編集確定を要求するためのハンドル。
    ///   - commitText: 編集確定時に確定後の全文で呼ばれる。
    public init(
        size: CGSize,
        grid: VerticalTextGrid,
        lineCount: Int,
        text: Binding<String>,
        isEditable: Bool = true,
        focusRequestID: Int = 0,
        fontName: String? = VerticalTextStyle.defaultFontName,
        commitController: VerticalTextCommitController,
        commitText: @escaping (String) -> Void
    ) {
        self.size = size
        self.grid = grid
        self.lineCount = lineCount
        _text = text
        self.isEditable = isEditable
        self.focusRequestID = focusRequestID
        self.fontName = fontName
        self.commitController = commitController
        self.commitText = commitText
    }

    public var body: some View {
        HStack(spacing: 0) {
            ZStack(alignment: .topTrailing) {
                theme.writingAreaBackground

                writingEditor

                if !isEditable {
                    readOnlyOverlay
                }
            }

            VerticalRulerView(
                availableHeight: size.height,
                markerCount: grid.charactersPerLine
            )
            .frame(width: VerticalTextLayout.rulerWidth)
        }
    }

    private var writingEditor: some View {
        let layout = VerticalTextLayout(size: size, grid: grid, lineCount: lineCount)

        return ScrollView([.horizontal, .vertical], showsIndicators: false) {
            HStack(alignment: .top, spacing: 0) {
                Spacer(minLength: layout.leadingSpacer)

                VerticalTextInput(
                    text: $text,
                    isEditable: isEditable,
                    focusRequestID: focusRequestID,
                    lineLength: layout.lineLength,
                    style: VerticalTextStyle(fontName: fontName, fontSize: layout.fontSize),
                    commitController: commitController,
                    commitText: commitText
                )
                .frame(width: layout.writingWidth, height: layout.writingHeight)
                .offset(y: VerticalTextLayout.firstCharacterTopOffset)

                Color.clear
                    .frame(width: VerticalTextLayout.firstLineTrailingGutter)
            }
            .frame(
                minWidth: layout.viewportWidth,
                minHeight: max(0, size.height),
                alignment: .topLeading
            )
        }
        .defaultScrollAnchor(.topTrailing)
    }

    private var readOnlyOverlay: some View {
        Text("readOnly", bundle: .module)
            .font(.caption.weight(.semibold))
            .foregroundStyle(theme.readOnlyBadgeForeground)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(theme.readOnlyBadgeBackground, in: RoundedRectangle(cornerRadius: 8))
            .padding(.top, 18)
            .padding(.trailing, 84)
    }
}
