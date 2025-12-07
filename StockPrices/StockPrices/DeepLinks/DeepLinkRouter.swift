//
//  DeepLinkRouter.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 07.12.2025.
//

import Foundation
import SwiftUI
import Combine

enum DeepLink: Equatable {
    case stockDetail(symbol: String)
    case unknown(String)
    
    static func parse(from url: URL) -> DeepLink {
        guard url.scheme == "stocks" else {
            return .unknown(url.absoluteString)
        }
        
        switch url.host {
        case "symbol":
            // stocks://symbol/{symbol}
            let pathComponents = url.pathComponents.filter { $0 != "/" }
            if let symbol = pathComponents.first {
                return .stockDetail(symbol: symbol.uppercased())
            }
            return .unknown(url.absoluteString)
            
        default:
            return .unknown(url.absoluteString)
        }
    }
}

@MainActor
class DeepLinkRouter: ObservableObject {
    @Published var currentPath = NavigationPath()
    
    private let dependencyContainer: DependencyContainerProtocol
    
    init(dependencyContainer: DependencyContainerProtocol) {
        self.dependencyContainer = dependencyContainer
    }
    
    func handle(_ url: URL) {
        let deepLink = DeepLink.parse(from: url)
        
        switch deepLink {
        case .stockDetail(let symbol):
            navigateToStock(symbol: symbol)
            
        case .unknown(let urlString):
            print("Unknown deeplink: \(urlString)")
        }
    }
    
    private func navigateToStock(symbol: String) {
        let stockFeedViewModel = dependencyContainer.createStockFeedViewModel()
        
        currentPath.append(StockDetailRoute(symbol: symbol))
    }
            
    func reset() {
        currentPath = NavigationPath()
    }
}

struct StockDetailRoute: Hashable {
    let symbol: String
}
