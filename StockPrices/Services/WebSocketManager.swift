//
//  WebSocketManager.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import Foundation
import Network

@MainActor
class WebSocketManager: NSObject {
    var symbols: [StockSymbol] = [
        StockSymbol(symbol: "AAPL", price: 150.00),
        StockSymbol(symbol: "GOOGL", price: 2800.00),
        StockSymbol(symbol: "MSFT", price: 330.00),
        StockSymbol(symbol: "TSLA", price: 250.00),
        StockSymbol(symbol: "AMZN", price: 3200.00),
        StockSymbol(symbol: "META", price: 485.00),
        StockSymbol(symbol: "NVDA", price: 875.00),
        StockSymbol(symbol: "NFLX", price: 620.00),
        StockSymbol(symbol: "CRM", price: 240.00),
        StockSymbol(symbol: "ADBE", price: 560.00),
        StockSymbol(symbol: "ORCL", price: 118.00),
        StockSymbol(symbol: "AMD", price: 145.00),
        StockSymbol(symbol: "INTC", price: 28.00),
        StockSymbol(symbol: "PYPL", price: 65.00),
        StockSymbol(symbol: "UBER", price: 72.00),
        StockSymbol(symbol: "SPOT", price: 385.00),
        StockSymbol(symbol: "SNAP", price: 11.50),
        StockSymbol(symbol: "COIN", price: 285.00),
        StockSymbol(symbol: "SQ", price: 78.00),
        StockSymbol(symbol: "SHOP", price: 95.00),
        StockSymbol(symbol: "ZM", price: 68.00),
        StockSymbol(symbol: "ROKU", price: 58.00),
        StockSymbol(symbol: "TWLO", price: 62.00),
        StockSymbol(symbol: "SNOW", price: 135.00),
        StockSymbol(symbol: "PLTR", price: 58.00)
    ]
    
    var connectionStatus: ConnectionStatus = .disconnected
    var lastMessage: String = ""
    
    private var webSocketTask: URLSessionWebSocketTask?
    private var timer: Timer?
    private let socketURL = URL(string: "wss://ws.postman-echo.com/raw")!
    
    enum WebSocketError: Error {
        case connection(String)
    }
    
    enum ConnectionStatus {
        case connected
        case connecting
        case disconnected
        
        var description: String {
            switch self {
            case .connected: return "Connected"
            case .connecting: return "Connecting..."
            case .disconnected: return "Disconnected"
            }
        }
    }
    
    override init() {
        super.init()
        connect()
    }
        
    func connect() {
        guard (connectionStatus != .connected) && connectionStatus != .connecting else { return }
        
        connectionStatus = .connecting
        
        let session = URLSession(configuration: .default)
        webSocketTask = session.webSocketTask(with: socketURL)
        
        webSocketTask?.resume()
        
        // Start receiving messages
        receiveMessage()
        
        // Check connection status
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(2))
            if self.webSocketTask?.state == .running {
                self.connectionStatus = .connected
                self.startPriceUpdates()
            } else {
                let error = WebSocketError.connection("Failed to connect")
            }
        }
    }
    
    func disconnect() {
        timer?.invalidate()
        timer = nil
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
        connectionStatus = .disconnected
    }
    
    func reconnect() {
        disconnect()
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1))
            self.connect()
        }
    }
    
    private func startPriceUpdates() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
            Task { @MainActor in
                self.sendRandomPriceUpdates()
            }
        }
    }
    
    private func sendRandomPriceUpdates() {
        for i in 0..<symbols.count {
            // Generate random price change (-5% to +5%)
            let changePercentage = Double.random(in: -0.05...0.05)
            let currentPrice = symbols[i].price
            let newPrice = currentPrice * (1 + changePercentage)
            
            let priceUpdate = PriceUpdate(
                symbol: symbols[i].symbol,
                price: newPrice,
                timestamp: ISO8601DateFormatter().string(from: Date())
            )
            
            Task {
                await sendMessage(priceUpdate)
            }
        }
    }
    
    private func sendMessage(_ priceUpdate: PriceUpdate) async {
        guard let data = try? JSONEncoder().encode(priceUpdate),
              let jsonString = String(data: data, encoding: .utf8) else {
            return
        }
        
        do {
            let message = URLSessionWebSocketTask.Message.string(jsonString)
            try await webSocketTask?.send(message)
        } catch {
            let error: WebSocketError = .connection("Send failed: \(error.localizedDescription)")
        }
    }
    
    private func receiveMessage() {
        webSocketTask?.receive { [weak self] result in
            switch result {
            case .success(let message):
                Task { @MainActor [weak self] in
                    self?.handleReceivedMessage(message)
                    self?.receiveMessage() // Continue listening
                }
            case .failure(let error):
                Task { @MainActor in
                    let error: WebSocketError = .connection("Receive failed: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func handleReceivedMessage(_ message: URLSessionWebSocketTask.Message) {
        switch message {
        case .string(let text):
            lastMessage = "Received: \(text)"
            
            if let data = text.data(using: .utf8),
               let priceUpdate = try? JSONDecoder().decode(PriceUpdate.self, from: data) {
                updateSymbolPrice(priceUpdate)
            }
            
        default:
            lastMessage = "Received unknown message type"
        }
    }
    
    private func updateSymbolPrice(_ priceUpdate: PriceUpdate) {
        if let index = symbols.firstIndex(where: { $0.symbol == priceUpdate.symbol }) {
            symbols[index].updatePrice(priceUpdate.price)
        }
    }
}
