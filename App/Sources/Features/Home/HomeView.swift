import SwiftUI

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var query = ""
    @Published private(set) var stocks: [Stock] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let repository: StockRepository
    private var loadedInitialStock = false

    init(repository: StockRepository) {
        self.repository = repository
    }

    func loadInitialStock() async {
        guard !loadedInitialStock else { return }
        loadedInitialStock = true
        await load(symbol: "600519")
    }

    func submitSearch() async {
        await load(symbol: query)
    }

    func chooseSuggestion(_ symbol: String) async {
        query = symbol
        await load(symbol: symbol)
    }

    func retry() async {
        await load(symbol: query.isEmpty ? "600519" : query)
    }

    private func load(symbol: String) async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let stock = try await repository.stock(for: symbol)
            stocks.removeAll { $0.code == stock.code }
            stocks.insert(stock, at: 0)
            query = stock.code
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct HomeView: View {
    @StateObject private var model: HomeViewModel

    init(repository: StockRepository) {
        _model = StateObject(wrappedValue: HomeViewModel(repository: repository))
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                hero
                searchCard
                suggestions
                if model.isLoading { loadingCard }
                if let message = model.errorMessage { errorCard(message) }
                ForEach(model.stocks) { stock in
                    NavigationLink(value: stock) { StockRow(stock: stock) }
                        .buttonStyle(.plain)
                }
                dataNote
            }
            .padding()
        }
        .background(AppTheme.canvas)
        .navigationTitle("后悔药")
        .navigationDestination(for: Stock.self) { stock in
            SimulatorView(stock: stock)
        }
        .task { await model.loadInitialStock() }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: "arrow.uturn.backward.circle.fill")
                .font(.system(size: 38))
            Text("如果当年买了它…")
                .font(.title.bold())
            Text("输入一只 A 股代码，让在线行情带你看看另一条时间线。")
                .foregroundStyle(.white.opacity(0.9))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .foregroundStyle(.white)
        .background(LinearGradient(colors: [AppTheme.purple, AppTheme.coral], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 24))
    }

    private var searchCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("穿越入口").font(.headline)
            HStack(spacing: 10) {
                TextField("例如 600519", text: $model.query)
                    .textInputAutocapitalization(.characters)
                    .keyboardType(.asciiCapable)
                    .submitLabel(.search)
                    .onSubmit { Task { await model.submitSearch() } }
                    .padding(.horizontal, 14)
                    .frame(height: 48)
                    .background(AppTheme.canvas, in: RoundedRectangle(cornerRadius: 14))
                Button {
                    Task { await model.submitSearch() }
                } label: {
                    Image(systemName: "magnifyingglass").font(.headline)
                        .frame(width: 48, height: 48)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.purple)
                .disabled(model.isLoading)
            }
            Text("支持沪、深、北交所六位股票代码；行情默认使用前复权日线。")
                .font(.caption).foregroundStyle(.secondary)
        }
        .padding().background(.background, in: RoundedRectangle(cornerRadius: 20))
    }

    private var suggestions: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                suggestion("贵州茅台", code: "600519")
                suggestion("平安银行", code: "000001")
                suggestion("宁德时代", code: "300750")
            }
        }
    }

    private func suggestion(_ name: String, code: String) -> some View {
        Button("\(name) · \(code)") {
            Task { await model.chooseSuggestion(code) }
        }
        .buttonStyle(.bordered)
        .tint(AppTheme.purple)
        .disabled(model.isLoading)
    }

    private var loadingCard: some View {
        HStack(spacing: 12) {
            ProgressView()
            VStack(alignment: .leading, spacing: 3) {
                Text("正在翻阅另一条时间线…").font(.headline)
                Text("首次请求需要从在线数据源整理历史行情").font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding().background(.background, in: RoundedRectangle(cornerRadius: 18))
    }

    private func errorCard(_ message: String) -> some View {
        ContentUnavailableView {
            Label("行情没有赶上时光机", systemImage: "wifi.exclamationmark")
        } description: {
            Text(message)
        } actions: {
            Button("重试") { Task { await model.retry() } }
                .buttonStyle(.borderedProminent).tint(AppTheme.purple)
        }
        .padding(.vertical, 8)
        .background(.background, in: RoundedRectangle(cornerRadius: 20))
    }

    private var dataNote: some View {
        Label("在线数据经 IfOnly 本地 API 获取，不在 App 中保存供应商密钥。", systemImage: "network")
            .font(.footnote).foregroundStyle(.secondary).padding(.horizontal, 4)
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
                Text("前复权 · \(stock.latest?.date.formatted(date: .numeric, time: .omitted) ?? "—")")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.tertiary)
        }
        .padding().background(.background, in: RoundedRectangle(cornerRadius: 18))
    }
}
