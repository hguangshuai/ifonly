import SwiftUI

struct ComparisonView: View {
    let stocks: [Stock]
    @State private var selectedCodes: Set<String>
    @State private var investment = 10_000.0
    @State private var date: Date
    @State private var showsShareCard = false

    init(stocks: [Stock]) {
        self.stocks = stocks
        _selectedCodes = State(initialValue: Set(stocks.map(\.code)))
        // 默认取所有股票都有行情的最早一天，保证一打开就能完整对比。
        _date = State(initialValue: stocks.compactMap { $0.prices.first?.date }.max() ?? .now)
    }

    private var dateRange: ClosedRange<Date> {
        let first = stocks.compactMap { $0.prices.first?.date }.min() ?? .now
        let last = stocks.compactMap { $0.latest?.date }.max() ?? .now
        return first...max(first, last)
    }

    var body: some View {
        let report = RegretComparison.compare(
            stocks: stocks.filter { selectedCodes.contains($0.code) },
            date: date,
            investment: investment
        )
        ScrollView {
            VStack(spacing: 18) {
                controls
                picker
                ranking(report)
                Label("历史数据仅供趣味回测与学习，不构成投资建议。指数不能直接买入，这里只作对照。", systemImage: "info.circle")
                    .font(.footnote).foregroundStyle(.secondary).padding(.horizontal, 4)
            }
            .padding()
        }
        .background(AppTheme.canvas)
        .navigationTitle("多只对比")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button { showsShareCard = true } label: { Label("分享卡片", systemImage: "square.and.arrow.up") }
                .disabled(report.entries.isEmpty)
        }
        .sheet(isPresented: $showsShareCard) {
            if let content = ShareCardContent(report: report, investment: investment) {
                ShareCardSheet(content: content)
            }
        }
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("同一天，同一笔钱").font(.headline)
            DatePicker("当年买入日", selection: $date, in: dateRange, displayedComponents: .date)
            HStack {
                Text("每只投入")
                Spacer()
                TextField("10000", value: $investment, format: .number)
                    .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                Text("元").foregroundStyle(.secondary)
            }
        }
        .padding().background(.background, in: RoundedRectangle(cornerRadius: 20))
    }

    private var picker: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("选要对比的").font(.headline)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 8)], spacing: 8) {
                ForEach(stocks) { stock in
                    let isSelected = selectedCodes.contains(stock.code)
                    Button {
                        if isSelected { selectedCodes.remove(stock.code) } else { selectedCodes.insert(stock.code) }
                    } label: {
                        Text(stock.name).font(.subheadline.weight(.medium)).lineLimit(1)
                            .frame(maxWidth: .infinity).padding(.vertical, 9)
                            .foregroundStyle(isSelected ? Color.white : Color.primary)
                            .background(isSelected ? AppTheme.purple : AppTheme.canvas, in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
        .padding().frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 20))
    }

    private func ranking(_ report: ComparisonReport) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("后悔排行榜").font(.headline)
            if report.entries.isEmpty {
                Text("至少选一只当时已有行情的股票，并填写大于 0 的本金。").foregroundStyle(.secondary)
            }
            ForEach(Array(report.entries.enumerated()), id: \.element.id) { index, entry in
                HStack(spacing: 12) {
                    Text("\(index + 1)").font(.headline).foregroundStyle(AppTheme.purple).frame(width: 24)
                    Text(entry.name).font(.headline)
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(entry.result.currentValue.cny).font(.headline)
                        Text(entry.result.returnRate.signedPercent).font(.caption)
                            .foregroundStyle(entry.result.profit >= 0 ? Color.red : Color.green)
                    }
                    .monospacedDigit()
                }
                .accessibilityElement(children: .combine)
            }
            if !report.unavailableNames.isEmpty {
                Text("所选日期还没有行情：\(report.unavailableNames.joined(separator: "、"))")
                    .font(.caption).foregroundStyle(.secondary)
            }
            if let latest = report.entries.first?.latestDate {
                Text("行情数据截至 \(latest.cardDay)").font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding().frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 20))
    }
}
