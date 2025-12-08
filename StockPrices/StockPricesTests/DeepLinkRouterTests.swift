//
//  DeepLinkRouterTests.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 07.12.2025.
//

import Foundation
import Testing
@testable import StockPrices
internal import SwiftUI

@Suite("DeepLink Router Tests")
@MainActor
struct DeepLinkRouterTests {
    
    private func createRouter() -> DeepLinkRouter {
        let mockContainer = MockDependencyContainer()
        return DeepLinkRouter(dependencyContainer: mockContainer)
    }
    
    @Test("Parse stock symbol URL correctly")
    func parseStockSymbolURL() async throws {
        let url = URL(string: "stocks://symbol/AAPL")!
        let deepLink = DeepLink.parse(from: url)
        
        if case .stockDetail(let symbol) = deepLink {
            #expect(symbol == "AAPL")
        } else {
            #expect(Bool(false))
        }
    }
        
    @Test("Handle unknown URL scheme")
    func handleUnknownURL() async throws {
        let url = URL(string: "https://example.com")!
        let deepLink = DeepLink.parse(from: url)
        
        if case .unknown(let urlString) = deepLink {
            #expect(urlString == "https://example.com")
        } else {
            #expect(Bool(false))
        }
    }
    
    @Test("Router handles stock detail navigation")
    func routerHandlesStockDetailNavigation() async throws {
        let router = createRouter()
        let initialPathCount = router.currentPath.count
        
        let url = URL(string: "stocks://symbol/TSLA")!
        router.handle(url)
        
        // Allow for navigation to complete
        try await Task.sleep(for: .milliseconds(10))
        
        #expect(router.currentPath.count == initialPathCount + 1)
    }
}
