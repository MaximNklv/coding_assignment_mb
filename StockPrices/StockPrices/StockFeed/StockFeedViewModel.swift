//
//  StockFeedViewModel.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import Foundation
import Combine

typealias StockID = String

@MainActor
class StockFeedViewModel: ObservableObject {
    private var stockModels: [StockID: StockRowViewModel] = [:]
    @Published var isConnected: Bool = false
    @Published var connectionStatus: String = "Disconnected"
    @Published private(set) var stocks: [StockRowViewModel] = [] // Trigger for UI updates
        
    private var cancellables = Set<AnyCancellable>()
    private var updateTimer: Timer?
    private let service: any StockDataUpdatingServiceProtocol
    
    init(
        service: any StockDataUpdatingServiceProtocol
    ) {
        self.service = service
        setupDataBinding()
    }
    
    func onAppear() {
        startFeed()
    }
    
    func onDisappear() {
        service.stopDataUpdates()
    }
    
    private func setupDataBinding() {
        service.stocksPublisher.sink(receiveValue: { [weak self] stockModels in
            guard let self = self else { return }
            self.stocks = stockModels
            // update internal model cache
            for stock in stockModels {
                if self.stockModels[stock.id] == nil {
                    self.stockModels[stock.id] = stock
                }
            }
        })
        .store(in: &cancellables)
        
        service.connectionStatusPublisher
            .sink { [weak self] status in
                self?.updateConnectionStatus(status)
            }
            .store(in: &cancellables)
    }
        
    private func loadInitialData() {
        service.loadInitialData { [weak self] in
            return self?.stockModels ?? [:]
        }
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
                
    func reconnect() {
        service.reconnect()
    }
    
    func startFeed() {
        service.startDataUpdates()
    }
    
    func stopFeed() {
        service.stopDataUpdates()
    }
    
    func toggleConnection() {
        if isConnected {
            stopFeed()
        } else {
            startFeed()
        }
    }
}
