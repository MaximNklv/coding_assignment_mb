//
//  DependencyContainer.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 07.12.2025.
//

import Foundation

@MainActor
protocol DependencyContainerProtocol {
    var webSocketManager: WebSocketManager { get }
    var stockDataAdapter: any StockDataAdapterProtocol { get }
    var deepLinkRouter: DeepLinkRouter { get }
    
    func createStockFeedViewModel() -> StockFeedViewModel
    func createStockDetailAdapter() -> StockDetailAdapter
    func createStockDetailViewModel(for symbol: String) -> StockDetailViewModel?
}

@MainActor
class DependencyContainer: DependencyContainerProtocol {
    lazy var webSocketManager: WebSocketManager = WebSocketManager()
    
    lazy var stockDataAdapter: any StockDataAdapterProtocol = StockDataAdapter(
        webSocketManager: webSocketManager
    )
    
    lazy var deepLinkRouter: DeepLinkRouter = DeepLinkRouter(dependencyContainer: self)
    
    func createStockFeedViewModel() -> StockFeedViewModel {
        StockFeedViewModel(adapter: stockDataAdapter)
    }
    
    func createStockDetailAdapter() -> StockDetailAdapter {
        StockDetailAdapter(webSocketManager: webSocketManager)
    }
    
    func createStockDetailViewModel(for symbol: String) -> StockDetailViewModel? {
        let stockVM = StockRowViewModel(
            price: "0.00",
            id: symbol,
            symbol: symbol
        )
        let adapter = createStockDetailAdapter()
        return StockDetailViewModel(stockVM: stockVM, adapter: adapter)
    }
}

@MainActor
class MockDependencyContainer: DependencyContainerProtocol {
    lazy var webSocketManager: WebSocketManager = WebSocketManager()
    
    lazy var stockDataAdapter: any StockDataAdapterProtocol = MockStockDataAdapter()
    
    lazy var deepLinkRouter: DeepLinkRouter = DeepLinkRouter(dependencyContainer: self)
    
    func createStockFeedViewModel() -> StockFeedViewModel {
        StockFeedViewModel(adapter: stockDataAdapter)
    }
    
    func createStockDetailAdapter() -> StockDetailAdapter {
        StockDetailAdapter(webSocketManager: webSocketManager)
    }
    
    func createStockDetailViewModel(for symbol: String) -> StockDetailViewModel? {
        let stockVM = StockRowViewModel(
            price: "150.25",
            id: symbol,
            symbol: symbol
        )
        let adapter = createStockDetailAdapter()
        return StockDetailViewModel(stockVM: stockVM, adapter: adapter)
    }
}
