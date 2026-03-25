import Foundation

enum InputKind: Equatable {
    case epochSeconds
    case epochMilliseconds
    case iso8601
    case invalid(String)
}

struct ConversionResult {
    let epochSeconds: Double
    let epochMilliseconds: Double
    let utcString: String
    let localString: String
    let inputKind: InputKind
}
