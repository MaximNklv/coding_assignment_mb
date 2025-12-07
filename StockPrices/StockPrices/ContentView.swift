//
//  ContentView.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import SwiftUI

struct ContentView: View {
    private let container = DependencyContainer()
    
    var body: some View {
        RootNavigationView(container: container)
    }
}

#Preview {
    ContentView()
}
