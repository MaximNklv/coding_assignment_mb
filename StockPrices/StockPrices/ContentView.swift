//
//  ContentView.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import SwiftUI

struct ContentView: View {
    private let webSocketManager = WebSocketManager()
    private let viewModel: StockFeedViewModel
    
    init() {
        let adapter = StockDataAdapter(webSocketManager: webSocketManager)
        self.viewModel = StockFeedViewModel(adapter: adapter)
    }
    
    var body: some View {
        StockFeedView(viewModel: viewModel, webSocketManager: webSocketManager)
    }
}

#Preview {
    ContentView()
}
