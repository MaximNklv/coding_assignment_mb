//
//  StockDetailView.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import SwiftUI

struct StockDetailView: View {
    @State private var viewModel: StockDetailViewModel
    @Environment(\.presentationMode) var presentationMode
    
    init(viewModel: StockDetailViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }
        
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header Section
                    VStack(alignment: .leading, spacing: 8) {
                        Text(viewModel.displaySymbol)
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
                            Text("$\(viewModel.formattedCurrentPrice)")
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            VStack(alignment: .leading) {
                                HStack(spacing: 4) {
                                    Image(systemName: viewModel.priceChangeIcon)
                                        .font(.title3)
                                }
                                .foregroundColor(viewModel.priceChangeColor)
                            }
                        }
                    }
                    .padding(.vertical, 16)
                    .padding(.horizontal, 20)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(viewModel.backgroundTintColor)
                    )
                                        
                    // Description Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("About \(viewModel.displaySymbol)")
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
    StockDetailView(viewModel: StockDetailViewModel(stock: .init(symbol: "AAPL", price: 250), adapter: MockStockDetailAdapter()))
}
