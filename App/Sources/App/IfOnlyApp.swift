import SwiftUI

@main
struct IfOnlyApp: App {
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                HomeView(repository: StockRepository())
            }
            .tint(AppTheme.purple)
        }
    }
}

