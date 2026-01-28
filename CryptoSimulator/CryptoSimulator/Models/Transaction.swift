//
//  Transaction.swift
//  CryptoSimulator
//
//  Model cho lich su giao dich
//

import Foundation
import FirebaseFirestore
import FirebaseFirestoreSwift

enum TransactionType: String, Codable {
    case buy = "Mua"
    case sell = "Ban"
    
    // Decoder tuy chinh de ho tro ca dinh dang cu (co dau) va moi
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let rawValue = try container.decode(String.self)
        
        // Ho tro ca hai dinh dang
        switch rawValue {
        case "Mua", "mua", "buy", "Buy":
            self = .buy
        case "Ban", "Bán", "BÃ¡n", "ban", "sell", "Sell":
            self = .sell
        default:
            // Mac dinh la mua neu khong xac dinh
            self = .buy
        }
    }
}

struct Transaction: Identifiable, Codable {
    @DocumentID var id: String?
    let type: TransactionType
    let cryptoId: String
    let cryptoSymbol: String
    let quantity: Double
    let price: Double
    let totalValue: Double
    let timestamp: Date
    
    // Dinh dang thoi gian
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy HH:mm"
        formatter.locale = Locale(identifier: "vi_VN")
        return formatter.string(from: timestamp)
    }
}
