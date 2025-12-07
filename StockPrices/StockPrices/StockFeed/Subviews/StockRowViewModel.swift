//
//  StockRowViewModel.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import SwiftUI
import Combine

class StockRowViewModel: ObservableObject, Identifiable {
    enum PriceChangeIndicator {
        case up, down, none

        var arrowIconName: String {
            switch self {
            case .up:   "arrow.up"
            case .down: "arrow.down"
            case .none: ""
            }
        }

        var color: Color {
            switch self {
            case .up:   .green
            case .down: .red
            case .none: .clear
            }
        }
        
        var backgroundGradient: LinearGradient {
            switch self {
            case .up:
                LinearGradient(
                    colors: [Color.green.opacity(0.08), Color.green.opacity(0.02)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            case .down:
                LinearGradient(
                    colors: [Color.red.opacity(0.08), Color.red.opacity(0.02)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            case .none: LinearGradient(colors: [], startPoint: .zero, endPoint: .zero)
            }
        }

    }
        
    @Published var price: String {
        didSet {
            print("New Price")
        }
    }
    @Published var indicator: PriceChangeIndicator
    var isPressed = false
    
    let id: StockID
    let symbol: String
    
    init(
        price: String,
        indicator: PriceChangeIndicator = .none,
        isPressed: Bool = false,
        id: StockID,
        symbol: String
    ) {
        self.price = price
        self.indicator = indicator
        self.isPressed = isPressed
        self.id = id
        self.symbol = symbol
    }

    func handlePress() {
        withAnimation(.easeInOut(duration: 0.1)) {
            isPressed = true
        }
    }
    
    func handleRelease() {
        withAnimation(.easeInOut(duration: 0.1)) {
            isPressed = false
        }
    }    
}
