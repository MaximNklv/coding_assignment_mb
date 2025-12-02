//
//  StockRowView.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import SwiftUI

struct StockRowView: View {
    @State private var viewModel: StockRowViewModel
    
    init(stock: StockSymbol) {
        _viewModel = State(initialValue: StockRowViewModel(stock: stock))
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.symbolText)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(viewModel.priceText)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                    .contentTransition(.numericText())
                
                HStack(spacing: 4) {
                    Image(systemName: viewModel.arrowIconName)
                        .font(.caption)
                        .symbolEffect(.bounce, value: viewModel.stock.price)
                }
                .foregroundColor(viewModel.changeColor)
                .contentTransition(.numericText())
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(viewModel.backgroundGradient)
                .animation(.easeInOut(duration: 0.3), value: viewModel.stock.price)
        )
    }
}

#Preview {
    StockRowView(
        stock: StockSymbol(symbol: "AAPL", price: 150.00)
    )
    .padding()
}
