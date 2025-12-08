//
//  StockRowViewModel.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import SwiftUI
import Combine

class StockRowViewModel: ObservableObject, Identifiable {        
    @Published var price: String 
    @Published var indicator: PriceChangeIndicator
    var isPressed = false
    
    let id: StockID
    let symbol: String
    
    init(
        price: String,
        indicator: PriceChangeIndicator = .none,
        isPressed: Bool = false,
        id: StockID,
        symbol: String
    ) {
        self.price = price
        self.indicator = indicator
        self.isPressed = isPressed
        self.id = id
        self.symbol = symbol
    }

    func handlePress() {
        withAnimation(.easeInOut(duration: 0.1)) {
            isPressed = true
        }
    }
    
    func handleRelease() {
        withAnimation(.easeInOut(duration: 0.1)) {
            isPressed = false
        }
    }    
}
