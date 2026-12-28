import XCTest
@testable import KuwaitMoneyFormatter

final class KuwaitMoneyFormatterTests: XCTestCase {
    func testFormatsThreeDecimalPlaces() {
        XCTAssertEqual(KuwaitMoney(fils: 12_345).formatted(), "12.345 KWD")
        XCTAssertEqual(KuwaitMoney(fils: 1_500).formatted(), "1.500 KWD")
        XCTAssertEqual(KuwaitMoney(fils: 5).formatted(), "0.005 KWD")
        XCTAssertEqual(KuwaitMoney(fils: 0).formatted(), "0.000 KWD")
    }

    func testFormatsGroupingAndNegative() {
        XCTAssertEqual(KuwaitMoney(fils: 1_234_500).formatted(), "1,234.500 KWD")
        XCTAssertEqual(KuwaitMoney(fils: -2_250).formatted(), "-2.250 KWD")
    }

    func testFormatsArabic() {
        let formatted = KuwaitMoney(fils: 12_345).formatted(locale: .arabic)
        XCTAssertTrue(formatted.contains("\u{0661}\u{0662}")) // Arabic-Indic 12
        XCTAssertTrue(formatted.contains("\u{066B}")) // Arabic decimal separator
    }

    func testParsesEnglish() {
        XCTAssertEqual(KuwaitMoney.parse("12.345")?.fils, 12_345)
        XCTAssertEqual(KuwaitMoney.parse("1.5")?.fils, 1_500)
        XCTAssertEqual(KuwaitMoney.parse("1,234.500 KWD")?.fils, 1_234_500)
        XCTAssertEqual(KuwaitMoney.parse("-2.250")?.fils, -2_250)
        XCTAssertEqual(KuwaitMoney.parse("7")?.fils, 7_000)
    }

    func testParsesArabicDigits() {
        // 12.345 written with Arabic-Indic digits and separator
        let arabic = "\u{0661}\u{0662}\u{066B}\u{0663}\u{0664}\u{0665}"
        XCTAssertEqual(KuwaitMoney.parse(arabic)?.fils, 12_345)
    }

    func testRejectsInvalid() {
        XCTAssertNil(KuwaitMoney.parse(""))
        XCTAssertNil(KuwaitMoney.parse("abc"))
        XCTAssertNil(KuwaitMoney.parse("1.2345")) // more than 3 decimals
        XCTAssertNil(KuwaitMoney.parse("1.2.3"))
    }

    func testArithmeticIsExactInFils() {
        let total = KuwaitMoney(fils: 100) + KuwaitMoney(fils: 250)
        XCTAssertEqual(total.fils, 350)
        XCTAssertEqual((KuwaitMoney(fils: 1_000) - KuwaitMoney(fils: 1)).formatted(), "0.999 KWD")
    }

    func testRoundTrip() {
        for fils in [0, 1, 999, 1_000, 12_345, 1_234_500] {
            let money = KuwaitMoney(fils: fils)
            XCTAssertEqual(KuwaitMoney.parse(money.formatted())?.fils, fils)
        }
    }
}
