//
//  StockDetailAdapter.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 02.12.2025.
//

import Combine
import Foundation

@MainActor
protocol StockDetailAdapterProtocol: ObservableObject {
    var stock: StockSymbol? { get }
    var connectionStatus: WebSocketManager.ConnectionStatus { get }
    var stockPublisher: AnyPublisher<StockSymbol?, Never> { get }
    
    func startTracking(symbol: String)
    func stopTracking()
    func reconnect()
}

@MainActor
class StockDetailAdapter: StockDetailAdapterProtocol {
    @Published var stock: StockSymbol?
    @Published var connectionStatus: WebSocketManager.ConnectionStatus = .disconnected
    
    var stockPublisher: AnyPublisher<StockSymbol?, Never> {
        $stock.eraseToAnyPublisher()
    }
    
    private let webSocketManager: WebSocketManager
    private var cancellables = Set<AnyCancellable>()
    private var trackedSymbol: String?
    
    init(webSocketManager: WebSocketManager) {
        self.webSocketManager = webSocketManager
    }
    
    func startTracking(symbol: String) {
        trackedSymbol = symbol
        
        if let existingStock = webSocketManager.currentSymbols.first(where: { $0.symbol == symbol }) {
            stock = existingStock
        } else {
            // Create placeholder stock if not found
            stock = StockSymbol(symbol: symbol, price: 0.0)
        }
        
        connectionStatus = webSocketManager.connectionStatus
        
        // Subscribe to WebSocket manager updates
        webSocketManager.symbols
            .sink { [weak self] symbols in
                self?.updateStockFromSymbols(symbols)
            }
            .store(in: &cancellables)
        
        // Subscribe to connection status changes
        webSocketManager.$connectionStatus
            .sink { [weak self] status in
                self?.connectionStatus = status
            }
            .store(in: &cancellables)
        
        if webSocketManager.connectionStatus == .disconnected {
            webSocketManager.connect()
        }
    }
    
    func stopTracking() {
        cancellables.removeAll()
        trackedSymbol = nil
        stock = nil
    }
    
    func reconnect() {
        webSocketManager.reconnect()
    }
    
    private func updateStockFromSymbols(_ symbols: [StockSymbol]) {
        guard let symbol = trackedSymbol else { return }
        
        if let updatedStock = symbols.first(where: { $0.symbol == symbol }) {
            stock = updatedStock
        }
    }
}

