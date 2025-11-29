//
//  StockFeedView.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import SwiftUI

struct StockFeedView: View {
    @StateObject private var viewModel = StockFeedViewModel()
    @State private var selectedStock: StockSymbol? = nil
    @State private var showingDetail = false
    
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
                .refreshable {
                    // Pull to refresh functionality
                    // TODO?
                }
                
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

struct TopBarView: View {
    let isConnected: Bool
    let connectionStatus: String
    
    var body: some View {
        HStack {
            // Left: Connection Status
            HStack(spacing: 8) {
                Circle()
                    .fill(isConnected ? Color.green : Color.red)
                    .frame(width: 12, height: 12)
                    .animation(.easeInOut(duration: 0.3), value: isConnected)
                
                Text(connectionStatus)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
}

#Preview {
    StockFeedView()
}
