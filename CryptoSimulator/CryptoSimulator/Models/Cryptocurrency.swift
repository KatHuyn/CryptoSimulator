//
//  Cryptocurrency.swift
//  CryptoSimulator
//
//  Model dai dien cho tien dien tu
//

import Foundation

struct Cryptocurrency: Identifiable, Codable {
    let id: String
    let name: String
    let symbol: String
    var currentPrice: Double
    var previousPrice: Double
    let iconName: String
    var priceHistory: [Double] = [] // Lich su gia cho bieu do
    var isFavorite: Bool = false // Trang thai yeu thich
    var priceChange24h: Double = 0 // Phan tram thay doi 24h tu API
    
    // Phan tram thay doi gia 24h (tu API)
    var priceChangePercent: Double {
        return priceChange24h
    }
    
    // Kiem tra gia tang hay giam
    var isPriceUp: Bool {
        return priceChangePercent >= 0
    }
    
    // Danh sach coin mac dinh voi gia ban dau
    static let defaultCoins: [Cryptocurrency] = [
        Cryptocurrency(id: "btc", name: "Bitcoin", symbol: "BTC", currentPrice: 45000, previousPrice: 45000, iconName: "bitcoinsign.circle.fill"),
        Cryptocurrency(id: "eth", name: "Ethereum", symbol: "ETH", currentPrice: 2500, previousPrice: 2500, iconName: "e.circle.fill"),
        Cryptocurrency(id: "bnb", name: "BNB", symbol: "BNB", currentPrice: 320, previousPrice: 320, iconName: "b.circle.fill"),
        Cryptocurrency(id: "xrp", name: "XRP", symbol: "XRP", currentPrice: 0.62, previousPrice: 0.62, iconName: "x.circle.fill"),
        Cryptocurrency(id: "doge", name: "Dogecoin", symbol: "DOGE", currentPrice: 0.085, previousPrice: 0.085, iconName: "d.circle.fill"),
        Cryptocurrency(id: "sol", name: "Solana", symbol: "SOL", currentPrice: 98, previousPrice: 98, iconName: "s.circle.fill"),
        Cryptocurrency(id: "ada", name: "Cardano", symbol: "ADA", currentPrice: 0.45, previousPrice: 0.45, iconName: "a.circle.fill"),
        Cryptocurrency(id: "avax", name: "Avalanche", symbol: "AVAX", currentPrice: 35, previousPrice: 35, iconName: "a.circle.fill"),
        Cryptocurrency(id: "dot", name: "Polkadot", symbol: "DOT", currentPrice: 7.5, previousPrice: 7.5, iconName: "circle.dotted"),
        Cryptocurrency(id: "matic", name: "Polygon", symbol: "MATIC", currentPrice: 0.85, previousPrice: 0.85, iconName: "m.circle.fill"),
        Cryptocurrency(id: "shib", name: "Shiba Inu", symbol: "SHIB", currentPrice: 0.000009, previousPrice: 0.000009, iconName: "s.circle.fill"),
        Cryptocurrency(id: "ltc", name: "Litecoin", symbol: "LTC", currentPrice: 72, previousPrice: 72, iconName: "l.circle.fill"),
        Cryptocurrency(id: "link", name: "Chainlink", symbol: "LINK", currentPrice: 14, previousPrice: 14, iconName: "link.circle.fill"),
        Cryptocurrency(id: "atom", name: "Cosmos", symbol: "ATOM", currentPrice: 9, previousPrice: 9, iconName: "atom"),
        Cryptocurrency(id: "uni", name: "Uniswap", symbol: "UNI", currentPrice: 6, previousPrice: 6, iconName: "u.circle.fill")
    ]
}
