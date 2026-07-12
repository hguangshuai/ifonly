import XCTest
@testable import IfOnlyCore

final class InvestmentCalculatorTests: XCTestCase {
    func testInvestmentCanDouble() throws {
        let result = try XCTUnwrap(InvestmentCalculator.calculate(investment: 10_000, buyPrice: 10, currentPrice: 20))
        XCTAssertEqual(result.shares, 1_000)
        XCTAssertEqual(result.currentValue, 20_000)
        XCTAssertEqual(result.profit, 10_000)
        XCTAssertEqual(result.returnRate, 1)
    }

    func testInvalidInputsAreRejected() {
        XCTAssertNil(InvestmentCalculator.calculate(investment: 0, buyPrice: 10, currentPrice: 20))
        XCTAssertNil(InvestmentCalculator.calculate(investment: 100, buyPrice: 0, currentPrice: 20))
    }
}
