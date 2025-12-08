//
//  StockDataAdapter.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 01.12.2025.
//

import Combine
import Foundation

@MainActor
protocol StockDataUpdatingServiceProtocol: ObservableObject {
    // Publishers for reactive binding
    var stocksPublisher: PassthroughSubject<[StockRowViewModel], Never> { get }
    var connectionStatusPublisher: Published<WebSocketManager.ConnectionStatus>.Publisher { get }

    func loadInitialData(updatableStockModelsProvider: @escaping () -> [StockID:StockRowViewModel])
    func startDataUpdates()
    func stopDataUpdates()
    func reconnect()
}

@MainActor
class StockDataUpdatingService: StockDataUpdatingServiceProtocol {
    @Published var connectionStatus: WebSocketManager.ConnectionStatus = .disconnected
    
    // Publisher properties for protocol conformance
    var stocksPublisher: PassthroughSubject<[StockRowViewModel], Never> = .init()
    var connectionStatusPublisher: Published<WebSocketManager.ConnectionStatus>.Publisher { $connectionStatus }
    
    private let webSocketManager: WebSocketManager
    private var cancellables = Set<AnyCancellable>()
    private var connectionCancellable: AnyCancellable?
    private var updatableStockModelsProvider: (() -> [StockID:StockRowViewModel])?
    
    init(
        webSocketManager: WebSocketManager
    ) {
        self.webSocketManager = webSocketManager
        webSocketManager.connect()
    }
    
    func loadInitialData(
        updatableStockModelsProvider: @escaping () -> [StockID:StockRowViewModel]
    ) {
        self.updatableStockModelsProvider = updatableStockModelsProvider
        connectionStatus = webSocketManager.connectionStatus
    }
    
    func startDataUpdates() {
        webSocketManager.symbols
            .sink { [weak self] symbols in
                let sortedSymbols = symbols.sorted { $0.price > $1.price }
                let updatableModels: [StockID:StockRowViewModel] = self?.updatableStockModelsProvider?() ?? [:]
                var sortedModels: [StockRowViewModel] = []
                
                for symbol in sortedSymbols {
                    let price = String(format: "%.2f", symbol.price)
                    let indicator: PriceChangeIndicator = symbol.isPositiveChange ? .up : .down
                    
                    if let vm = updatableModels[symbol.symbol] {
                        vm.price = price
                        vm.indicator = indicator
                        sortedModels.append(vm)
                    } else {
                        let vm = StockRowViewModel(
                            price: price,
                            indicator: symbol.isPositiveChange == true ? .up : .down,
                            id: symbol.symbol,
                            symbol: symbol.symbol
                        )
                        sortedModels.append(vm)
                    }
                    
                    self?.stocksPublisher.send(sortedModels)
                }
            }
            .store(in: &cancellables)
        
        // Subscribe to WebSocketManager's connectionStatus publisher
        connectionCancellable = webSocketManager.$connectionStatus
            .assign(to: \.connectionStatus, on: self)
                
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
