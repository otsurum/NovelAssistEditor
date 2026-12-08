@testable import VerticalTextInput
import XCTest

final class VerticalTextStyleTests: XCTestCase {
    func testDefaultFontNameIsMincho() {
        let style = VerticalTextStyle(fontSize: 16)

        XCTAssertEqual(style.fontName, "Hiragino Mincho ProN")
        XCTAssertEqual(style.resolvedFont().pointSize, 16)
    }

    func testUnknownFontFallsBackToSystemFont() {
        let style = VerticalTextStyle(fontName: "No Such Font 12345", fontSize: 14)

        XCTAssertEqual(style.resolvedFont(), NSFont.systemFont(ofSize: 14))
    }

    func testNilFontNameUsesSystemFont() {
        let style = VerticalTextStyle(fontName: nil, fontSize: 12)

        XCTAssertEqual(style.resolvedFont(), NSFont.systemFont(ofSize: 12))
    }

    @MainActor
    func testCommitControllerWithoutRegisteredInputDoesNothing() {
        let controller = VerticalTextCommitController()

        controller.commitEditing()

        var callCount = 0
        controller.commitHandler = { callCount += 1 }
        controller.commitEditing()

        XCTAssertEqual(callCount, 1)
    }
}
