import SwiftUI

/// 卡片所需的全部内容，单只模拟和多只对比共用。
struct ShareCardContent {
    struct Row: Identifiable {
        let id: String
        let name: String
        let value: Double
        let returnRate: Double
    }

    let headline: String
    let investment: Double
    let rows: [Row]
    let buyDate: Date
    let latestDate: Date

    init?(stock: Stock, buy: PricePoint?, result: RegretResult) {
        guard let buy, let latest = stock.latest else { return nil }
        headline = "如果当年买了\(stock.name)…"
        investment = result.initialInvestment
        rows = [Row(id: stock.code, name: stock.name, value: result.currentValue, returnRate: result.returnRate)]
        buyDate = buy.date
        latestDate = latest.date
    }

    init?(report: ComparisonReport, investment: Double) {
        guard let first = report.entries.first else { return nil }
        headline = "没买哪只最后悔？"
        self.investment = investment
        rows = report.entries.map {
            Row(id: $0.code, name: $0.name, value: $0.result.currentValue, returnRate: $0.result.returnRate)
        }
        buyDate = first.buyDate
        latestDate = first.latestDate
    }
}

struct ShareCardView: View {
    static let width: CGFloat = 360
    let content: ShareCardContent

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("后悔药 💊").font(.system(size: 15, weight: .bold)).opacity(0.85)
            VStack(alignment: .leading, spacing: 6) {
                Text(content.headline).font(.system(size: 26, weight: .heavy))
                Text("\(content.buyDate.cardDay) 投入 \(content.investment.cny)")
                    .font(.system(size: 14)).opacity(0.9)
            }
            if content.rows.count == 1, let row = content.rows.first {
                single(row)
            } else {
                ranking
            }
            VStack(alignment: .leading, spacing: 3) {
                Text("行情数据截至 \(content.latestDate.cardDay)")
                Text("按历史收盘价估算，未计税费，仅供娱乐，不构成投资建议")
            }
            .font(.system(size: 10)).opacity(0.8)
        }
        .foregroundStyle(.white)
        .padding(24)
        .frame(width: Self.width, alignment: .leading)
        .background(LinearGradient(colors: [AppTheme.purple, AppTheme.coral], startPoint: .topLeading, endPoint: .bottomTrailing))
    }

    private func single(_ row: ShareCardContent.Row) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("现在会有").font(.system(size: 14)).opacity(0.9)
            Text(row.value.cny).font(.system(size: 42, weight: .heavy, design: .rounded))
                .lineLimit(1).minimumScaleFactor(0.5)
            Text("回报率 \(row.returnRate.signedPercent)").font(.system(size: 17, weight: .bold))
        }
    }

    private var ranking: some View {
        VStack(spacing: 10) {
            ForEach(Array(content.rows.enumerated()), id: \.element.id) { index, row in
                HStack(spacing: 10) {
                    Text("\(index + 1)").font(.system(size: 14, weight: .heavy)).frame(width: 18)
                    Text(row.name).font(.system(size: 15, weight: .semibold)).lineLimit(1)
                    Spacer(minLength: 8)
                    VStack(alignment: .trailing, spacing: 1) {
                        Text(row.value.cny).font(.system(size: 15, weight: .bold)).lineLimit(1)
                        Text(row.returnRate.signedPercent).font(.system(size: 11)).opacity(0.85)
                    }
                }
                .monospacedDigit()
            }
        }
        .padding(14)
        .background(.white.opacity(0.16), in: RoundedRectangle(cornerRadius: 16))
    }
}

/// 预览卡片，再交给系统分享面板。只有用户点了分享，图片才会离开 App。
struct ShareCardSheet: View {
    let content: ShareCardContent
    @Environment(\.dismiss) private var dismiss
    @State private var image: UIImage?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if let image {
                        Image(uiImage: image).resizable().scaledToFit()
                            .frame(maxWidth: ShareCardView.width)
                            .clipShape(RoundedRectangle(cornerRadius: 22))
                            .accessibilityLabel(content.headline)
                        ShareLink(
                            item: Image(uiImage: image),
                            preview: SharePreview(content.headline, image: Image(uiImage: image))
                        ) {
                            Label("分享图片", systemImage: "square.and.arrow.up").frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent).controlSize(.large)
                    } else {
                        ProgressView().padding(60)
                    }
                }
                .padding().frame(maxWidth: .infinity)
            }
            .background(AppTheme.canvas)
            .navigationTitle("分享卡片")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("关闭") { dismiss() } }
            }
        }
        .tint(AppTheme.purple)
        .task { image = render() }
    }

    @MainActor
    private func render() -> UIImage? {
        let renderer = ImageRenderer(content: ShareCardView(content: content).environment(\.colorScheme, .light))
        renderer.scale = 3
        renderer.isOpaque = true
        return renderer.uiImage
    }
}
