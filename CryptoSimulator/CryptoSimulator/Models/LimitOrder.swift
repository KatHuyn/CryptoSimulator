//
//  LimitOrder.swift
//  CryptoSimulator
//
//  Model cho Lenh Gioi Han
//

import Foundation

// MARK: - Trang Thai Lenh Gioi Han
enum LimitOrderStatus: String, Codable {
    case pending = "pending"
    case filled = "filled"
    case cancelled = "cancelled"
    
    var displayName: String {
        switch self {
        case .pending: return "Dang Cho" // Vietnamese values already present in strings
        case .filled: return "Da Khop"
        case .cancelled: return "Da Huy"
        }
    }
}

// MARK: - Model Lenh Gioi Han
struct LimitOrder: Identifiable, Codable {
    var id: String = UUID().uuidString
    let userId: String
    let cryptoId: String
    let cryptoSymbol: String
    let cryptoName: String
    let type: TransactionType // mua hoac ban
    let quantity: Double
    let targetPrice: Double
    let createdAt: Date
    var status: LimitOrderStatus
    var filledAt: Date?
    
    // Tinh tong gia tri
    var totalValue: Double {
        quantity * targetPrice
    }
    
    // Kiem tra dieu kien khop lenh
    func shouldFill(currentPrice: Double) -> Bool {
        guard status == .pending else { return false }
        
        switch type {
        case .buy:
            // Lenh mua khop khi gia hien tai <= gia muc tieu
            return currentPrice <= targetPrice
        case .sell:
            // Lenh ban khop khi gia hien tai >= gia muc tieu
            return currentPrice >= targetPrice
        }
    }
}
