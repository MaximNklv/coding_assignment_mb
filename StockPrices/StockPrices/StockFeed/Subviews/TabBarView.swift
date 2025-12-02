//
//  TabBarView.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 02.12.2025.
//

import SwiftUI

struct TopBarView: View {
    let isConnected: Bool
    let connectionStatus: String
    let onToggleConnection: () -> Void
    
    var body: some View {
        HStack {
            // Left: Connection Status
            HStack(spacing: 8) {
                Circle()
                    .fill(isConnected ? Color.green : Color.red)
                    .frame(width: 12, height: 12)
                    .animation(.easeInOut(duration: 0.3), value: isConnected)
                
                Text(connectionStatus)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Right: Toggle button to Start/Stop price feed
            Button(action: onToggleConnection) {
                HStack(spacing: 4) {
                    Text(isConnected ? "Stop" : "Start")
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .foregroundColor(isConnected ? .red : .green)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(UIColor.systemGray6))
                )
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
}
