//
//  RootNavigationView.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 07.12.2025.
//

import SwiftUI

struct RootNavigationView: View {
    @StateObject private var router: DeepLinkRouter
    private let container: DependencyContainerProtocol
    
    init(container: DependencyContainerProtocol) {
        self.container = container
        self._router = StateObject(wrappedValue: container.deepLinkRouter)
    }
    
    var body: some View {
        NavigationStack(path: $router.currentPath) {
            createStockFeedView()
                .navigationDestination(for: StockDetailRoute.self) { route in
                    createStockDetailView(for: route.symbol)
                }
        }
        .onOpenURL { url in
            router.handle(url)
        }
        .environmentObject(router)
    }
    
    private func createStockFeedView() -> some View {
        let viewModel = container.createStockFeedViewModel()
        return StockFeedView(viewModel: viewModel, webSocketManager: container.webSocketManager)
    }
    
    private func createStockDetailView(for symbol: String) -> some View {
        if let viewModel = container.createStockDetailViewModel(for: symbol) {
            return AnyView(StockDetailView(viewModel: viewModel))
        } else {
            return AnyView(
                VStack {
                    Text("Stock Not Found")
                    Text("Symbol: \(symbol)")
                    Button("Back to Feed") {
                        router.reset()
                    }
                }
                .padding()
            )
        }
    }
}

#Preview {
    let container = MockDependencyContainer()
    RootNavigationView(container: container)
}
