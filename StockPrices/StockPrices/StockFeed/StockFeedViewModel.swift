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
    
    private var cancellables = Set<AnyCancellable>()
    private var updateTimer: Timer?
    private let adapter: any StockDataAdapterProtocol
    
    init(
        adapter: any StockDataAdapterProtocol
    ) {
        self.adapter = adapter
        setupDataBinding()
    }
    
    func onAppear() {
        // do nothing
    }
    
    func onDisappear() {
        adapter.stopDataUpdates()
    }
    
    private func setupDataBinding() {
        adapter.stocksPublisher
            .receive(on: DispatchQueue.main)
            .assign(to: \.stocks, on: self)
            .store(in: &cancellables)
        
        adapter.connectionStatusPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                self?.updateConnectionStatus(status)
            }
            .store(in: &cancellables)
    }
    
    private func loadInitialData() {
        adapter.loadInitialStocks()
    }
    
    private func updateConnectionStatus(_ status: WebSocketManager.ConnectionStatus) {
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
        print("Selected stock: \(stock.symbol)")
    }
    
    func reconnect() {
        adapter.reconnect()
    }
    
    func startFeed() {
        adapter.startDataUpdates()
    }
    
    func stopFeed() {
        adapter.stopDataUpdates()
    }
    
    func toggleConnection() {
        if isConnected {
            stopFeed()
        } else {
            startFeed()
        }
    }
}
