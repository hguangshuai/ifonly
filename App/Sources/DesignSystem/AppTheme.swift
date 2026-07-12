import SwiftUI

enum AppTheme {
    static let purple = Color(red: 0.55, green: 0.20, blue: 0.98)
    static let coral = Color(red: 1.00, green: 0.34, blue: 0.38)
    static let canvas = Color(uiColor: .systemGroupedBackground)
}

extension Double {
    var cny: String {
        formatted(.currency(code: "CNY").precision(.fractionLength(0...2)))
    }
}

