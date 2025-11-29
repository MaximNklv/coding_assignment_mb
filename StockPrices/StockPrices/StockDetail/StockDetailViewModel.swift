//
//  StockDetailViewModel.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import Foundation
import SwiftUI

@MainActor
@Observable
class StockDetailViewModel {
    private(set) var stock: StockSymbol
    
    init(stock: StockSymbol) {
        self.stock = stock
    }
    
    // MARK: - Computed Properties for View Logic
    
    var displaySymbol: String {
        stock.symbol
    }
    
    var formattedCurrentPrice: String {
        String(format: "%.2f", stock.price)
    }
    
    var formattedPreviousPrice: String {
        String(format: "$%.2f", stock.previousPrice)
    }
    
    var formattedPriceChange: String {
        let prefix = stock.priceChange >= 0 ? "+" : ""
        return String(format: "\(prefix)%.2f", stock.priceChange)
    }
        
    var priceChangeColor: Color {
        stock.isPositiveChange ? .green : .red
    }
    
    var priceChangeIcon: String {
        stock.isPositiveChange ? "arrow.up.right" : "arrow.down.right"
    }
    
    var backgroundTintColor: Color {
        (stock.isPositiveChange ? Color.green : Color.red).opacity(0.1)
    }
    
    var formattedTimestamp: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: stock.timestamp)
    }
    
    // MARK: - Detail Row Data
    
    struct DetailRowData {
        let title: String
        let value: String
    }
        
    // MARK: - Actions
    
    func updateStock(_ newStock: StockSymbol) {
        self.stock = newStock
    }
}
