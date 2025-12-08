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
    var stockDataService: any StockDataUpdatingServiceProtocol { get }
    var deepLinkRouter: DeepLinkRouter { get }
    
    func createStockFeedViewModel() -> StockFeedViewModel
    func createStockDetailAdapter() -> StockDetailAdapter
    func createStockDetailViewModel(for symbol: String) -> StockDetailViewModel?
}

@MainActor
class DependencyContainer: DependencyContainerProtocol {
    lazy var webSocketManager: WebSocketManager = WebSocketManager()
    
    lazy var stockDataService: any StockDataUpdatingServiceProtocol = StockDataUpdatingService(
        webSocketManager: webSocketManager
    )
    
    lazy var deepLinkRouter: DeepLinkRouter = DeepLinkRouter(dependencyContainer: self)
    
    func createStockFeedViewModel() -> StockFeedViewModel {
        StockFeedViewModel(service: stockDataService)
    }
    
    func createStockDetailAdapter() -> StockDetailAdapter {
        StockDetailAdapter(webSocketManager: webSocketManager)
    }
    
    func createStockDetailViewModel(for symbol: String) -> StockDetailViewModel? {
        let adapter = createStockDetailAdapter()
        return StockDetailViewModel(
            price: "",
            indicator: .none,
            id: symbol,
            symbol: symbol,
            adapter: adapter
        )
    }
}

@MainActor
class MockDependencyContainer: DependencyContainerProtocol {
    lazy var webSocketManager: WebSocketManager = WebSocketManager()
    
    lazy var stockDataService: any StockDataUpdatingServiceProtocol = MockStockDataService()
    
    lazy var deepLinkRouter: DeepLinkRouter = DeepLinkRouter(dependencyContainer: self)
    
    func createStockFeedViewModel() -> StockFeedViewModel {
        StockFeedViewModel(service: stockDataService)
    }
    
    func createStockDetailAdapter() -> StockDetailAdapter {
        StockDetailAdapter(webSocketManager: webSocketManager)
    }
    
    func createStockDetailViewModel(for symbol: String) -> StockDetailViewModel? {
        let adapter = createStockDetailAdapter()
        return StockDetailViewModel(
            price: "150.25",
            indicator: .none,
            id: symbol,
            symbol: symbol,
            adapter: adapter)
    }
}
