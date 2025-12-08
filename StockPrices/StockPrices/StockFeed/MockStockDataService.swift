//
//  MockStockDataAdapter.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 02.12.2025.
//

import Combine
import Foundation

@MainActor
class MockStockDataService: StockDataUpdatingServiceProtocol {
    @Published var stocks: [StockSymbol] = [
        StockSymbol(symbol: "AAPL", price: 150.25),
        StockSymbol(symbol: "GOOGL", price: 2801.50),
        StockSymbol(symbol: "MSFT", price: 331.75),
        StockSymbol(symbol: "TSLA", price: 251.30),
        StockSymbol(symbol: "NVDA", price: 876.40)
    ]
    @Published var connectionStatus: WebSocketManager.ConnectionStatus = .connected
    
    var stocksPublisher: PassthroughSubject<[StockRowViewModel], Never> = .init()
    var connectionStatusPublisher: Published<WebSocketManager.ConnectionStatus>.Publisher { $connectionStatus }
    
    func loadInitialData(
        updatableStockModelsProvider: @escaping () -> [StockID:StockRowViewModel]
    ) {
        
    }

    func startDataUpdates() {
        // Mock implementation - simulate price updates
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            Task { @MainActor in
                self.updateMockPrices()
            }
        }
    }
    
    func stopDataUpdates() {
        // Mock implementation
    }
    
    func reconnect() {
        connectionStatus = .connecting
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.connectionStatus = .connected
        }
    }
    
    private func updateMockPrices() {
        stocks = stocks.map { stock in
            let change = Double.random(in: -5.0...5.0)
            let newPrice = max(0.01, stock.price + change)
            return StockSymbol(symbol: stock.symbol, price: newPrice)
        }
    }
}

