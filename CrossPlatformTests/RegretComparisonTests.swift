import Foundation
import XCTest
@testable import IfOnlyCore

final class RegretComparisonTests: XCTestCase {
    private func day(_ value: Int) -> Date {
        Date(timeIntervalSince1970: Double(value) * 86_400)
    }

    private func stock(_ code: String, _ closes: [(Int, Double)]) -> Stock {
        Stock(code: code, name: "名称\(code)", prices: closes.map {
            PricePoint(code: code, date: day($0.0), open: $0.1, high: $0.1, low: $0.1, close: $0.1, volume: 1)
        })
    }

    func testRanksByReturnRate() {
        let report = RegretComparison.compare(
            stocks: [stock("A", [(1, 10), (5, 15)]), stock("B", [(1, 10), (5, 40)]), stock("C", [(1, 10), (5, 5)])],
            date: day(1),
            investment: 1_000
        )
        XCTAssertEqual(report.entries.map(\.code), ["B", "A", "C"])
        XCTAssertEqual(report.entries.map(\.result.currentValue), [4_000, 1_500, 500])
        XCTAssertTrue(report.unavailableNames.isEmpty)
    }

    func testStockWithoutPricesOnThatDateIsNotRanked() {
        let report = RegretComparison.compare(
            stocks: [stock("OLD", [(1, 10), (9, 20)]), stock("NEW", [(5, 10), (9, 90)])],
            date: day(2),
            investment: 1_000
        )
        XCTAssertEqual(report.entries.map(\.code), ["OLD"])
        XCTAssertEqual(report.unavailableNames, ["名称NEW"])
    }

    func testUsesNearestTradingDay() {
        let report = RegretComparison.compare(
            stocks: [stock("A", [(1, 10), (4, 20), (9, 40)])], date: day(3), investment: 100
        )
        XCTAssertEqual(report.entries.first?.buyDate, day(4))
        XCTAssertEqual(report.entries.first?.result.currentValue, 200)
    }

    func testInvalidInvestmentProducesNoEntries() {
        let report = RegretComparison.compare(stocks: [stock("A", [(1, 10)])], date: day(1), investment: 0)
        XCTAssertEqual(report, .empty)
    }

    func testBundledDataReproducesKnownExample() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let stocks = try CSVStockLoader.load(url: root.appendingPathComponent("App/Sources/Resources/Data/stocks.csv"))
        XCTAssertEqual(stocks.count, 8)

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        let date = try XCTUnwrap(formatter.date(from: "2020-07-20"))
        let report = RegretComparison.compare(stocks: stocks, date: date, investment: 10_000)
        XCTAssertEqual(report.entries.count, 8)
        XCTAssertEqual(report.entries.first?.name, "寒武纪")
        XCTAssertEqual(try XCTUnwrap(report.entries.first).result.currentValue, 94_987, accuracy: 1)
    }
}
