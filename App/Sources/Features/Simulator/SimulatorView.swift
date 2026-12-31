import Charts
import SwiftUI

struct SimulatorView: View {
    let stock: Stock
    @State private var investment = 10_000.0
    @State private var selectedDate = Date()
    @State private var showsShareCard = false

    private var availablePrices: [PricePoint] { stock.prices }
    private var selectedPoint: PricePoint? { stock.price(near: selectedDate) }
    private var result: RegretResult? {
        guard let buy = selectedPoint, let latest = stock.latest else { return nil }
        return InvestmentCalculator.calculate(investment: investment, buyPrice: buy.close, currentPrice: latest.close)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                chart
                controls
                if let result { ResultCard(result: result, date: selectedPoint?.date) }
                Text("行情数据截至 \(stock.latest?.date.cardDay ?? "—")")
                    .font(.caption).foregroundStyle(.secondary)
                disclaimer
            }.padding()
        }
        .background(AppTheme.canvas)
        .navigationTitle(stock.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { selectedDate = defaultDate }
        .toolbar {
            Button { showsShareCard = true } label: { Label("分享卡片", systemImage: "square.and.arrow.up") }
                .disabled(result == nil)
        }
        .sheet(isPresented: $showsShareCard) {
            if let result, let content = ShareCardContent(stock: stock, buy: selectedPoint, result: result) {
                ShareCardSheet(content: content)
            }
        }
    }

    private var defaultDate: Date {
        stock.prices.first?.date ?? .now
    }

    private var chart: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("历史收盘价").font(.headline)
                Spacer()
                Text(stock.code).foregroundStyle(.secondary)
            }
            Chart(availablePrices) { point in
                LineMark(x: .value("日期", point.date), y: .value("价格", point.close))
                    .foregroundStyle(AppTheme.purple.gradient)
                    .interpolationMethod(.catmullRom)
                AreaMark(x: .value("日期", point.date), y: .value("价格", point.close))
                    .foregroundStyle(LinearGradient(colors: [AppTheme.purple.opacity(0.22), .clear], startPoint: .top, endPoint: .bottom))
            }
            .chartXAxis(.hidden)
            .frame(height: 210)
        }
        .padding().background(.background, in: RoundedRectangle(cornerRadius: 20))
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("穿越参数").font(.headline)
            DatePicker("当年买入日", selection: $selectedDate, in: dateRange, displayedComponents: .date)
            HStack {
                Text("投入本金")
                Spacer()
                TextField("10000", value: $investment, format: .number)
                    .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                Text("元").foregroundStyle(.secondary)
            }
            Slider(value: $investment, in: 1_000...1_000_000, step: 1_000)
                .tint(AppTheme.purple)
            if let point = selectedPoint {
                Text("按最近交易日 \(point.date.formatted(date: .abbreviated, time: .omitted)) · 收盘价 \(point.close.cny) 计算")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding().background(.background, in: RoundedRectangle(cornerRadius: 20))
    }

    private var dateRange: ClosedRange<Date> {
        (stock.prices.first?.date ?? .now)...(stock.prices.last?.date ?? .now)
    }

    private var disclaimer: some View {
        Label("历史数据仅供趣味回测与学习，不构成投资建议。暂未计入分红、复权、税费与滑点。", systemImage: "info.circle")
            .font(.footnote).foregroundStyle(.secondary).padding(.horizontal, 4)
    }
}

private struct ResultCard: View {
    let result: RegretResult
    let date: Date?
    private var positive: Bool { result.profit >= 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("平行宇宙账单").font(.headline)
            Text(result.currentValue.cny).font(.system(size: 38, weight: .heavy, design: .rounded)).minimumScaleFactor(0.6)
            Text("现在你会有这么多").foregroundStyle(.secondary)
            Divider()
            HStack {
                metric("收益", result.profit.cny)
                Spacer()
                metric("回报率", result.returnRate.formatted(.percent.precision(.fractionLength(1))))
                Spacer()
                metric("买入价", result.buyPrice.cny)
            }
        }
        .padding(20)
        .background(positive ? Color.red.opacity(0.10) : Color.green.opacity(0.10), in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke((positive ? Color.red : Color.green).opacity(0.25)))
    }

    private func metric(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.subheadline.bold()).monospacedDigit()
        }
    }
}

