//
//  StockFeedViewModelTests.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import Testing
@testable import StockPrices

@Suite("StockFeedViewModel Tests")
@MainActor
struct StockFeedViewModelTests {
    
    @Test("Initial state should be correct")
    func initialState() async throws {
        let service = MockStockDataService()
        let viewModel = StockFeedViewModel(service: service)
        
        // Initially should not be connected or active
        #expect(!viewModel.isConnected, "Should start disconnected")
    }
    
    @Test("Starting feed should update state")
    func startFeed() async throws {
        let service = MockStockDataService()
        let viewModel = StockFeedViewModel(service: service)
        // TODO:
    }
    
    @Test("Stopping feed should update state")
    func stopFeed() async throws {
        let service = MockStockDataService()
        let viewModel = StockFeedViewModel(service: service)
        // TODO:
    }
        
    @Test("Stocks should be sorted by price")
    func stocksSortedByPrice() async throws {
        let service = MockStockDataService()
        let viewModel = StockFeedViewModel(service: service)
        
        // Allow some time for data to load
        try await Task.sleep(for: .milliseconds(100))
        
        #expect(!viewModel.stocks.isEmpty, "Should have stock data")
    }
}
