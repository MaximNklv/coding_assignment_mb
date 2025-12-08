//
//  WebSocketManager.swift
//  StockPrices
//
//  Created by Maxim NIkolaev on 29.11.2025.
//

import Foundation
import Network
import Combine

@MainActor
class WebSocketManager: ObservableObject {
    private var _symbols: [StockSymbol] = [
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
    
    private let symbolsSubject = PassthroughSubject<[StockSymbol], Never>()
    
    var symbols: AnyPublisher<[StockSymbol], Never> {
        symbolsSubject.eraseToAnyPublisher()
    }
    
    var currentSymbols: [StockSymbol] {
        _symbols
    }
    
    @Published var connectionStatus: ConnectionStatus = .disconnected
    @Published var lastMessage: String = "" {
        didSet {
            print(lastMessage)
        }
    }
    
    private var webSocketTask: URLSessionWebSocketTask?
    private var updateTask: Task<Void, Never>?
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
                self.connectionStatus = .disconnected
                self.lastMessage = "Failed to connect"
            }
        }
    }
    
    func disconnect() {
        updateTask?.cancel()
        updateTask = nil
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
        updateTask?.cancel()
        updateTask = Task { @MainActor in
            while !Task.isCancelled {
                sendRandomPriceUpdates()
                try? await Task.sleep(for: .seconds(2))
            }
        }
    }
    
    private func sendRandomPriceUpdates() {
        var updatedSymbols = _symbols
        let now = Date() // Single timestamp for all updates
        
        for i in 0..<updatedSymbols.count {
            // random price change (-5% to +5%)
            let changePercentage = Double.random(in: -0.10...0.10)
            let currentPrice = updatedSymbols[i].price
            let newPrice = currentPrice * (1 + changePercentage)
            
            updatedSymbols[i].previousPrice = updatedSymbols[i].price
            updatedSymbols[i].price = newPrice
            updatedSymbols[i].timestamp = now
        }
        
        _symbols = updatedSymbols
        symbolsSubject.send(_symbols)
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
            lastMessage = "Send failed: \(error.localizedDescription)"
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
                Task { @MainActor [weak self] in
                    self?.lastMessage = "Receive failed: \(error.localizedDescription)"
                    self?.connectionStatus = .disconnected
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
        if let index = _symbols.firstIndex(where: { $0.symbol == priceUpdate.symbol }) {
            var updatedSymbols = _symbols
            updatedSymbols[index].updatePrice(priceUpdate.price)
            _symbols = updatedSymbols
            symbolsSubject.send(_symbols)
        }
    }
}
