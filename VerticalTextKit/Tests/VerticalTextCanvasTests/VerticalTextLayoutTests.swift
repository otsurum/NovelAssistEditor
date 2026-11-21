@testable import VerticalTextCanvas
import XCTest

final class VerticalTextLayoutTests: XCTestCase {
    private let grid = VerticalTextGrid(charactersPerLine: 40, linesPerPage: 17)

    func testViewportWidthExcludesRuler() {
        XCTAssertEqual(
            VerticalTextLayout.viewportWidth(for: CGSize(width: 1000, height: 600)),
            940
        )
        XCTAssertEqual(
            VerticalTextLayout.viewportWidth(for: CGSize(width: 10, height: 600)),
            0
        )
    }

    func testLineMetricsFollowCharactersPerLine() {
        let layout = VerticalTextLayout(
            size: CGSize(width: 1000, height: 820),
            grid: grid,
            lineCount: 0
        )

        XCTAssertEqual(layout.lineHeight, 20)
        XCTAssertEqual(layout.lineLength, 800)
        XCTAssertEqual(layout.writingHeight, 800)
        XCTAssertEqual(layout.fontSize, 19.98, accuracy: 0.0001)
    }

    func testWritingWidthUsesPageLineCountWhenTextIsShort() {
        let layout = VerticalTextLayout(
            size: CGSize(width: 1000, height: 820),
            grid: grid,
            lineCount: 3
        )

        // 17 lines * 24pt pitch + 48pt padding
        XCTAssertEqual(layout.writingWidth, 456)
        XCTAssertEqual(layout.leadingSpacer, 940 - 456 - 2)
    }

    func testWritingWidthGrowsWithTextBeyondOnePage() {
        let layout = VerticalTextLayout(
            size: CGSize(width: 1000, height: 820),
            grid: grid,
            lineCount: 30
        )

        // (30 + 2) lines * 24pt pitch + 48pt padding
        XCTAssertEqual(layout.writingWidth, 816)
        XCTAssertEqual(layout.leadingSpacer, 940 - 816 - 2)
    }

    func testLeadingSpacerNeverGoesNegative() {
        let layout = VerticalTextLayout(
            size: CGSize(width: 400, height: 820),
            grid: grid,
            lineCount: 100
        )

        XCTAssertEqual(layout.leadingSpacer, 0)
    }

    func testMinimumSizesApplyToTinyAreas() {
        let layout = VerticalTextLayout(
            size: CGSize(width: 100, height: 100),
            grid: grid,
            lineCount: 0
        )

        XCTAssertEqual(layout.fontSize, 8)
        XCTAssertEqual(layout.writingWidth, 456)
        XCTAssertEqual(layout.writingHeight, 240)
    }

    func testGridClampsToAtLeastOne() {
        let grid = VerticalTextGrid(charactersPerLine: 0, linesPerPage: -5)

        XCTAssertEqual(grid.charactersPerLine, 1)
        XCTAssertEqual(grid.linesPerPage, 1)
    }
}
