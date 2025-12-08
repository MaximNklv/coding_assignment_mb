//
//  PriceChangeIndicator.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 08.12.2025.
//

import SwiftUI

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
