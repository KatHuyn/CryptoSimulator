//
//  Holding.swift
//  CryptoSimulator
//
//  Model cho coin dang nam giu
//

import Foundation

struct Holding: Identifiable, Codable {
    var id: String { cryptoId }
    let cryptoId: String
    let cryptoName: String
    let cryptoSymbol: String
    var quantity: Double
    var averageBuyPrice: Double
    
    // Tinh gia tri hien tai
    func currentValue(at price: Double) -> Double {
        return quantity * price
    }
    
    // Tinh loi/lo
    func profitLoss(at currentPrice: Double) -> Double {
        let costBasis = quantity * averageBuyPrice
        let currentValue = quantity * currentPrice
        return currentValue - costBasis
    }
    
    // Tinh phan tram loi/lo
    func profitLossPercent(at currentPrice: Double) -> Double {
        guard averageBuyPrice > 0 else { return 0 }
        return ((currentPrice - averageBuyPrice) / averageBuyPrice) * 100
    }
}
