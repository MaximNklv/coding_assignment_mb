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
    private let adapter: any StockDataAdapterProtocol
    
    init(
        adapter: any StockDataAdapterProtocol
    ) {
        self.adapter = adapter
        setupDataBinding()
    }
    
    func onAppear() {
        startFeed()
    }
    
    func onDisappear() {
        adapter.stopDataUpdates()
    }
    
    private func setupDataBinding() {
        adapter.stocksPublisher.sink(receiveValue: { [weak self] symbols in
            self?.applyUpdates(symbols)
        })
        .store(in: &cancellables)
        
        adapter.connectionStatusPublisher
            .sink { [weak self] status in
                self?.updateConnectionStatus(status)
            }
            .store(in: &cancellables)
    }
    
    private func applyUpdates(_ symbols: [StockSymbol]) {
        for symbol in symbols {
            let price = String(format: "%.2f", symbol.price)
            let indicator: StockRowViewModel.PriceChangeIndicator = symbol.isPositiveChange ? .up : .down
            
            if let vm = stockModels[symbol.symbol] {
                vm.price = price
                vm.indicator = indicator
            } else {
                let vm = StockRowViewModel(
                    price: price,
                    id: symbol.symbol,
                    symbol: symbol.symbol
                )
                stockModels[symbol.symbol] = vm
            }
        }

        stocks = stockModels.values.sorted { $0.price < $1.price }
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
