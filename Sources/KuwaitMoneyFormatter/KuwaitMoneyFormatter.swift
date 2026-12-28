import Foundation

/// A Kuwaiti dinar amount stored as integer fils (1 KWD = 1,000 fils).
/// Integer storage avoids floating-point rounding errors.
public struct KuwaitMoney: Equatable, Comparable, Codable {
    public var fils: Int

    public init(fils: Int) { self.fils = fils }

    public init(dinars: Int, fils: Int) {
        self.fils = dinars * 1_000 + fils
    }

    public enum LocaleStyle {
        case english
        case arabic
    }

    /// Formats with exactly three decimal places, e.g. "12.345 KWD".
    public func formatted(locale: LocaleStyle = .english, includeCurrency: Bool = true) -> String {
        let sign = fils < 0 ? "-" : ""
        let absolute = abs(fils)
        let dinars = absolute / 1_000
        let remainder = absolute % 1_000
        let grouped = Self.grouped(String(dinars), separator: locale == .arabic ? "\u{066C}" : ",")
        let fraction = String(format: "%03d", remainder)
        var result: String
        switch locale {
        case .english:
            result = "\(sign)\(grouped).\(fraction)"
            if includeCurrency { result += " KWD" }
        case .arabic:
            result = "\(sign)\(Self.arabicDigits(grouped))\u{066B}\(Self.arabicDigits(fraction))"
            if includeCurrency { result += " \u{062F}.\u{0643}." }
        }
        return result
    }

    /// Parses English or Arabic-Indic input such as "12.345", "1.5",
    /// "1,234.500 KWD", or the same amounts written with Arabic digits.
    /// Returns nil for invalid input or more than three decimal places.
    public static func parse(_ text: String) -> KuwaitMoney? {
        var normalized = ""
        for scalar in text.unicodeScalars {
            switch scalar.value {
            case 0x0660...0x0669: // Arabic-Indic digits
                normalized.append(String(scalar.value - 0x0660))
            case 0x06F0...0x06F9: // Extended Arabic-Indic digits
                normalized.append(String(scalar.value - 0x06F0))
            case 0x066B: // Arabic decimal separator
                normalized.append(".")
            case 0x066C, 0x002C: // grouping separators
                continue
            default:
                normalized.unicodeScalars.append(scalar)
            }
        }
        normalized = normalized
            .replacingOccurrences(of: "KWD", with: "", options: .caseInsensitive)
            .replacingOccurrences(of: "\u{062F}.\u{0643}.", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return nil }

        var sign = 1
        if normalized.hasPrefix("-") {
            sign = -1
            normalized.removeFirst()
        } else if normalized.hasPrefix("+") {
            normalized.removeFirst()
        }
        let parts = normalized.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 1 || parts.count == 2 else { return nil }
        guard let dinars = Int(parts[0]), dinars >= 0 else { return nil }
        var fractionFils = 0
        if parts.count == 2 {
            let fraction = String(parts[1])
            guard !fraction.isEmpty, fraction.count <= 3,
                  fraction.allSatisfy({ $0.isNumber }),
                  let value = Int(fraction) else { return nil }
            fractionFils = value * [100, 10, 1][fraction.count - 1]
        }
        return KuwaitMoney(fils: sign * (dinars * 1_000 + fractionFils))
    }

    public static func < (lhs: KuwaitMoney, rhs: KuwaitMoney) -> Bool { lhs.fils < rhs.fils }
    public static func + (lhs: KuwaitMoney, rhs: KuwaitMoney) -> KuwaitMoney {
        KuwaitMoney(fils: lhs.fils + rhs.fils)
    }
    public static func - (lhs: KuwaitMoney, rhs: KuwaitMoney) -> KuwaitMoney {
        KuwaitMoney(fils: lhs.fils - rhs.fils)
    }

    private static func grouped(_ digits: String, separator: String) -> String {
        var result = ""
        for (index, character) in digits.reversed().enumerated() {
            if index > 0, index % 3 == 0 { result = separator + result }
            result = String(character) + result
        }
        return result
    }

    private static func arabicDigits(_ text: String) -> String {
        let digits: [Character] = ["\u{0660}", "\u{0661}", "\u{0662}", "\u{0663}", "\u{0664}",
                                   "\u{0665}", "\u{0666}", "\u{0667}", "\u{0668}", "\u{0669}"]
        return String(text.map { character in
            if let value = character.wholeNumberValue, character.isASCII {
                return digits[value]
            }
            return character
        })
    }
}
