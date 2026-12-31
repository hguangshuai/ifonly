import Foundation

extension Stock {
    /// 距离指定日期最近的交易日价格。
    func price(near date: Date) -> PricePoint? {
        prices.min { abs($0.date.timeIntervalSince(date)) < abs($1.date.timeIntervalSince(date)) }
    }
}

struct ComparisonEntry: Identifiable, Equatable {
    var id: String { code }
    let code: String
    let name: String
    let buyDate: Date
    let latestDate: Date
    let result: RegretResult
}

struct ComparisonReport: Equatable {
    /// 按回报率从高到低排列。
    let entries: [ComparisonEntry]
    /// 所选日期早于其首个行情日，无法参与对比的股票或指数名称。
    let unavailableNames: [String]

    static let empty = ComparisonReport(entries: [], unavailableNames: [])
}

enum RegretComparison {
    static func compare(stocks: [Stock], date: Date, investment: Double) -> ComparisonReport {
        var entries: [ComparisonEntry] = []
        var unavailable: [String] = []

        for stock in stocks {
            // 不能用上市首日价格冒充更早的买入价，否则对比不公平。
            guard let first = stock.prices.first, date >= first.date else {
                unavailable.append(stock.name)
                continue
            }
            guard let buy = stock.price(near: date),
                  let latest = stock.latest,
                  let result = InvestmentCalculator.calculate(
                      investment: investment,
                      buyPrice: buy.close,
                      currentPrice: latest.close
                  ) else { continue }
            entries.append(ComparisonEntry(
                code: stock.code,
                name: stock.name,
                buyDate: buy.date,
                latestDate: latest.date,
                result: result
            ))
        }

        entries.sort {
            $0.result.returnRate == $1.result.returnRate
                ? $0.code < $1.code
                : $0.result.returnRate > $1.result.returnRate
        }
        return ComparisonReport(entries: entries, unavailableNames: unavailable)
    }
}
