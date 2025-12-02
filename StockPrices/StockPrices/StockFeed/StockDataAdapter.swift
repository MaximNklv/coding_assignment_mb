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
    private var updateTimer: Timer?
    
    init(webSocketManager: WebSocketManager) {
        self.webSocketManager = webSocketManager
        
        // Start WebSocket connection immediately
        webSocketManager.connect()
    }
    
    func loadInitialStocks() {
        stocks = webSocketManager.symbols.sorted { $0.price > $1.price }
        connectionStatus = webSocketManager.connectionStatus
    }
    
    func startDataUpdates() {
        updateTimer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.syncStockData()
                self?.syncConnectionStatus()
            }
        }
        
        if webSocketManager.connectionStatus == .disconnected {
            webSocketManager.connect()
        }
    }
    
    func stopDataUpdates() {
        updateTimer?.invalidate()
        updateTimer = nil
        webSocketManager.disconnect()
    }
    
    func reconnect() {
        webSocketManager.reconnect()
    }
    
    private func syncStockData() {
        let previousStocks = stocks
        let newStocks = webSocketManager.symbols.sorted { $0.price > $1.price }        
    }
    
    private func syncConnectionStatus() {
        connectionStatus = webSocketManager.connectionStatus
    }
}
