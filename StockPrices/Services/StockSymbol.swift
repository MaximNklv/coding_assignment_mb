//
//  StockSymbol.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import Foundation

struct StockSymbol: Identifiable, Codable {
    let id = UUID()
    let symbol: String
    var price: Double
    var previousPrice: Double
    var timestamp: Date
    
    var priceChange: Double {
        price - previousPrice
    }
    
    var priceChangePercentage: Double {
        guard previousPrice > 0 else { return 0 }
        return (priceChange / previousPrice) * 100
    }
    
    var isPositiveChange: Bool {
        priceChange >= 0
    }
    
    init(symbol: String, price: Double) {
        self.symbol = symbol
        self.price = price
        self.previousPrice = price
        self.timestamp = Date()
    }
    
    mutating func updatePrice(_ newPrice: Double) {
        self.previousPrice = self.price
        self.price = newPrice
        self.timestamp = Date()
    }
}

struct PriceUpdate: Codable {
    let symbol: String
    let price: Double
    let timestamp: String
}