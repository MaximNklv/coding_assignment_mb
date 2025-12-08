//
//  StockRowView.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import SwiftUI

struct StockRowView: View {
    @ObservedObject var viewModel: StockRowViewModel
    
    init(viewModel: StockRowViewModel) {
        self.viewModel = viewModel
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.symbol)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(viewModel.price)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                    .contentTransition(.numericText())
                
                if viewModel.indicator != .none {
                    Image(systemName: viewModel.indicator.arrowIconName)
                        .foregroundStyle(viewModel.indicator.color)
                }
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(viewModel.indicator.backgroundGradient)
        )
    }
}

#Preview {
    StockRowView(
        viewModel: StockRowViewModel(
            price: "250.00",
            indicator: .up,
            id: "AAPL",
            symbol: "AAPL"
        )
    )
    .padding()
}
