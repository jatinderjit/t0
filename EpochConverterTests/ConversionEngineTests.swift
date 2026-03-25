import XCTest
@testable import EpochConverter

final class ConversionEngineTests: XCTestCase {

    // MARK: - Epoch Seconds

    func testParseEpochSeconds() throws {
        let result = try XCTUnwrap(ConversionEngine.parse("1711370400").get())
        XCTAssertEqual(result.inputKind, .epochSeconds)
        XCTAssertEqual(result.epochSeconds, 1_711_370_400, accuracy: 1)
        XCTAssertEqual(result.epochMilliseconds, 1_711_370_400_000, accuracy: 1000)
    }

    func testParseEpochMilliseconds() throws {
        let result = try XCTUnwrap(ConversionEngine.parse("1711370400000").get())
        XCTAssertEqual(result.inputKind, .epochMilliseconds)
        XCTAssertEqual(result.epochSeconds, 1_711_370_400, accuracy: 1)
        XCTAssertEqual(result.epochMilliseconds, 1_711_370_400_000, accuracy: 1)
    }

    // MARK: - Boundary cases

    func testBoundaryStillSeconds() throws {
        // 9_999_999_999 is below threshold so treated as seconds
        let result = try XCTUnwrap(ConversionEngine.parse("9999999999").get())
        XCTAssertEqual(result.inputKind, .epochSeconds)
        XCTAssertEqual(result.epochSeconds, 9_999_999_999, accuracy: 1)
    }

    func testBoundaryMilliseconds() throws {
        // 10_000_000_000 is at/above threshold so treated as milliseconds
        let result = try XCTUnwrap(ConversionEngine.parse("10000000000").get())
        XCTAssertEqual(result.inputKind, .epochMilliseconds)
        XCTAssertEqual(result.epochSeconds, 10_000_000, accuracy: 1)
    }

    // MARK: - ISO 8601

    func testParseISO8601UTC() throws {
        let result = try XCTUnwrap(ConversionEngine.parse("2024-03-25T12:00:00Z").get())
        XCTAssertEqual(result.inputKind, .iso8601)
        // 2024-03-25T12:00:00Z
        let expected: Double = 1_711_368_000
        XCTAssertEqual(result.epochSeconds, expected, accuracy: 1)
    }

    func testParseISO8601WithOffset() throws {
        let result = try XCTUnwrap(ConversionEngine.parse("2024-03-25T12:00:00+05:30").get())
        XCTAssertEqual(result.inputKind, .iso8601)
        // 12:00 +05:30 = 06:30 UTC on 2024-03-25
        let utc0630: Double = 1_711_348_200
        XCTAssertEqual(result.epochSeconds, utc0630, accuracy: 1)
    }

    func testParseISO8601DateOnly() throws {
        let result = try XCTUnwrap(ConversionEngine.parse("2024-03-25").get())
        XCTAssertEqual(result.inputKind, .iso8601)
        // Date-only parses as midnight UTC
        XCTAssertTrue(result.epochSeconds >= 1_711_324_800 - 86400 && result.epochSeconds <= 1_711_324_800 + 86400,
                      "Expected epoch near 2024-03-25 midnight, got \(result.epochSeconds)")
    }

    // MARK: - Failures

    func testParseInvalidString() {
        let result = ConversionEngine.parse("not-a-date")
        switch result {
        case .failure(let err):
            XCTAssertFalse(err.message.isEmpty)
        case .success:
            XCTFail("Expected failure for 'not-a-date'")
        }
    }

    func testParseEmptyString() {
        let result = ConversionEngine.parse("")
        switch result {
        case .failure(let err):
            XCTAssertFalse(err.message.isEmpty)
        case .success:
            XCTFail("Expected failure for empty string")
        }
    }

    func testParseWhitespaceOnly() {
        let result = ConversionEngine.parse("   ")
        switch result {
        case .failure(let err):
            XCTAssertFalse(err.message.isEmpty)
        case .success:
            XCTFail("Expected failure for whitespace-only string")
        }
    }

    // MARK: - Current time

    func testCurrentResult() {
        let before = Date().timeIntervalSince1970
        let result = ConversionEngine.currentResult()
        let after = Date().timeIntervalSince1970

        XCTAssertEqual(result.inputKind, .epochSeconds)
        XCTAssertGreaterThanOrEqual(result.epochSeconds, before)
        XCTAssertLessThanOrEqual(result.epochSeconds, after + 1)
        XCTAssertFalse(result.utcString.isEmpty)
        XCTAssertFalse(result.localString.isEmpty)
    }

    // MARK: - UTC string format

    func testUTCStringFormat() throws {
        let result = try XCTUnwrap(ConversionEngine.parse("1711370400").get())
        // Should match "yyyy-MM-dd HH:mm:ss UTC"
        let pattern = #"^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2} UTC$"#
        XCTAssertTrue(result.utcString.range(of: pattern, options: .regularExpression) != nil,
                      "UTC string '\(result.utcString)' doesn't match expected format")
    }

    // MARK: - Millisecond relationship

    func testEpochMsIsSecondsTimes1000() throws {
        let result = try XCTUnwrap(ConversionEngine.parse("1700000000").get())
        XCTAssertEqual(result.epochMilliseconds, result.epochSeconds * 1000, accuracy: 0.001)
    }

    // MARK: - ISO 8601 fractional seconds

    func testParseISO8601FractionalSeconds() throws {
        let result = try XCTUnwrap(ConversionEngine.parse("2024-03-25T12:00:00.500Z").get())
        XCTAssertEqual(result.inputKind, .iso8601)
        XCTAssertEqual(result.epochSeconds, 1_711_368_000.5, accuracy: 0.01)
    }
}
