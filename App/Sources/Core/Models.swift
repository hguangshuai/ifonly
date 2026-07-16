import Foundation

struct Stock: Identifiable, Hashable {
    var id: String { code }
    let code: String
    let name: String
    let prices: [PricePoint]
    let adjustment: String
    let source: String
    let asOf: Date?

    init(
        code: String,
        name: String,
        prices: [PricePoint],
        adjustment: String = "none",
        source: String = "unknown",
        asOf: Date? = nil
    ) {
        self.code = code
        self.name = name
        self.prices = prices
        self.adjustment = adjustment
        self.source = source
        self.asOf = asOf
    }

    var latest: PricePoint? { prices.last }

    static func == (lhs: Stock, rhs: Stock) -> Bool {
        lhs.code == rhs.code
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(code)
    }
}

struct PricePoint: Identifiable, Hashable {
    var id: String { "\(code)-\(date.timeIntervalSince1970)" }
    let code: String
    let date: Date
    let open: Double
    let high: Double
    let low: Double
    let close: Double
    let volume: Double
}

struct RegretResult: Equatable {
    let initialInvestment: Double
    let shares: Double
    let buyPrice: Double
    let currentPrice: Double
    let currentValue: Double
    let profit: Double
    let returnRate: Double
}

enum InvestmentCalculator {
    static func calculate(investment: Double, buyPrice: Double, currentPrice: Double) -> RegretResult? {
        guard investment > 0, buyPrice > 0, currentPrice >= 0 else { return nil }
        let shares = investment / buyPrice
        let value = shares * currentPrice
        let profit = value - investment
        return RegretResult(
            initialInvestment: investment,
            shares: shares,
            buyPrice: buyPrice,
            currentPrice: currentPrice,
            currentValue: value,
            profit: profit,
            returnRate: profit / investment
        )
    }
}
