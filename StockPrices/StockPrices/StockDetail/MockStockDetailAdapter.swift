//
//  MockStockDetailAdapter.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 02.12.2025.
//

import Combine

@MainActor
class MockStockDetailAdapter: StockDetailAdapterProtocol {
    @Published var stock: StockSymbol?
    @Published var connectionStatus: WebSocketManager.ConnectionStatus = .connected
    
    var stockPublisher: AnyPublisher<StockSymbol?, Never> {
        $stock.eraseToAnyPublisher()
    }
    
    private var trackedSymbol: String?
    
    func startTracking(symbol: String) {
        trackedSymbol = symbol
        // Create a mock stock with the symbol
        stock = StockSymbol(symbol: symbol, price: 150.00)
    }
    
    func stopTracking() {
        trackedSymbol = nil
        stock = nil
    }
    
    func reconnect() {
        connectionStatus = .connecting
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1))
            connectionStatus = .connected
        }
    }
    
    // Method to simulate price updates for testing
    func simulatePriceUpdate(_ newPrice: Double) {
        guard let currentStock = stock else { return }
        var updatedStock = currentStock
        updatedStock.updatePrice(newPrice)
        stock = updatedStock
    }
}
