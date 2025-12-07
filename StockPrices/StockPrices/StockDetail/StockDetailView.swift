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
                        Text(viewModel.stockVM.symbol)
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
                            Text("$\(viewModel.stockVM.price)")
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            VStack(alignment: .leading) {
                                HStack(spacing: 4) {
                                    Image(systemName: viewModel.stockVM.indicator.arrowIconName)
                                        .font(.title3)
                                }
                                .foregroundColor(viewModel.stockVM.indicator.color)
                            }
                        }
                    }
                    .padding(.vertical, 16)
                    .padding(.horizontal, 20)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(viewModel.stockVM.indicator.backgroundGradient)
                    )
                                        
                    // Description Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("About \(viewModel.stockVM.symbol)")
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
            stockVM: StockRowViewModel(
                price: "250.00",
                id: "AAPL",
                symbol: "AAPL"
            ),
            adapter: MockStockDetailAdapter()
        )
    )
}
