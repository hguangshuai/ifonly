import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

protocol MarketDataProviding: Sendable {
    func history(for rawSymbol: String) async throws -> Stock
}

struct StockRepository: Sendable {
    private let provider: any MarketDataProviding

    init(provider: any MarketDataProviding) {
        self.provider = provider
    }

    func stock(for symbol: String) async throws -> Stock {
        try await provider.history(for: symbol)
    }
}

enum StockSymbol {
    static func normalize(_ rawValue: String) throws -> String {
        let value = rawValue.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let parts = value.split(separator: ".", omittingEmptySubsequences: false).map(String.init)
        guard (1...2).contains(parts.count),
              parts[0].count == 6,
              parts[0].allSatisfy(\.isNumber) else {
            throw MarketDataError.invalidSymbol
        }

        let exchange: String
        if parts[0].hasPrefix("4") || parts[0].hasPrefix("8") || parts[0].hasPrefix("9") {
            exchange = "BJ"
        } else if parts[0].hasPrefix("5") || parts[0].hasPrefix("6") || parts[0].hasPrefix("7") {
            exchange = "SH"
        } else {
            exchange = "SZ"
        }

        if parts.count == 2, parts[1] != exchange {
            throw MarketDataError.invalidSymbol
        }
        return "\(parts[0]).\(exchange)"
    }
}

enum MarketDataError: LocalizedError, Equatable {
    case invalidSymbol
    case invalidResponse
    case server(statusCode: Int, message: String)
    case emptyHistory

    var errorDescription: String? {
        switch self {
        case .invalidSymbol:
            return "请输入六位 A 股代码，例如 600519 或 000001"
        case .invalidResponse:
            return "行情服务返回了无法识别的数据"
        case let .server(_, message):
            return message
        case .emptyHistory:
            return "没有找到这只股票的历史行情"
        }
    }
}

struct MarketDataAPI: MarketDataProviding, @unchecked Sendable {
    let baseURL: URL
    private let session: URLSession

    init(baseURL: URL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
    }

    func history(for rawSymbol: String) async throws -> Stock {
        let symbol = try StockSymbol.normalize(rawSymbol)
        let url = baseURL
            .appendingPathComponent("v1")
            .appendingPathComponent("stocks")
            .appendingPathComponent(symbol)
            .appendingPathComponent("history")
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            throw MarketDataError.invalidResponse
        }
        components.queryItems = [
            URLQueryItem(name: "start", value: "19900101"),
            URLQueryItem(name: "adjust", value: "qfq")
        ]
        guard let requestURL = components.url else { throw MarketDataError.invalidResponse }

        var request = URLRequest(url: requestURL)
        request.timeoutInterval = 45
        request.cachePolicy = .returnCacheDataElseLoad
        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw MarketDataError.invalidResponse
        }
        guard (200..<300).contains(httpResponse.statusCode) else {
            let detail = (try? JSONDecoder().decode(APIError.self, from: data).detail)
                ?? "行情服务暂时不可用（HTTP \(httpResponse.statusCode)）"
            throw MarketDataError.server(statusCode: httpResponse.statusCode, message: detail)
        }
        return try Self.decodeStock(from: data)
    }

    static func decodeStock(from data: Data) throws -> Stock {
        let payload: StockHistoryResponse
        do {
            payload = try JSONDecoder().decode(StockHistoryResponse.self, from: data)
        } catch {
            throw MarketDataError.invalidResponse
        }

        let points = try payload.prices.map { item -> PricePoint in
            guard let date = parseAPIDate(item.date) else { throw MarketDataError.invalidResponse }
            return PricePoint(
                code: payload.symbol,
                date: date,
                open: item.open,
                high: item.high,
                low: item.low,
                close: item.close,
                volume: item.volume
            )
        }.sorted { $0.date < $1.date }
        guard !points.isEmpty else { throw MarketDataError.emptyHistory }

        return Stock(
            code: payload.symbol,
            name: payload.name,
            prices: points,
            adjustment: payload.adjustment,
            source: payload.source,
            asOf: parseAPIDate(payload.asOf)
        )
    }

    private static func parseAPIDate(_ value: String) -> Date? {
        let values = value.split(separator: "-").compactMap { Int($0) }
        guard values.count == 3 else { return nil }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        // Noon UTC keeps a date-only market value on the same calendar day in every common timezone.
        return calendar.date(from: DateComponents(year: values[0], month: values[1], day: values[2], hour: 12))
    }
}

private struct StockHistoryResponse: Decodable {
    let symbol: String
    let name: String
    let adjustment: String
    let source: String
    let asOf: String
    let prices: [PriceResponse]

    enum CodingKeys: String, CodingKey {
        case symbol, name, adjustment, source, prices
        case asOf = "as_of"
    }
}

private struct PriceResponse: Decodable {
    let date: String
    let open: Double
    let high: Double
    let low: Double
    let close: Double
    let volume: Double
}

private struct APIError: Decodable {
    let detail: String
}
