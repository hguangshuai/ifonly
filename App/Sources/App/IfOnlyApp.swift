import SwiftUI

@main
struct IfOnlyApp: App {
    private let repository: StockRepository

    init() {
        let cache = URLCache(memoryCapacity: 20_000_000, diskCapacity: 100_000_000)
        URLCache.shared = cache
        let configuredURL = ProcessInfo.processInfo.environment["IFONLY_API_BASE_URL"]
        let baseURL = URL(string: configuredURL ?? "http://127.0.0.1:8000")!
        repository = StockRepository(provider: MarketDataAPI(baseURL: baseURL))
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                HomeView(repository: repository)
            }
            .tint(AppTheme.purple)
        }
    }
}
