//
//  StockFeedView.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import SwiftUI

struct StockFeedView: View {
    @StateObject private var viewModel: StockFeedViewModel
    @State private var selectedStock: StockSymbol? = nil
    @State private var showingDetail = false
    
    init(viewModel: StockFeedViewModel) {
        self._viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Top Bar
                TopBarView(
                    isConnected: viewModel.isConnected,
                    connectionStatus: viewModel.connectionStatus,
                )
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(UIColor.systemBackground))
                .shadow(radius: 1, y: 1)
                
                // Stock List
                List {
                    ForEach(viewModel.stocks) { stock in
                        StockRowView(stock: stock) {
                            selectedStock = stock
                            showingDetail = true
                        }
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
        .sheet(isPresented: $showingDetail) {
            if let stock = selectedStock {
                StockDetailView(stock: stock)
            }
        }
        .onAppear {
            viewModel.onAppear()
        }
        .onDisappear {
            // Optionally stop the feed when view disappears
            // viewModel.stopFeed()
        }
    }
}

#Preview {
    let mockAdapter = MockStockDataAdapter()
    let viewModel = StockFeedViewModel(adapter: mockAdapter)
    StockFeedView(viewModel: viewModel)
}
