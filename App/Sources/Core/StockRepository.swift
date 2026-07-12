import Foundation

final class StockRepository {
    private(set) var stocks: [Stock] = []
    private(set) var errorMessage: String?

    init(bundle: Bundle = .main) {
        load(bundle: bundle)
    }

    func search(_ query: String) -> [Stock] {
        let value = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return stocks }
        return stocks.filter { $0.code.localizedCaseInsensitiveContains(value) || $0.name.localizedCaseInsensitiveContains(value) }
    }

    private func load(bundle: Bundle) {
        guard let url = bundle.url(forResource: "stocks", withExtension: "csv", subdirectory: "Data")
                ?? bundle.url(forResource: "stocks", withExtension: "csv") else {
            errorMessage = "找不到内置行情数据"
            return
        }
        do {
            stocks = try CSVStockLoader.load(url: url)
        } catch {
            errorMessage = "行情数据读取失败：\(error.localizedDescription)"
        }
    }
}

enum CSVStockLoader {
    static func load(url: URL) throws -> [Stock] {
        let text = try String(contentsOf: url, encoding: .utf8)
        let rows = text.split(whereSeparator: \.isNewline)
        guard let header = rows.first else { return [] }
        let columns = header.split(separator: ",", omittingEmptySubsequences: false)
            .map { String($0).replacingOccurrences(of: "\u{feff}", with: "") }

        func index(_ names: [String]) -> Int? {
            names.compactMap { columns.firstIndex(of: $0) }.first
        }
        guard let codeIndex = index(["股票代码", "代码", "code"]),
              let nameIndex = index(["股票名称", "名称", "name"]),
              let dateIndex = index(["日期", "date"]),
              let openIndex = index(["开盘", "开盘价", "open"]),
              let highIndex = index(["最高", "最高价", "high"]),
              let lowIndex = index(["最低", "最低价", "low"]),
              let closeIndex = index(["收盘", "收盘价", "close"]),
              let volumeIndex = index(["成交量", "volume"]) else {
            throw CocoaError(.fileReadCorruptFile)
        }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        var names: [String: String] = [:]
        var points: [String: [PricePoint]] = [:]

        for row in rows.dropFirst() {
            let fields = row.split(separator: ",", omittingEmptySubsequences: false).map(String.init)
            guard fields.indices.contains(volumeIndex) else { continue }
            let code = fields[codeIndex].trimmingCharacters(in: .whitespacesAndNewlines)
            guard let date = formatter.date(from: fields[dateIndex]),
                  let open = Double(fields[openIndex]), let high = Double(fields[highIndex]),
                  let low = Double(fields[lowIndex]), let close = Double(fields[closeIndex]),
                  let volume = Double(fields[volumeIndex]) else { continue }
            names[code] = fields[nameIndex]
            points[code, default: []].append(.init(code: code, date: date, open: open, high: high, low: low, close: close, volume: volume))
        }

        return points.map { code, values in
            Stock(code: code, name: names[code] ?? code, prices: values.sorted { $0.date < $1.date })
        }.sorted { $0.code < $1.code }
    }
}
