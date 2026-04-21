import Foundation

struct DurationParser {
    // Matches an optional explicit sign, a number, and a unit abbreviation.
    private static let regex: NSRegularExpression = {
        let pattern = #"([+-])?\s*(\d+(?:\.\d+)?)\s*(milliseconds?|ms|seconds?|secs?|minutes?|mins?|hours?|hrs?|days?|[smhd])"#
        // Pattern is a compile-time constant; force-unwrap is safe.
        return try! NSRegularExpression(pattern: pattern, options: .caseInsensitive)
    }()

    // Returns the total offset in seconds, or nil if the input is empty or invalid.
    //
    // Supports chaining with mixed signs: "+90m -1h" → +30 min, "-1h30m" → -90 min.
    // A leading sign (before any unit) becomes the default sign for unsigned terms.
    static func parse(_ input: String) -> TimeInterval? {
        var text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return nil }

        // Strip and remember the leading sign so unsigned subsequent terms inherit it.
        let leadingSign: Double
        if text.hasPrefix("-") {
            leadingSign = -1
            text = String(text.dropFirst()).trimmingCharacters(in: .whitespaces)
        } else {
            leadingSign = 1
            if text.hasPrefix("+") {
                text = String(text.dropFirst()).trimmingCharacters(in: .whitespaces)
            }
        }
        guard !text.isEmpty else { return nil }

        let nsText = text as NSString
        let matches = regex.matches(in: text, range: NSRange(location: 0, length: nsText.length))
        guard !matches.isEmpty else { return nil }

        var coveredEnd = 0
        var total: Double = 0

        for match in matches {
            let gap = nsText.substring(with: NSRange(location: coveredEnd, length: match.range.location - coveredEnd))
                            .trimmingCharacters(in: .whitespaces)
            guard gap.isEmpty else { return nil }

            let signRange = match.range(at: 1)
            let sign: Double
            if signRange.location != NSNotFound {
                sign = nsText.substring(with: signRange) == "-" ? -1 : 1
            } else {
                sign = leadingSign
            }

            guard let num = Double(nsText.substring(with: match.range(at: 2))) else { return nil }
            let unit = nsText.substring(with: match.range(at: 3)).lowercased()

            let multiplier: Double
            switch unit {
            case _ where unit == "ms" || unit.hasPrefix("millisecond"):
                multiplier = 0.001
            case _ where unit.hasPrefix("s"):
                multiplier = 1
            case _ where unit.hasPrefix("m"):
                multiplier = 60
            case _ where unit.hasPrefix("h"):
                multiplier = 3_600
            case _ where unit.hasPrefix("d"):
                multiplier = 86_400
            default:
                return nil
            }

            total += sign * num * multiplier
            coveredEnd = match.range.location + match.range.length
        }

        let trailing = nsText.substring(from: coveredEnd).trimmingCharacters(in: .whitespaces)
        guard trailing.isEmpty else { return nil }

        return total
    }
}
