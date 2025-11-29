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
    
    init(stock: StockSymbol) {
        self._viewModel = State(initialValue: StockDetailViewModel(stock: stock))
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
                            Text(viewModel.formattedCurrentPrice)
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                            
                            VStack(alignment: .leading) {
                                HStack(spacing: 4) {
                                    Image(systemName: viewModel.priceChangeIcon)
                                        .font(.title3)
                                    Text(viewModel.formattedPriceChange)
                                        .font(.title3)
                                        .fontWeight(.semibold)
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
                    
                    // Additional Information
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Description")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
            }
            .navigationTitle("Stock Details")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Back") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    StockDetailView(stock: StockSymbol(symbol: "AAPL", price: 150.00))
}
