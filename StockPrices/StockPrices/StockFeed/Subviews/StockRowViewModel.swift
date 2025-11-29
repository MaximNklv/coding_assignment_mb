//
//  StockRowViewModel.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import SwiftUI
import Combine

class StockRowViewModel: ObservableObject {
    
    let stock: StockSymbol
    let onTap: () -> Void
    var isPressed = false
    
    init(stock: StockSymbol, onTap: @escaping () -> Void) {
        self.stock = stock
        self.onTap = onTap
    }
    
    // MARK: - Computed Properties
    var symbolText: String {
        stock.symbol
    }
        
    var priceText: String {
        "\(stock.price)"
    }
    
    var priceChangeText: String {
        return "\(stock.priceChange)"
    }
        
    var arrowIconName: String {
        stock.isPositiveChange ? "arrow.up.right" : "arrow.down.right"
    }
    
    var changeColor: Color {
        stock.isPositiveChange ? .green : .red
    }
    
    var backgroundGradient: LinearGradient {
        if stock.isPositiveChange {
            return LinearGradient(
                colors: [Color.green.opacity(0.08), Color.green.opacity(0.02)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else {
            return LinearGradient(
                colors: [Color.red.opacity(0.08), Color.red.opacity(0.02)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
        
    // MARK: - Actions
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
    
    func handleTap() {
        onTap()
    }
}
