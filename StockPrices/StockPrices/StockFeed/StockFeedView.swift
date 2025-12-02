//
//  StockFeedView.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import SwiftUI

struct StockFeedView: View {
    @StateObject private var viewModel: StockFeedViewModel
    private let webSocketManager: WebSocketManager
    
    init(viewModel: StockFeedViewModel, webSocketManager: WebSocketManager) {
        self._viewModel = StateObject(wrappedValue: viewModel)
        self.webSocketManager = webSocketManager
    }
    
    var body: some View {
        NavigationStack {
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
                List {
                    ForEach(viewModel.stocks) { stock in
                        NavigationLink(destination: createDetailView(for: stock)) {
                            StockRowView(stock: stock)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                    }
                }
                .listStyle(PlainListStyle())
                Spacer()
            }
            .navigationTitle("Stock Prices")
            .navigationBarHidden(true)
        }
        .onAppear {
            viewModel.onAppear()
        }
        .onDisappear {
            // Optionally stop the feed when view disappears
            // viewModel.stopFeed()
        }
    }
    
    private func createDetailView(for stock: StockSymbol) -> StockDetailView {
        let detailAdapter = StockDetailAdapter(webSocketManager: webSocketManager)
        let detailViewModel = StockDetailViewModel(stock: stock, adapter: detailAdapter)
        return StockDetailView(viewModel: detailViewModel)
    }
}

#Preview {
    let webSocketManager = WebSocketManager()
    let mockAdapter = MockStockDataAdapter()
    let viewModel = StockFeedViewModel(adapter: mockAdapter)
    StockFeedView(viewModel: viewModel, webSocketManager: webSocketManager)
}
