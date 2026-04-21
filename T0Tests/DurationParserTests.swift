import XCTest
@testable import T0

final class DurationParserTests: XCTestCase {

    private func assertDuration(_ input: String, _ expected: Double, accuracy: Double = 0.001,
                                file: StaticString = #file, line: UInt = #line) {
        guard let result = DurationParser.parse(input) else {
            XCTFail("Expected \(expected)s but got nil for '\(input)'", file: file, line: line)
            return
        }
        XCTAssertEqual(result, expected, accuracy: accuracy, file: file, line: line)
    }

    // MARK: - Unit abbreviations

    func testSeconds() {
        assertDuration("30s", 30)
        assertDuration("30sec", 30)
        assertDuration("30secs", 30)
        assertDuration("30second", 30)
        assertDuration("30seconds", 30)
    }

    func testMinutes() {
        assertDuration("5m", 300)
        assertDuration("5min", 300)
        assertDuration("5mins", 300)
        assertDuration("5minute", 300)
        assertDuration("5minutes", 300)
    }

    func testHours() {
        assertDuration("2h", 7_200)
        assertDuration("2hr", 7_200)
        assertDuration("2hrs", 7_200)
        assertDuration("2hour", 7_200)
        assertDuration("2hours", 7_200)
    }

    func testDays() {
        assertDuration("1d", 86_400)
        assertDuration("1day", 86_400)
        assertDuration("1days", 86_400)
    }

    func testMilliseconds() {
        assertDuration("500ms", 0.5)
        assertDuration("500millisecond", 0.5)
        assertDuration("500milliseconds", 0.5)
    }

    // MARK: - Signs

    func testPositivePrefix() {
        assertDuration("+1h", 3_600)
        assertDuration("+30m", 1_800)
    }

    func testNegativePrefix() {
        assertDuration("-1h", -3_600)
        assertDuration("-30m", -1_800)
        assertDuration("-2d", -172_800)
    }

    func testNoPrefix() {
        assertDuration("1h", 3_600)
    }

    // MARK: - Compound / chaining

    func testCompoundSameSign() {
        assertDuration("1h30m", 5_400)
        assertDuration("+1h30m", 5_400)
        assertDuration("-1h30m", -5_400)
        assertDuration("2d12h", 2 * 86_400 + 12 * 3_600)
    }

    func testChainedMixedSigns() {
        // +90m -1h = +30m = 1800s
        assertDuration("+90m -1h", 1_800)
        // -2h +30m = -90m = -5400s
        assertDuration("-2h +30m", -5_400)
    }

    func testCompoundWithSpaces() {
        assertDuration("1h 30m", 5_400)
        assertDuration("+1h 30m", 5_400)
    }

    // MARK: - Decimal values

    func testDecimalHours() {
        assertDuration("1.5h", 5_400)
        assertDuration("0.5h", 1_800)
    }

    func testDecimalMinutes() {
        assertDuration("0.5m", 30)
    }

    // MARK: - Case insensitive

    func testUpperCase() {
        assertDuration("1H", 3_600)
        assertDuration("1D", 86_400)
        assertDuration("1M", 60)
        assertDuration("1S", 1)
    }

    // MARK: - Whitespace handling

    func testLeadingTrailingWhitespace() {
        assertDuration("  +1h  ", 3_600)
        assertDuration("  -30m  ", -1_800)
    }

    // MARK: - Invalid inputs return nil

    func testEmptyReturnsNil() {
        XCTAssertNil(DurationParser.parse(""))
        XCTAssertNil(DurationParser.parse("   "))
    }

    func testSignOnlyReturnsNil() {
        XCTAssertNil(DurationParser.parse("+"))
        XCTAssertNil(DurationParser.parse("-"))
    }

    func testNoUnitReturnsNil() {
        XCTAssertNil(DurationParser.parse("60"))
        XCTAssertNil(DurationParser.parse("+5"))
    }

    func testUnknownUnitReturnsNil() {
        XCTAssertNil(DurationParser.parse("1x"))
        XCTAssertNil(DurationParser.parse("abc"))
    }

    func testTrailingGarbageReturnsNil() {
        XCTAssertNil(DurationParser.parse("1h abc"))
        XCTAssertNil(DurationParser.parse("1h 2"))
    }
}
