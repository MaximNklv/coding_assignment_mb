//
//  StockDataAdapter.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 01.12.2025.
//

import Combine
import Foundation

@MainActor
protocol StockDataAdapterProtocol: ObservableObject {
    var stocks: [StockSymbol] { get }
    var connectionStatus: WebSocketManager.ConnectionStatus { get }
    
    // Publishers for reactive binding
    var stocksPublisher: Published<[StockSymbol]>.Publisher { get }
    var connectionStatusPublisher: Published<WebSocketManager.ConnectionStatus>.Publisher { get }
    
    func loadInitialStocks()
    func startDataUpdates()
    func stopDataUpdates()
    func reconnect()
}

@MainActor
class StockDataAdapter: StockDataAdapterProtocol {
    @Published var stocks: [StockSymbol] = []
    @Published var connectionStatus: WebSocketManager.ConnectionStatus = .disconnected
    
    // Publisher properties for protocol conformance
    var stocksPublisher: Published<[StockSymbol]>.Publisher { $stocks }
    var connectionStatusPublisher: Published<WebSocketManager.ConnectionStatus>.Publisher { $connectionStatus }
    
    private let webSocketManager: WebSocketManager
    private var cancellables = Set<AnyCancellable>()
    
    init(webSocketManager: WebSocketManager) {
        self.webSocketManager = webSocketManager
        
        // Start WebSocket connection immediately
        webSocketManager.connect()
    }
    
    func loadInitialStocks() {
        connectionStatus = webSocketManager.connectionStatus
    }
    
    func startDataUpdates() {
        // Subscribe to WebSocketManager's symbols publisher
        webSocketManager.symbols
            .map { symbols in
                symbols.sorted { $0.price > $1.price }
            }
            .assign(to: \.stocks, on: self)
            .store(in: &cancellables)
        
        // Subscribe to WebSocketManager's connectionStatus publisher
        webSocketManager.$connectionStatus
            .assign(to: \.connectionStatus, on: self)
            .store(in: &cancellables)
        
        // Immediately load current data
        loadInitialStocks()
        
        // Ensure connection is active
        if webSocketManager.connectionStatus == .disconnected {
            webSocketManager.connect()
        } else if webSocketManager.connectionStatus == .connected {
            connectionStatus = webSocketManager.connectionStatus
        }
    }
    
    func stopDataUpdates() {
        cancellables.removeAll()
        webSocketManager.disconnect()
    }
    
    func reconnect() {
        webSocketManager.reconnect()
    }
}
