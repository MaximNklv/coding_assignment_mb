//
//  StockFeedViewModel.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import Foundation
import Combine

@MainActor
class StockFeedViewModel: ObservableObject {
    @Published var stocks: [StockSymbol] = []
    @Published var isConnected: Bool = false
    @Published var connectionStatus: String = "Disconnected"
    
    private let webSocketManager = WebSocketManager()
    private var cancellables = Set<AnyCancellable>()
    private var updateTimer: Timer?
    
    init() {
        loadInitialData()
    }
    
    func onAppear() {
        
    }
    
    private func loadInitialData() {
    }
    
    private func updateConnectionStatus() {
        let status = webSocketManager.connectionStatus
        
        switch status {
        case .connected:
            isConnected = true
            connectionStatus = "Connected"
        case .connecting:
            isConnected = false
            connectionStatus = "Connecting..."
        case .disconnected:
            isConnected = false
            connectionStatus = "Disconnected"
        }
    }
            
    func selectStock(_ stock: StockSymbol) {
        // This will be used for navigation to detail view
        print("Selected stock: \(stock.symbol)")
    }
}
