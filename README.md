# KuwaitMoneyFormatter

A small Swift package for formatting and parsing Kuwaiti dinar (KWD) amounts correctly.

Most money-formatting code assumes two decimal places. Kuwait is different: 1 Kuwaiti dinar = 1,000 fils, so KWD amounts need three decimal places. This package stores amounts as integer fils to avoid floating-point rounding errors, and formats/parses them in English and Arabic.

## Usage

```swift
import KuwaitMoneyFormatter

let price = KuwaitMoney(fils: 12_345) // 12.345 KWD
price.formatted() // "12.345 KWD"
price.formatted(locale: .arabic)
KuwaitMoney.parse("12.345")?.fils // 12345
KuwaitMoney.parse("1.5")?.fils // 1500
```

Arabic-Indic digits are also accepted by parse.

## Why integer fils?

Double cannot represent many decimal amounts exactly. Keeping the amount as an Int number of fils makes addition, comparison, and storage exact; formatting is a pure presentation step.

## Installation

```swift
.package(url: "https://github.com/afanourii/KuwaitMoneyFormatter", from: "0.1.0")
```

## License

MIT. See LICENSE.
