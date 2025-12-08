//
//  StockDetailViewModelTests.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 02.12.2025.
//

import Testing
@testable import StockPrices
internal import SwiftUI

@Suite("StockDetailViewModel Tests")
@MainActor
struct StockDetailViewModelTests {
    
    @Test("ViewModel initializes with correct stock data")
    func initializationWithStock() async throws {
        let mockStock = StockSymbol(symbol: "AAPL", price: 150.00)
        let mockAdapter = MockStockDetailAdapter()
        
        let viewModel = StockDetailViewModel(
            price: "150.00",
            indicator: .none,
            id: "AAPL",
            symbol: "AAPL",
            adapter: mockAdapter
        )
        
        #expect(viewModel.symbol == "AAPL")
        #expect(viewModel.price == "150.00")
    }
    
    @Test("ViewModel updates when adapter provides new stock data")
    func stockDataUpdate() async throws {
        let mockAdapter = MockStockDetailAdapter()
        
        let viewModel = StockDetailViewModel(
            price: "150.00",
            indicator: .none,
            id: "AAPL",
            symbol: "AAPL",
            adapter: mockAdapter
        )
        
        // Simulate a price update through the adapter
        mockAdapter.simulatePriceUpdate(155.00)
        
        // Give some time for the async update
        try await Task.sleep(for: .milliseconds(100))
        
        #expect(viewModel.price == "155.00")
        #expect(viewModel.indicator.color == .green, "Price increase should show green color")
    }
    
    @Test("Connection status is properly exposed")
    func connectionStatusExposure() async throws {
        let mockAdapter = MockStockDetailAdapter()
        
        let viewModel = StockDetailViewModel(
            price: "150.00",
            indicator: .none,
            id: "AAPL",
            symbol: "AAPL",
            adapter: mockAdapter
        )
        
        #expect(viewModel.connectionStatus == .connected)
        
        mockAdapter.connectionStatus = .disconnected
        
        #expect(viewModel.connectionStatus == .disconnected)
    }
    
    @Test("Reconnect functionality delegates to adapter")
    func reconnectFunctionality() async throws {
        let mockAdapter = MockStockDetailAdapter()
        
        let viewModel = StockDetailViewModel(
            price: "150.00",
            indicator: .none,
            id: "AAPL",
            symbol: "AAPL",
            adapter: mockAdapter
        )
        
        mockAdapter.connectionStatus = .disconnected
        
        viewModel.reconnect()
        
        #expect(mockAdapter.connectionStatus == .connecting)
        
        // Wait for the mock reconnection to complete
        try await Task.sleep(for: .seconds(1.1))
        
        #expect(mockAdapter.connectionStatus == .connected)
    }
    
    @Test("Price change calculations are correct")
    func priceChangeCalculations() async throws {
        let mockAdapter = MockStockDetailAdapter()
        
        let viewModel = StockDetailViewModel(
            price: "150.00",
            indicator: .none,
            id: "AAPL",
            symbol: "AAPL",
            adapter: mockAdapter
        )
        
        // Simulate a price decrease
        mockAdapter.simulatePriceUpdate(145.00)
        
        try await Task.sleep(for: .milliseconds(100))
        
        #expect(viewModel.price == "145.00")
        #expect(viewModel.indicator.color == .red, "Price decrease should show red color")
        #expect(viewModel.indicator.arrowIconName == "arrow.down")
    }
}
