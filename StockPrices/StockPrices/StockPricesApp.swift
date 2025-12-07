//
//  StockPricesApp.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import SwiftUI

@main
struct StockPricesApp: App {
    private let container = DependencyContainer()
    
    var body: some Scene {
        WindowGroup {
            RootNavigationView(container: container)
        }
    }
}
