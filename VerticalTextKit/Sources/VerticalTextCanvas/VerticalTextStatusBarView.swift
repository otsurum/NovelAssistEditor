import SwiftUI

/// カーソル位置と文字数を表示するステータスバー。
public struct VerticalTextStatusBarView: View {
    public static let height: CGFloat = 24

    @Environment(\.verticalTextTheme) private var theme

    let cursorLine: Int
    let cursorColumn: Int
    let characterCount: Int

    public init(cursorLine: Int, cursorColumn: Int, characterCount: Int) {
        self.cursorLine = cursorLine
        self.cursorColumn = cursorColumn
        self.characterCount = characterCount
    }

    public var body: some View {
        HStack(spacing: 16) {
            Text(positionText)

            Spacer()

            Text(characterCountText)
        }
        .font(.system(size: 12, weight: .medium).monospacedDigit())
        .padding(.horizontal, 8)
        .frame(height: Self.height)
        .foregroundStyle(theme.statusBarForeground.opacity(0.82))
        .background(theme.statusBarBackground)
    }

    private var positionText: String {
        String(
            localized: "statusBar.position",
            defaultValue: "行: \(cursorLine) 列: \(cursorColumn)",
            bundle: .module
        )
    }

    private var characterCountText: String {
        String(
            localized: "statusBar.characterCount",
            defaultValue: "\(characterCount) 文字",
            bundle: .module
        )
    }
}
