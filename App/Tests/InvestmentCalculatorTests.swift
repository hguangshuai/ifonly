import XCTest
@testable import IfOnly

final class InvestmentCalculatorTests: XCTestCase {
    func testDoublesInvestment() throws {
        let result = try XCTUnwrap(InvestmentCalculator.calculate(investment: 10_000, buyPrice: 10, currentPrice: 20))
        XCTAssertEqual(result.shares, 1_000)
        XCTAssertEqual(result.currentValue, 20_000)
        XCTAssertEqual(result.profit, 10_000)
        XCTAssertEqual(result.returnRate, 1)
    }

    func testRejectsInvalidInput() {
        XCTAssertNil(InvestmentCalculator.calculate(investment: 0, buyPrice: 10, currentPrice: 20))
        XCTAssertNil(InvestmentCalculator.calculate(investment: 100, buyPrice: 0, currentPrice: 20))
    }

    func testDecodesOnlineHistoryResponse() throws {
        let json = """
        {
          "symbol": "600519.SH",
          "name": "贵州茅台",
          "adjustment": "qfq",
          "source": "test",
          "as_of": "2025-01-03",
          "prices": [
            {"date":"2025-01-03","open":1510,"high":1530,"low":1500,"close":1520,"volume":20},
            {"date":"2025-01-02","open":1500,"high":1520,"low":1490,"close":1510,"volume":10}
          ]
        }
        """

        let stock = try MarketDataAPI.decodeStock(from: Data(json.utf8))
        XCTAssertEqual(stock.code, "600519.SH")
        XCTAssertEqual(stock.name, "贵州茅台")
        XCTAssertEqual(stock.prices.map(\.close), [1510, 1520])
        XCTAssertEqual(stock.adjustment, "qfq")
    }

    func testRejectsEmptyOnlineHistory() {
        let json = """
        {"symbol":"600519.SH","name":"贵州茅台","adjustment":"qfq","source":"test","as_of":"2025-01-03","prices":[]}
        """
        XCTAssertThrowsError(try MarketDataAPI.decodeStock(from: Data(json.utf8))) { error in
            XCTAssertEqual(error as? MarketDataError, .emptyHistory)
        }
    }
}
