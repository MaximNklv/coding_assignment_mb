# StockPrices - Real-Time Stock Price Tracker
iOS app using SwiftUI that displays real-time price updates for multiple stock symbols

# Demo
<div style="display: flex; gap: 10px;">
  <img src="assets/deep_link_demo.gif" width="300">
  <img src="assets/stock_prices_demo.gif" width="300">
</div>

## Coding Challenge Requirements Met

- ✅ **Real-time Updates**: WebSocket integration for live data
- ✅ **MVVM Architecture**: MVVM pattern with proper separation of concerns
- ✅ **100% SwiftUI Interface**: Modern declarative UI implementation
- ✅ **Combine**: Combine framework for data binding
- ✅ **Connection Management**: Robust WebSocket connection handling
- ✅ **Deep Links**: URL routing and navigation management
- ✅ **Unit Testing**: Test coverage for critical components
- ✅ **Performance**: Efficient data updates and UI rendering

## 🏗 Architecture

### Design Pattern
The application follows the **MVVM (Model-View-ViewModel)** pattern with **Combine** for reactive programming:

### Technical Features
- **MVVM Architecture**: Clean separation of concerns with reactive programming
- **Combine Framework**: Reactive data binding and state management
- **SwiftUI Interface**: Modern declarative UI with animations
- **WebSocket Integration**: Real-time data streaming
- **Dependency Injection**: Modular architecture with protocol-based design
- **Unit Testing**: Comprehensive test coverage for view models

### Key Components

#### View Layer
- **StockFeedView**: Main stock list interface
- **StockRowView**: Individual stock row component
- **StockDetailView**: Detailed stock information view
- **RootNavigationView**: Navigation container

#### ViewModel Layer
- **StockFeedViewModel**: Manages stock list state and WebSocket connection
- **StockRowViewModel**: Individual stock item state management
- **StockDetailViewModel**: Detailed stock view state

#### Service Layer
- **WebSocketManager**: Handles WebSocket connections and data streaming
- **StockDataUpdatingService**: Coordinates data updates and state management
- **DependencyContainer**: Dependency injection and service management

#### Model Layer
- **StockSymbol**: Data model for stock information
- **PriceChangeIndicator**: Enum for price change visualization
- **DeepLinkRouter**: URL routing and navigation management

## 🧪 Testing

The project includes examples of unit tests for critical components:
- **StockFeedViewModelTests**: Tests for main feed functionality
- **StockDetailViewModelTests**: Tests for detail view logic
- **DeepLinkRouterTests**: Tests for routing

## 👨‍💻 Developer Notes

**Created by**: Maxim Nikolaev  
**Date**: December 8, 2025  
**Platform**: iOS 26.0+  
**Framework**: SwiftUI + Combine
