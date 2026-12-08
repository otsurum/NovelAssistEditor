import SwiftUI

/// 執筆エリア・ルーラー・ステータスバーの配色。
///
/// `View.verticalTextTheme(_:)` で環境に注入する。未指定時は `VerticalTextTheme.default` が使われる。
public struct VerticalTextTheme: Equatable, Sendable {
    public var writingAreaBackground: Color
    public var rulerBackground: Color
    public var rulerForeground: Color
    public var statusBarBackground: Color
    public var statusBarForeground: Color
    public var readOnlyBadgeBackground: Color
    public var readOnlyBadgeForeground: Color

    public init(
        writingAreaBackground: Color,
        rulerBackground: Color,
        rulerForeground: Color = .white,
        statusBarBackground: Color,
        statusBarForeground: Color = .white,
        readOnlyBadgeBackground: Color = .black.opacity(0.45),
        readOnlyBadgeForeground: Color = .white.opacity(0.9)
    ) {
        self.writingAreaBackground = writingAreaBackground
        self.rulerBackground = rulerBackground
        self.rulerForeground = rulerForeground
        self.statusBarBackground = statusBarBackground
        self.statusBarForeground = statusBarForeground
        self.readOnlyBadgeBackground = readOnlyBadgeBackground
        self.readOnlyBadgeForeground = readOnlyBadgeForeground
    }

    /// macOS のシステムカラーに基づく既定の配色。
    public static let `default` = VerticalTextTheme(
        writingAreaBackground: Color(nsColor: .textBackgroundColor),
        rulerBackground: Color(nsColor: .darkGray),
        statusBarBackground: Color(nsColor: .darkGray)
    )
}

private struct VerticalTextThemeKey: EnvironmentKey {
    static let defaultValue = VerticalTextTheme.default
}

public extension EnvironmentValues {
    var verticalTextTheme: VerticalTextTheme {
        get { self[VerticalTextThemeKey.self] }
        set { self[VerticalTextThemeKey.self] = newValue }
    }
}

public extension View {
    /// 配下の `VerticalTextCanvas` コンポーネントに配色を適用する。
    func verticalTextTheme(_ theme: VerticalTextTheme) -> some View {
        environment(\.verticalTextTheme, theme)
    }
}
