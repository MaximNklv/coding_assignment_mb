//
//  StockDetailView.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import SwiftUI

struct StockDetailView: View {
    @ObservedObject private var viewModel: StockDetailViewModel
    @Environment(\.presentationMode) var presentationMode
    
    init(viewModel: StockDetailViewModel) {
        self.viewModel = viewModel
    }
        
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header Section
                    VStack(alignment: .leading, spacing: 8) {
                        Text(viewModel.symbol)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Stock Symbol")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    // Price Information
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Current Price")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        HStack(alignment: .bottom, spacing: 8) {
                            Text("$\(viewModel.price)")
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            if viewModel.indicator != .none {
                                Image(systemName: viewModel.indicator.arrowIconName)
                                    .foregroundStyle(viewModel.indicator.color)
                            }
                        }
                    }
                    .padding(.vertical, 16)
                    .padding(.horizontal, 20)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(viewModel.indicator.backgroundGradient)
                    )
                                        
                    // Description Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("About \(viewModel.symbol)")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        Text(viewModel.stockDescription)
                            .font(.body)
                            .lineLimit(nil)
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
            }
        }
    }
}

#Preview {
    StockDetailView(
        viewModel: StockDetailViewModel(
            price: "250.00",
            indicator: .up,
            id: "AAPL",
            symbol: "AAPL",
            adapter: MockStockDetailAdapter()
        )
    )
}
