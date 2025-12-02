//
//  StockDetailViewModel.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import Foundation
import SwiftUI
import Combine

@MainActor
@Observable
class StockDetailViewModel {
    struct DetailRowData {
        let title: String
        let value: String
    }

    private(set) var stock: StockSymbol
    private let adapter: any StockDetailAdapterProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(stock: StockSymbol, adapter: any StockDetailAdapterProtocol) {
        self.stock = stock
        self.adapter = adapter
        
        // Start tracking the symbol
        adapter.startTracking(symbol: stock.symbol)
        
        // Subscribe to stock updates
        adapter.stockPublisher
            .compactMap { $0 }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] updatedStock in
                self?.stock = updatedStock
            }
            .store(in: &cancellables)
    }
        
    // MARK: - Connection Management
    
    var connectionStatus: WebSocketManager.ConnectionStatus {
        adapter.connectionStatus
    }
    
    func reconnect() {
        adapter.reconnect()
    }
    
    // MARK: - Computed Properties for View Logic
    
    var displaySymbol: String {
        stock.symbol
    }
    
    var formattedCurrentPrice: String {
        String(format: "%.2f", stock.price)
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
    
    var stockDescription: String {
        switch displaySymbol {
        case "AAPL":
            return "Apple Inc. is an American multinational technology company that designs, develops, and sells consumer electronics, computer software, and online services. The company is best known for its iPhone smartphones, iPad tablets, Mac computers, and Apple Watch smartwatches."
        case "GOOGL":
            return "Alphabet Inc. is an American multinational conglomerate headquartered in Mountain View, California. It was created through a restructuring of Google and now serves as the parent company of Google and several former Google subsidiaries."
        case "MSFT":
            return "Microsoft Corporation is an American multinational technology company that develops, manufactures, licenses, supports, and sells computer software, consumer electronics, personal computers, and related services."
        case "AMZN":
            return "Amazon.com, Inc. is an American multinational technology company which focuses on e-commerce, cloud computing, digital streaming, and artificial intelligence. It is one of the Big Five companies in the U.S. information technology industry."
        case "TSLA":
            return "Tesla, Inc. is an American electric vehicle and clean energy company based in Austin, Texas. Tesla designs and manufactures electric cars, battery energy storage from home to grid-scale, solar panels and solar roof tiles, and related products and services."
        default:
            return "This is a publicly traded company symbol tracked in real-time. Price data is updated continuously during market hours."
        }
    }
    
    func updateStock(_ newStock: StockSymbol) {
        self.stock = newStock
    }
}
