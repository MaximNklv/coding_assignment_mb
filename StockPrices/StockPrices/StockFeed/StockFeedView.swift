//
//  StockFeedView.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import SwiftUI

struct StockFeedView: View {
    @StateObject private var viewModel: StockFeedViewModel
    @EnvironmentObject private var router: DeepLinkRouter
    private let webSocketManager: WebSocketManager
    
    init(viewModel: StockFeedViewModel, webSocketManager: WebSocketManager) {
        self._viewModel = StateObject(wrappedValue: viewModel)
        self.webSocketManager = webSocketManager
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Top Bar
            TopBarView(
                isConnected: viewModel.isConnected,
                connectionStatus: viewModel.connectionStatus,
                onToggleConnection: viewModel.toggleConnection
            )
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(UIColor.systemBackground))
            .shadow(radius: 1, y: 1)
            
            // Stock List
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(viewModel.stocks, id: \.id) { stockVM in
                        Button {
                            navigateToStock(stockVM.symbol)
                        } label: {
                            StockRowView(viewModel: stockVM)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.vertical, 8)
            }
            
            Spacer()
        }
        .onAppear {
            viewModel.onAppear()
        }
        .onDisappear {
        }
    }
    
    private func navigateToStock(_ symbol: String) {
        router.currentPath.append(StockDetailRoute(symbol: symbol))
    }
    
    private func testDeepLink(_ symbol: String) {
        if let url = URL(string: "stocks://symbol/\(symbol)") {
            router.handle(url)
        }
    }
}

#Preview {
    let container = MockDependencyContainer()
    let viewModel = container.createStockFeedViewModel()
    
    NavigationStack {
        StockFeedView(viewModel: viewModel, webSocketManager: container.webSocketManager)
    }
    .environmentObject(container.deepLinkRouter)
}
