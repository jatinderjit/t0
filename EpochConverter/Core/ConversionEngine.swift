import Foundation

struct ConversionError: Error, LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

struct ConversionEngine {
    static let epochMillisecondsThreshold: Double = 10_000_000_000

    // Lazy static formatters to avoid re-creation
    static let utcFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd HH:mm:ss 'UTC'"
        f.timeZone = TimeZone(identifier: "UTC")
        return f
    }()

    static let localFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .long
        return f
    }()

    static func parse(_ input: String) -> Result<ConversionResult, ConversionError> {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return .failure(ConversionError(message: "Empty input")) }

        // Try numeric epoch first
        if let value = Double(trimmed) {
            let kind: InputKind = value >= epochMillisecondsThreshold ? .epochMilliseconds : .epochSeconds
            let seconds = kind == .epochMilliseconds ? value / 1000.0 : value
            let date = Date(timeIntervalSince1970: seconds)
            return .success(dateToResult(date, inputKind: kind))
        }

        // Try ISO 8601
        let iso = ISO8601DateFormatter()
        let formatOptionSets: [ISO8601DateFormatter.Options] = [
            [.withInternetDateTime, .withFractionalSeconds],
            [.withInternetDateTime],
            [.withFullDate, .withTime, .withColonSeparatorInTime, .withDashSeparatorInDate],
            [.withFullDate]
        ]
        for options in formatOptionSets {
            iso.formatOptions = options
            if let date = iso.date(from: trimmed) {
                return .success(dateToResult(date, inputKind: .iso8601))
            }
        }

        return .failure(ConversionError(message: "Could not parse \"\(trimmed)\" as epoch or ISO 8601 date"))
    }

    static func currentResult() -> ConversionResult {
        dateToResult(Date(), inputKind: .epochSeconds)
    }

    static func dateToResult(_ date: Date, inputKind: InputKind) -> ConversionResult {
        let seconds = date.timeIntervalSince1970
        return ConversionResult(
            epochSeconds: seconds,
            epochMilliseconds: seconds * 1000,
            utcString: utcFormatter.string(from: date),
            localString: localFormatter.string(from: date),
            inputKind: inputKind
        )
    }
}
