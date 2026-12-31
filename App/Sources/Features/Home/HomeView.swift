import SwiftUI

struct HomeView: View {
    private let repository: StockRepository
    @State private var query = ""

    init(repository: StockRepository) {
        self.repository = repository
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                hero
                if repository.stocks.count > 1 {
                    NavigationLink { ComparisonView(stocks: repository.stocks) } label: { comparisonEntry }
                        .buttonStyle(.plain)
                }
                ForEach(repository.search(query)) { stock in
                    NavigationLink(value: stock) { StockRow(stock: stock) }
                        .buttonStyle(.plain)
                }
                if let message = repository.errorMessage {
                    ContentUnavailableView("数据走丢了", systemImage: "chart.xyaxis.line", description: Text(message))
                }
            }
            .padding()
        }
        .background(AppTheme.canvas)
        .navigationTitle("后悔药")
        .searchable(text: $query, prompt: "股票代码或名称")
        .navigationDestination(for: Stock.self) { stock in
            SimulatorView(stock: stock)
        }
    }

    private var comparisonEntry: some View {
        HStack(spacing: 14) {
            Image(systemName: "list.number").font(.title3.bold()).foregroundStyle(AppTheme.coral)
                .frame(width: 44, height: 44).background(AppTheme.coral.opacity(0.12), in: Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text("没买哪只最后悔？").font(.headline)
                Text("同一天、同一笔钱，多只一起比").font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.tertiary)
        }
        .padding().background(.background, in: RoundedRectangle(cornerRadius: 18))
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: "arrow.uturn.backward.circle.fill")
                .font(.system(size: 38))
            Text("如果当年买了它…")
                .font(.title.bold())
            Text("选一只股票、一个日期和一笔本金，看看另一个时间线里的你有多少钱。")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .foregroundStyle(.white)
        .background(LinearGradient(colors: [AppTheme.purple, AppTheme.coral], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 24))
    }
}

private struct StockRow: View {
    let stock: Stock
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.title3.bold()).foregroundStyle(AppTheme.purple)
                .frame(width: 44, height: 44).background(AppTheme.purple.opacity(0.12), in: Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(stock.name).font(.headline)
                Text(stock.code).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                Text(stock.latest?.close.cny ?? "—").font(.headline.monospacedDigit())
                Text("数据最新价").font(.caption).foregroundStyle(.secondary)
            }
            Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.tertiary)
        }
        .padding().background(.background, in: RoundedRectangle(cornerRadius: 18))
    }
}
